/* ============================================================
   MARKET ROI ANALYSIS — Influencer Marketing Campaign Performance
   Author: Ankit Kumar
   Stack: PostgreSQL
   ============================================================ */


/* ------------------------------------------------------------
   SECTION 1: DATA QUALITY CHECKS
   ------------------------------------------------------------ */

-- 1.1 Row count sanity check
SELECT COUNT(*) AS total_rows
FROM roi;

-- 1.2 Distinct value counts (understand dataset shape)
SELECT
    COUNT(DISTINCT campaign_id) AS total_campaigns,
    COUNT(DISTINCT platform) AS total_platforms,
    COUNT(DISTINCT influence_category) AS total_categories,
    COUNT(DISTINCT campaign_type) AS total_campaign_types
FROM roi;

-- 1.3 Null check on key fields
SELECT *
FROM roi
WHERE campaign_id IS NULL
   OR platform IS NULL
   OR start_date IS NULL
   OR end_date IS NULL
   OR estimate_reach IS NULL
   OR engagement IS NULL
   OR product_sale IS NULL;

-- 1.4 Duplicate campaign_id check
SELECT campaign_id, COUNT(*) AS occurrences
FROM roi
GROUP BY campaign_id
HAVING COUNT(*) > 1;

-- 1.5 Invalid date logic (end_date before start_date)
SELECT *
FROM roi
WHERE end_date < start_date;

-- 1.6 Negative or zero metric check
SELECT *
FROM roi
WHERE estimate_reach <= 0
   OR engagement < 0
   OR product_sale < 0;


/* ------------------------------------------------------------
   SECTION 2: REUSABLE VIEWS (feed the Power BI dashboard)
   ------------------------------------------------------------ */

-- 2.1 Core KPI View
CREATE OR REPLACE VIEW vw_roi_kpi AS
SELECT
    SUM(estimate_reach) AS total_reach,
    SUM(engagement) AS total_engagement,
    SUM(product_sale) AS total_sales,
    ROUND(SUM(engagement)::numeric / NULLIF(SUM(estimate_reach), 0), 4) AS engagement_rate,
    ROUND(SUM(product_sale)::numeric / NULLIF(SUM(estimate_reach), 0), 4) AS sales_rate,
    ROUND(SUM(product_sale)::numeric / NULLIF(SUM(engagement), 0), 4) AS sales_per_engagement
FROM roi;

-- 2.2 Platform Performance View
CREATE OR REPLACE VIEW vw_platform_performance AS
SELECT
    platform,
    COUNT(*) AS campaign_count,
    SUM(estimate_reach) AS total_reach,
    SUM(engagement) AS total_engagement,
    SUM(product_sale) AS total_sales,
    AVG(campaign_duration_days) AS avg_duration_days,
    ROUND(SUM(engagement)::numeric / NULLIF(SUM(estimate_reach), 0), 4) AS engagement_rate,
    ROUND(SUM(product_sale)::numeric / NULLIF(SUM(estimate_reach), 0), 4) AS sales_rate
FROM roi
GROUP BY platform;

-- 2.3 Category Performance View
CREATE OR REPLACE VIEW vw_category_performance AS
SELECT
    platform,
    TRIM(influence_category) AS influence_category,
    COUNT(*) AS campaign_count,
    SUM(estimate_reach) AS total_reach,
    SUM(engagement) AS total_engagement,
    SUM(product_sale) AS total_sales,
    AVG(campaign_duration_days) AS avg_duration_days,
    ROUND(SUM(engagement)::numeric / NULLIF(SUM(estimate_reach), 0), 4) AS engagement_rate,
    ROUND(SUM(product_sale)::numeric / NULLIF(SUM(estimate_reach), 0), 4) AS sales_rate
FROM roi
GROUP BY platform, TRIM(influence_category);

-- 2.4 Campaign Type Performance View
CREATE OR REPLACE VIEW vw_campaign_type_performance AS
SELECT
    platform,
    TRIM(campaign_type) AS campaign_type,
    COUNT(*) AS campaign_count,
    SUM(estimate_reach) AS total_reach,
    SUM(engagement) AS total_engagement,
    SUM(product_sale) AS total_sales,
    AVG(campaign_duration_days) AS avg_duration_days,
    ROUND(SUM(engagement)::numeric / NULLIF(SUM(estimate_reach), 0), 4) AS engagement_rate,
    ROUND(SUM(product_sale)::numeric / NULLIF(SUM(estimate_reach), 0), 4) AS sales_rate
