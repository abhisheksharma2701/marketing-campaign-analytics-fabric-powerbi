# Power BI – dashboard layout

One page, built for a client weekly review. Slicers at the top: **Industry**, **Channel**, **Week range**.

| Area | Visual | Fields |
|---|---|---|
| Top row | 5 KPI cards | Total Spend, Total Leads, CPL, Qualified Leads, Cost per Qualified Lead |
| Middle left | Clustered bar | Channel × (CPL, Cost per Qualified Lead) |
| Middle right | Clustered bar | Channel × (Share of Spend %, Share of Qualified Leads %) |
| Bottom left | Line chart | week_start × CPL, legend = Industry |
| Bottom right | Table | Campaign name, Channel, Spend, Leads, CPL, Qualified Rate %, Cost per Qualified Lead (conditional formatting on the last column) |

Conditional formatting: highlight `CPL WoW %` above 15% in red in the table,
matching query Q4 in `sql/04_analysis_queries.sql`.

Save a screenshot of the finished page as `images/dashboard.png` so it shows in the README.
