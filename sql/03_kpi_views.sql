-- =====================================================================
-- 03_kpi_views.sql
-- KPI views that Power BI reads from (Fabric Warehouse, T-SQL).
-- In the Fabric SQL editor, run each CREATE VIEW block on its own
-- (select it and click Run). In SSMS / Azure Data Studio, run the file as is.
--
-- All ratios are cast to DECIMAL first so T-SQL does not do integer division,
-- and NULLIF avoids divide-by-zero.
-- =====================================================================

-- 1) One row per campaign: the core paid-media KPIs
CREATE VIEW dbo.vw_campaign_kpis AS
SELECT
    c.campaign_id,
    c.campaign_name,
    c.industry,
    c.channel,
    SUM(f.impressions)       AS impressions,
    SUM(f.clicks)            AS clicks,
    SUM(f.spend_inr)         AS spend_inr,
    SUM(f.leads)             AS leads,
    SUM(f.qualified_leads)   AS qualified_leads,
    CAST(SUM(f.clicks) * 100.0 / NULLIF(SUM(f.impressions), 0) AS DECIMAL(10,2))      AS ctr_pct,
    CAST(SUM(f.spend_inr) / NULLIF(SUM(f.clicks), 0) AS DECIMAL(10,2))                AS cpc_inr,
    CAST(SUM(f.leads) * 100.0 / NULLIF(SUM(f.clicks), 0) AS DECIMAL(10,2))            AS lead_cvr_pct,
    CAST(SUM(f.spend_inr) / NULLIF(SUM(f.leads), 0) AS DECIMAL(10,2))                 AS cpl_inr,
    CAST(SUM(f.spend_inr) / NULLIF(SUM(f.qualified_leads), 0) AS DECIMAL(10,2))       AS cost_per_qualified_lead_inr,
    CAST(SUM(f.qualified_leads) * 100.0 / NULLIF(SUM(f.leads), 0) AS DECIMAL(10,2))   AS qualified_rate_pct
FROM dbo.fact_weekly_performance AS f
JOIN dbo.dim_campaign AS c
    ON c.campaign_id = f.campaign_id
GROUP BY c.campaign_id, c.campaign_name, c.industry, c.channel;
GO

-- 2) Industry x channel summary, with each channel's share of spend and of
--    qualified leads inside its industry (shows where budget is over/under-working)
CREATE VIEW dbo.vw_channel_mix AS
SELECT
    industry,
    channel,
    spend_inr,
    qualified_leads,
    CAST(spend_inr / NULLIF(qualified_leads, 0) AS DECIMAL(10,2)) AS cost_per_qualified_lead_inr,
    CAST(spend_inr * 100.0 / SUM(spend_inr) OVER (PARTITION BY industry) AS DECIMAL(10,2))             AS share_of_spend_pct,
    CAST(qualified_leads * 100.0 / SUM(qualified_leads) OVER (PARTITION BY industry) AS DECIMAL(10,2)) AS share_of_qualified_leads_pct
FROM (
    SELECT
        c.industry,
        c.channel,
        SUM(f.spend_inr)       AS spend_inr,
        SUM(f.qualified_leads) AS qualified_leads
    FROM dbo.fact_weekly_performance AS f
    JOIN dbo.dim_campaign AS c
        ON c.campaign_id = f.campaign_id
    GROUP BY c.industry, c.channel
) AS t;
GO

-- 3) Weekly trend per industry with week-over-week change in CPL
CREATE VIEW dbo.vw_weekly_trend AS
SELECT
    week_start,
    industry,
    spend_inr,
    leads,
    cpl_inr,
    CAST((cpl_inr - LAG(cpl_inr) OVER (PARTITION BY industry ORDER BY week_start)) * 100.0
         / NULLIF(LAG(cpl_inr) OVER (PARTITION BY industry ORDER BY week_start), 0) AS DECIMAL(10,2)) AS cpl_wow_change_pct
FROM (
    SELECT
        f.week_start,
        c.industry,
        SUM(f.spend_inr) AS spend_inr,
        SUM(f.leads)     AS leads,
        CAST(SUM(f.spend_inr) / NULLIF(SUM(f.leads), 0) AS DECIMAL(10,2)) AS cpl_inr
    FROM dbo.fact_weekly_performance AS f
    JOIN dbo.dim_campaign AS c
        ON c.campaign_id = f.campaign_id
    GROUP BY f.week_start, c.industry
) AS w;
GO
