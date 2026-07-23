# 📊 Market ROI Analysis — Influencer Marketing Campaign Performance

An end-to-end analytics project that evaluates the ROI of influencer marketing campaigns across four platforms (Instagram, TikTok, Twitter, YouTube). The project uses **PostgreSQL** for data modeling and aggregation, and **Power BI** for an interactive executive dashboard.

---

## 🎯 Objective

Marketing teams run influencer campaigns across multiple platforms, categories, and durations — but without a consolidated view, it's hard to know **where the ROI actually comes from**. This project answers:

- Which platform drives the most reach, engagement, and sales?
- Which influence category (Food, Tech, Travel, Fashion, Beauty, Gaming, Fitness) performs best — and does that answer change by platform?
- Which campaign type performs best on each platform?
- Does campaign duration affect engagement and sales rate?
- What does the monthly sales trend look like?
- What are the overall engagement rate, sales rate, and sales-per-engagement (core ROI metrics)?

---

## 🛠 Tech Stack

| Layer | Tool |
|---|---|
| Data staging | Excel |
| Data modeling & analysis | PostgreSQL (Views, CTEs, Window Functions) |
| Visualization | Power BI |

---

## 🗂 Dataset

Single source table `roi` with the following fields:

`campaign_id`, `platform`, `influence_category`, `campaign_type`, `start_date`, `end_date`, `campaign_duration_days`, `estimate_reach`, `engagement`, `product_sale`

*(Sample/synthetic dataset — built for portfolio and learning purposes.)*

---

## 🧮 SQL Approach

The SQL layer (see [`sql/market_roi_analysis.sql`](sql/market_roi_analysis.sql)) is organized into three stages:

**1. Data Quality Checks**
Row counts, null checks, duplicate `campaign_id` detection, invalid date ranges, and negative-value checks — before any analysis is trusted.

**2. Reusable Views**
Six views power the dashboard directly, so Power BI never queries raw data:
- `vw_roi_kpi` — overall KPI summary (engagement rate, sales rate, sales-per-engagement)
- `vw_platform_performance` — performance grouped by platform
- `vw_category_performance` — performance by platform + influence category
- `vw_campaign_type_performance` — performance by platform + campaign type
- `vw_monthly_trend` — monthly reach/engagement/sales trend
- `vw_duration_bucket` — performance grouped by campaign duration buckets

**3. Insight Queries**
Ranking and "best performer" queries — including a **window function** (`ROW_NUMBER() OVER (PARTITION BY platform ...)`) wrapped in a **CTE** to find the single best-performing category and campaign type *per platform*, and a Top-10 campaigns leaderboard.

Key techniques used: `GROUP BY`, `CASE WHEN` bucketing, `NULLIF()` to prevent divide-by-zero in rate calculations, CTEs for readability, and window functions for per-group ranking.

---

## 📈 Dashboard

![Dashboard Overview](screenshots/dashboard_overview.png)

**Visuals included:**
- Sum of `product_sale` by influence category and platform (clustered bar)
- Sum of `total_sales` by platform (bar)
- Sum of `total_sales` by Year and Month (line trend)
- KPI cards: Total Sales, Total Engagement, Total Reach

*(Add your own screenshots to the `screenshots/` folder and update the image paths above.)*

---

## 💡 Key Insights

- **Instagram leads all platforms in total sales**, followed by YouTube and TikTok, with Twitter trailing significantly.
- *(Update this section with exact figures/percentages once your final dashboard numbers are locked — pull them straight from `vw_platform_performance` and `vw_roi_kpi`.)*

---

## 🚀 How to Reproduce

1. Clone this repo
2. Load the `roi` dataset into PostgreSQL
3. Run [`sql/market_roi_analysis.sql`](sql/market_roi_analysis.sql) to create all views and run the data-quality/insight queries
4. Connect Power BI to the PostgreSQL database (or the views directly)
5. Open the `.pbix` dashboard file

---

## 📁 Repo Structure

```
Market-ROI-Analysis/
├── README.md
├── sql/
│   └── market_roi_analysis.sql
├── screenshots/
│   └── (dashboard images)
└── Market_ROI_Dashboard.pbix
```

---

## 🔗 Connect

- GitHub: [Ankit-Kumar43](https://github.com/Ankit-Kumar43)
- LinkedIn: [ankit-kumar-881034396](https://linkedin.com/in/ankit-kumar-881034396)
