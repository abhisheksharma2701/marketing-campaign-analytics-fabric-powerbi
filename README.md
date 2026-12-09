# Paid Media Campaign Analytics — Microsoft Fabric + Power BI

An end-to-end analytics project on paid-media lead-generation campaigns for two industries (**BFSI** and **EdTech**) across **Google Search, Meta and LinkedIn**.
Data is modelled in a **Microsoft Fabric Data Warehouse** with T-SQL, and reported in **Power BI**.

> **Note on data:** all numbers are **simulated** (see `scripts/generate_data.py`) to look like typical Indian paid-media campaigns. No client data is used.

## Business question

A marketing team spends about ₹6.7 Cr over 26 weeks across 8 campaigns. They ask:

1. Which campaigns and channels bring the cheapest **qualified** leads, not just the cheapest leads?
2. Is budget spread across channels in line with where qualified leads come from?
3. Which weeks need an alert because cost per lead jumped?

## Tech stack

| Layer | Tool |
|---|---|
| Storage | Fabric Lakehouse (CSV files in OneLake) |
| Modelling | Fabric Data Warehouse, T-SQL (star schema, KPI views, window functions) |
| Reporting | Power BI (DAX measures, one-page review dashboard) |
| Data simulation | Python (Pandas, NumPy) |

## Project structure

```
data/
  campaigns.csv              8 campaigns (dimension)
  weekly_performance.csv     208 rows: 26 weeks x 8 campaigns (fact)
sql/
  01_create_tables.sql       star schema in Fabric Warehouse
  02_load_data.sql           COPY INTO from OneLake
  03_kpi_views.sql           campaign KPIs, channel mix, weekly trend with WoW change
  04_analysis_queries.sql    the business questions above
powerbi/
  dax_measures.md            CTR, CPC, CPL, cost per qualified lead, share of spend, CPL WoW
  dashboard_layout.md        page layout and visuals
scripts/
  generate_data.py           how the simulated data was created
```

## Data model

`dim_campaign` (campaign_id, name, industry, channel, objective) → one-to-many → `fact_weekly_performance` (week, impressions, clicks, spend, leads, qualified leads).

## Key findings

| Channel | CPL (₹) | Cost per qualified lead (₹) | Qualified rate |
|---|---|---|---|
| Meta | 195 | 801 | 24% |
| Google Search | 353 | 901 | 39% |
| LinkedIn | 1,512 | 2,960 | 51% |

1. **Cheap leads are not the same as good leads.** Meta has the lowest CPL, but only about 1 in 4 of its leads qualify. Google Search costs more per lead but qualifies 39%, so the gap in cost per *qualified* lead is much smaller (₹801 vs ₹901).
2. **LinkedIn is over-funded in both industries.** It takes about 18% of BFSI spend and 14% of EdTech spend but brings only 7.5% and 3.7% of qualified leads. Moving about 10 points of budget from LinkedIn to Meta is the clearest win (query Q2).
3. **Remarketing and lookalike audiences work best.** The cheapest qualified leads come from *Retirement Plan – Remarketing* (₹648) in BFSI and *Scholarship Test – Lookalike* (₹502) in EdTech.
4. **Four weeks needed a CPL alert.** CPL rose more than 15% week over week in four weeks (query Q4). The biggest jump was BFSI in the week of 7 Apr 2025 (+38%), right after the March tax-saving peak.

## Recommendations

- Shift budget from LinkedIn to Meta remarketing and lookalike audiences, and keep LinkedIn only for B2B group insurance with a tighter audience.
- Report **cost per qualified lead** to clients as the main KPI, with CPL as a secondary one.
- Set a weekly alert when CPL rises more than 15% week over week.

## How to run

1. Create a Fabric workspace with a Lakehouse and a Warehouse.
2. Upload the two CSVs to the Lakehouse **Files** area.
3. Run `sql/01_create_tables.sql`, then `sql/02_load_data.sql` (paste your file paths), then `sql/03_kpi_views.sql`.
4. Run `sql/04_analysis_queries.sql` to see the answers.
5. In Power BI, connect to the Warehouse, add the measures from `powerbi/dax_measures.md`, and build the page in `powerbi/dashboard_layout.md`.

## Author

**Abhishek Kumar Sharma** — marketing and decision analytics · [LinkedIn](https://linkedin.com/in/abhishek2k7)
