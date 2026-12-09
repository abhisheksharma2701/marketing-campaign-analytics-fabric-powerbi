# Power BI – DAX measures

The Power BI report connects to the Fabric Warehouse (Direct Lake / SQL endpoint)
and uses the two tables `dim_campaign` and `fact_weekly_performance`,
related on `campaign_id` (one-to-many, single direction).

Create these measures in the `fact_weekly_performance` table.

```DAX
Total Spend = SUM ( fact_weekly_performance[spend_inr] )

Total Impressions = SUM ( fact_weekly_performance[impressions] )

Total Clicks = SUM ( fact_weekly_performance[clicks] )

Total Leads = SUM ( fact_weekly_performance[leads] )

Qualified Leads = SUM ( fact_weekly_performance[qualified_leads] )

CTR % = DIVIDE ( [Total Clicks], [Total Impressions] )

CPC = DIVIDE ( [Total Spend], [Total Clicks] )

Lead CVR % = DIVIDE ( [Total Leads], [Total Clicks] )

CPL = DIVIDE ( [Total Spend], [Total Leads] )

Cost per Qualified Lead = DIVIDE ( [Total Spend], [Qualified Leads] )

Qualified Rate % = DIVIDE ( [Qualified Leads], [Total Leads] )

Share of Spend % =
DIVIDE (
    [Total Spend],
    CALCULATE ( [Total Spend], ALLSELECTED ( dim_campaign[channel] ) )
)

Share of Qualified Leads % =
DIVIDE (
    [Qualified Leads],
    CALCULATE ( [Qualified Leads], ALLSELECTED ( dim_campaign[channel] ) )
)

CPL Previous Week =
VAR CurrentWeek = MAX ( fact_weekly_performance[week_start] )
RETURN
    CALCULATE (
        [CPL],
        fact_weekly_performance[week_start] = CurrentWeek - 7
    )

CPL WoW % = DIVIDE ( [CPL] - [CPL Previous Week], [CPL Previous Week] )
```

Format `CTR %`, `Lead CVR %`, `Qualified Rate %`, both share measures and `CPL WoW %`
as percentages; format spend and cost measures as currency (₹, 0 decimals).
