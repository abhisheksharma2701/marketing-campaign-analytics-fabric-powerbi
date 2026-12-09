-- =====================================================================
-- 01_create_tables.sql
-- Microsoft Fabric Data Warehouse (T-SQL)
-- Creates a simple star schema: one campaign dimension + one weekly fact.
-- =====================================================================

CREATE TABLE dbo.dim_campaign
(
    campaign_id    VARCHAR(10)  NOT NULL,
    campaign_name  VARCHAR(100) NOT NULL,
    industry       VARCHAR(20)  NOT NULL,   -- BFSI / EdTech
    channel        VARCHAR(30)  NOT NULL,   -- Google Search / Meta / LinkedIn
    objective      VARCHAR(30)  NOT NULL
);

CREATE TABLE dbo.fact_weekly_performance
(
    week_start       DATE           NOT NULL,
    campaign_id      VARCHAR(10)    NOT NULL,
    impressions      BIGINT         NOT NULL,
    clicks           INT            NOT NULL,
    spend_inr        DECIMAL(18,2)  NOT NULL,
    leads            INT            NOT NULL,
    qualified_leads  INT            NOT NULL
);
