-- =====================================================================
-- 04_analysis_queries.sql
-- Business questions answered on top of the KPI views.
-- =====================================================================

-- Q1. Which campaigns get the cheapest QUALIFIED leads in each industry?
--     (cheap leads that never qualify are not really cheap)
SELECT
    industry,
    campaign_name,
    channel,
    cpl_inr,
    cost_per_qualified_lead_inr,
    RANK() OVER (PARTITION BY industry ORDER BY cost_per_qualified_lead_inr) AS efficiency_rank
FROM dbo.vw_campaign_kpis
ORDER BY industry, efficiency_rank;

-- Q2. Where is budget over- or under-working?
--     A channel taking a bigger share of spend than its share of qualified
--     leads is a candidate to cut; the opposite is a candidate to scale.
SELECT
    industry,
    channel,
    share_of_spend_pct,
    share_of_qualified_leads_pct,
    CAST(share_of_qualified_leads_pct - share_of_spend_pct AS DECIMAL(10,2)) AS gap_pct_points,
    CASE
        WHEN share_of_qualified_leads_pct - share_of_spend_pct >= 5  THEN 'Scale up'
        WHEN share_of_qualified_leads_pct - share_of_spend_pct <= -5 THEN 'Cut back'
        ELSE 'Hold'
    END AS recommendation
FROM dbo.vw_channel_mix
ORDER BY industry, gap_pct_points DESC;

-- Q3. Cheap lead vs good lead: compare raw CPL with cost per qualified lead
SELECT
    channel,
    CAST(SUM(spend_inr) / NULLIF(SUM(leads), 0) AS DECIMAL(10,2))            AS cpl_inr,
    CAST(SUM(spend_inr) / NULLIF(SUM(qualified_leads), 0) AS DECIMAL(10,2))  AS cost_per_qualified_lead_inr,
    CAST(SUM(qualified_leads) * 100.0 / NULLIF(SUM(leads), 0) AS DECIMAL(10,2)) AS qualified_rate_pct
FROM dbo.vw_campaign_kpis
GROUP BY channel
ORDER BY cost_per_qualified_lead_inr;

-- Q4. Weeks where CPL jumped more than 15% week over week (for alerts)
SELECT week_start, industry, cpl_inr, cpl_wow_change_pct
FROM dbo.vw_weekly_trend
WHERE cpl_wow_change_pct > 15
ORDER BY week_start, industry;
