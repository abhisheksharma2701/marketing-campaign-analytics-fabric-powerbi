"""
Generates the simulated dataset used in this project.

No real client data is used anywhere in this repo. The numbers are simulated
to look like typical Indian BFSI and EdTech paid-media campaigns
(Google Search, Meta, LinkedIn), so the analysis can be shared publicly.

Run:  python scripts/generate_data.py
Output: data/campaigns.csv, data/weekly_performance.csv
"""
import numpy as np
import pandas as pd
from pathlib import Path

rng = np.random.default_rng(42)
OUT = Path(__file__).resolve().parent.parent / "data"
OUT.mkdir(exist_ok=True)

# campaign_id, name, industry, channel, objective,
# base CPC (INR), base CTR, click->lead rate, lead->qualified rate, weekly budget (INR)
campaigns = [
    ("C01", "Term Insurance - Search",        "BFSI",   "Google Search", "Lead Gen", 38, 0.065, 0.075, 0.42, 450000),
    ("C02", "Term Insurance - Prospecting",   "BFSI",   "Meta",          "Lead Gen",  9, 0.012, 0.030, 0.22, 380000),
    ("C03", "Retirement Plan - Remarketing",  "BFSI",   "Meta",          "Lead Gen", 11, 0.018, 0.045, 0.35, 150000),
    ("C04", "Group Insurance - B2B",          "BFSI",   "LinkedIn",      "Lead Gen", 95, 0.006, 0.060, 0.55, 220000),
    ("C05", "Data Science Course - Search",   "EdTech", "Google Search", "Lead Gen", 28, 0.058, 0.090, 0.38, 400000),
    ("C06", "Coding Bootcamp - Prospecting",  "EdTech", "Meta",          "Lead Gen",  7, 0.014, 0.038, 0.20, 420000),
    ("C07", "Scholarship Test - Lookalike",   "EdTech", "Meta",          "Lead Gen",  8, 0.016, 0.052, 0.30, 260000),
    ("C08", "Upskilling - Working Pros",      "EdTech", "LinkedIn",      "Lead Gen", 80, 0.005, 0.050, 0.48, 180000),
]

weeks = pd.date_range("2025-01-06", periods=26, freq="W-MON")

rows = []
for (cid, name, ind, ch, obj, cpc, ctr, cvr, qrate, budget) in campaigns:
    for i, wk in enumerate(weeks):
        # mild seasonality + noise; EdTech peaks around Jan and May-Jun admissions
        season = 1.0
        if ind == "EdTech" and (wk.month in (1, 5, 6)):
            season = 1.15
        if ind == "BFSI" and wk.month == 3:  # tax-saving season
            season = 1.20
        # learning effect: search campaigns get slightly more efficient over time
        learn = 1 - 0.004 * i if ch == "Google Search" else 1.0

        spend = budget * season * rng.normal(1.0, 0.08)
        cpc_w = cpc * learn * rng.normal(1.0, 0.07)
        clicks = int(spend / cpc_w)
        impressions = int(clicks / (ctr * rng.normal(1.0, 0.06)))
        leads = int(clicks * cvr * season * rng.normal(1.0, 0.10))
        qualified = int(leads * qrate * rng.normal(1.0, 0.08))
        rows.append({
            "week_start": wk.date().isoformat(),
            "campaign_id": cid,
            "impressions": impressions,
            "clicks": clicks,
            "spend_inr": round(spend, 2),
            "leads": leads,
            "qualified_leads": qualified,
        })

pd.DataFrame(
    [{"campaign_id": c[0], "campaign_name": c[1], "industry": c[2],
      "channel": c[3], "objective": c[4]} for c in campaigns]
).to_csv(OUT / "campaigns.csv", index=False)

pd.DataFrame(rows).to_csv(OUT / "weekly_performance.csv", index=False)
print(f"Wrote {len(campaigns)} campaigns and {len(rows)} weekly rows to {OUT}")