FROM roi
GROUP BY platform, TRIM(campaign_type);

-- 2.5 Monthly Trend View
CREATE OR REPLACE VIEW vw_monthly_trend AS
SELECT
    DATE_TRUNC('month', start_date) AS month,
    COUNT(*) AS campaign_count,
    SUM(estimate_reach) AS total_reach,
    SUM(engagement) AS total_engagement,
    SUM(product_sale) AS total_sales
FROM roi
GROUP BY DATE_TRUNC('month', start_date);

-- 2.6 Duration Bucket View
CREATE OR REPLACE VIEW vw_duration_bucket AS
SELECT
    CASE
        WHEN campaign_duration_days <= 7 THEN '0-7 days'
        WHEN campaign_duration_days <= 14 THEN '8-14 days'
        WHEN campaign_duration_days <= 21 THEN '15-21 days'
        ELSE '21+ days'
    END AS duration_bucket,
    COUNT(*) AS campaign_count,
    SUM(estimate_reach) AS total_reach,
    SUM(engagement) AS total_engagement,
    SUM(product_sale) AS total_sales,
    ROUND(SUM(engagement)::numeric / NULLIF(SUM(estimate_reach), 0), 4) AS engagement_rate,
    ROUND(SUM(product_sale)::numeric / NULLIF(SUM(estimate_reach), 0), 4) AS sales_rate
FROM roi
GROUP BY 1;


/* ------------------------------------------------------------
   SECTION 3: INSIGHT QUERIES
   ------------------------------------------------------------ */

-- 3.1 Best Platform by Total Sales
SELECT
    platform,
    SUM(product_sale) AS total_sales
FROM roi
GROUP BY platform
ORDER BY total_sales DESC
LIMIT 1;

-- 3.2 Best Platform by Total Engagement
SELECT
    platform,
    COUNT(*) AS campaign_count,
    SUM(estimate_reach) AS total_reach,
    SUM(engagement) AS total_engagement,
    SUM(product_sale) AS total_sales
FROM roi
GROUP BY platform
ORDER BY total_engagement DESC;

-- 3.3 Best Platform by Sales Rate (sales generated per unit of reach)
SELECT
    platform,
    ROUND(SUM(product_sale)::numeric / NULLIF(SUM(estimate_reach), 0), 4) AS sales_rate
FROM roi
GROUP BY platform
ORDER BY sales_rate DESC
LIMIT 1;

-- 3.4 Best Influence Category on Each Platform (window function + CTE)
WITH ranked_category AS (
    SELECT
        platform,
        TRIM(influence_category) AS influence_category,
        SUM(product_sale) AS total_sales,
        ROW_NUMBER() OVER (PARTITION BY platform ORDER BY SUM(product_sale) DESC) AS rn
    FROM roi
    GROUP BY platform, TRIM(influence_category)
)
SELECT platform, influence_category, total_sales
FROM ranked_category
WHERE rn = 1;

-- 3.5 Best Campaign Type on Each Platform (window function + CTE)
WITH ranked_campaign_type AS (
    SELECT
        platform,
        TRIM(campaign_type) AS campaign_type,
        SUM(product_sale) AS total_sales,
        ROW_NUMBER() OVER (PARTITION BY platform ORDER BY SUM(product_sale) DESC) AS rn
    FROM roi
    GROUP BY platform, TRIM(campaign_type)
)
SELECT platform, campaign_type, total_sales
FROM ranked_campaign_type
WHERE rn = 1;

-- 3.6 Top 10 Campaigns by Sales
SELECT
    campaign_id,
    platform,
    TRIM(influence_category) AS influence_category,
    TRIM(campaign_type) AS campaign_type,
    start_date,
    end_date,
    campaign_duration_days,
    estimate_reach,
    engagement,
    product_sale
FROM roi
ORDER BY product_sale DESC, engagement DESC
LIMIT 10;


/* ------------------------------------------------------------
   SECTION 4: FINAL INSIGHT REPORT
   ------------------------------------------------------------ */

SELECT
    'Overall Total Reach' AS metric,
    SUM(estimate_reach)::text AS value
FROM roi
UNION ALL
SELECT
    'Overall Total Engagement',
    SUM(engagement)::text
FROM roi
UNION ALL
SELECT
    'Overall Total Sales',
    SUM(product_sale)::text
FROM roi;
