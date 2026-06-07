-- Revenue by Day of Week
SELECT
    visit_day,
    COUNT(*) AS sessions,
    SUM(purchased) AS purchases,
    SUM(revenue) AS total_revenue,
    ROUND(SUM(purchased) * 100.0 / COUNT(*), 2) AS conversion_rate_pct
FROM ecommerce
GROUP BY visit_day
ORDER BY total_revenue DESC;

-- Engagement vs Conversion (CASE bucketing)
SELECT
    CASE
        WHEN pages_viewed <= 3  THEN 'Low Engagement (1-3 pages)'
        WHEN pages_viewed <= 7  THEN 'Medium Engagement (4-7 pages)'
        WHEN pages_viewed <= 12 THEN 'High Engagement (8-12 pages)'
        ELSE 'Power Browser (12+ pages)'
    END AS engagement_bucket,
    COUNT(*)                                         AS sessions,
    SUM(purchased)                                   AS purchases,
    ROUND(SUM(purchased) * 100.0 / COUNT(*), 2)      AS conversion_rate_pct,
    ROUND(AVG(CASE WHEN purchased = 1 THEN revenue END), 2) AS avg_revenue
FROM ecommerce
GROUP BY engagement_bucket
ORDER BY conversion_rate_pct DESC;

-- Revenue Buckets: High vs Low Value Orders (CASE)
SELECT
    CASE
        WHEN revenue = 0        THEN 'No Revenue'
        WHEN revenue < 500      THEN 'Low (<500)'
        WHEN revenue < 1500     THEN 'Mid (500-1499)'
        WHEN revenue < 3000     THEN 'High (1500-2999)'
        ELSE 'Premium (3000+)'
    END AS revenue_bucket,
    COUNT(*)                    AS order_count,
    ROUND(AVG(revenue), 2)      AS avg_revenue,
    SUM(revenue)                AS total_revenue
FROM ecommerce
GROUP BY revenue_bucket
ORDER BY avg_revenue DESC;

-- Category + Device Cross Analysis
SELECT
    product_category,
    device_type,
    COUNT(*)                                         AS sessions,
    SUM(purchased)                                   AS purchases,
    ROUND(SUM(purchased) * 100.0 / COUNT(*), 2)      AS conversion_pct,
    SUM(revenue)                                     AS total_revenue
FROM ecommerce
GROUP BY product_category, device_type
ORDER BY product_category, total_revenue DESC;

-- Time on Site vs Conversion (CASE bucketing)
SELECT
    CASE
        WHEN time_on_site_sec < 200 THEN 'Quick Visit (<200s)'
        WHEN time_on_site_sec < 600 THEN 'Normal Visit (200-599s)'
        WHEN time_on_site_sec < 1200 THEN 'Long Visit (600-1199s)'
        ELSE 'Very Long (1200s+)'
    END AS visit_duration,
    COUNT(*) AS sessions,
    SUM(purchased) AS purchases,
    ROUND(SUM(purchased) * 100.0 / COUNT(*), 2) AS conversion_rate_pct,
    ROUND(AVG(revenue), 2) AS avg_revenue
FROM ecommerce
GROUP BY visit_duration
ORDER BY conversion_rate_pct DESC;


-- Marketing Channel + Device Combo (Multi-dimension GROUP BY)
SELECT
    marketing_channel,
    device_type,
    COUNT(*)                                         AS sessions,
    SUM(purchased)                                   AS conversions,
    ROUND(SUM(purchased) * 100.0 / COUNT(*), 2)      AS conversion_pct,
    SUM(revenue)                                     AS total_revenue
FROM ecommerce
GROUP BY marketing_channel, device_type
HAVING COUNT(*) > 10
ORDER BY conversion_pct DESC;

-- Top Products by Revenue (CTE)
WITH product_performance AS (
    SELECT
        product_id,
        product_category,
        COUNT(*) AS times_purchased,
        SUM(revenue) AS total_revenue,
        ROUND(AVG(unit_price),2) AS avg_unit_price,
        ROUND(AVG(rating),2) AS avg_rating,
        ROUND(AVG(discount_percent),2) AS avg_discount_given
    FROM ecommerce
    WHERE purchased = 1
    GROUP BY product_id, product_category
)
SELECT *
FROM product_performance
ORDER BY total_revenue DESC
LIMIT 20;

-- Channels Above Average Conversion (CTE + Subquery)
WITH channel_conversion AS (
    SELECT
        marketing_channel,
        COUNT(*)                                         AS total_sessions,
        SUM(purchased)                                   AS purchases,
        ROUND(SUM(purchased) * 100.0 / COUNT(*), 2)      AS conversion_pct
    FROM ecommerce
    GROUP BY marketing_channel
),
overall AS (
    SELECT ROUND(SUM(purchased) * 100.0 / COUNT(*), 2) AS overall_conversion
    FROM ecommerce
)
SELECT
    cc.marketing_channel,
    cc.total_sessions,
    cc.purchases,
    cc.conversion_pct,
    o.overall_conversion,
    ROUND(cc.conversion_pct - o.overall_conversion, 2) AS variance_from_avg
FROM channel_conversion cc, overall o
WHERE cc.conversion_pct > o.overall_conversion
ORDER BY cc.conversion_pct DESC;

