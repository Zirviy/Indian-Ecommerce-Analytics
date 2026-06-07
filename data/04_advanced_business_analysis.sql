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

USE ecommerce_db;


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

use ecommerce_db;

--  ROW_NUMBER: Rank All Customers by Revenue
SELECT
    customer_id,
    SUM(revenue)          AS total_revenue,
    COUNT(*)              AS total_sessions,
    SUM(purchased)        AS total_purchases,
    ROW_NUMBER() OVER (ORDER BY SUM(revenue) DESC) AS revenue_rank
FROM ecommerce
GROUP BY customer_id
ORDER BY revenue_rank
LIMIT 25;

-- RANK: Rank Products by Revenue (Show Ties)
WITH product_rev AS (
    SELECT
        product_id,
        product_category,
        SUM(revenue) AS total_revenue
    FROM ecommerce
    WHERE purchased = 1
    GROUP BY product_id, product_category
)
SELECT
    product_id,
    product_category,
    total_revenue,
    RANK()       OVER (ORDER BY total_revenue DESC) AS revenue_rank,
    DENSE_RANK() OVER (ORDER BY total_revenue DESC) AS dense_revenue_rank
FROM product_rev
ORDER BY total_revenue DESC
LIMIT 20;


-- DENSE_RANK: Rank Categories Within Each Device Type (PARTITION BY)
WITH device_cat AS (
    SELECT
        device_type,
        product_category,
        SUM(revenue)  AS total_revenue,
        COUNT(*)      AS orders
    FROM ecommerce
    WHERE purchased = 1
    GROUP BY device_type, product_category
)
SELECT
    device_type,
    product_category,
    total_revenue,
    orders,
    DENSE_RANK() OVER (
        PARTITION BY device_type
        ORDER BY total_revenue DESC
    ) AS category_rank_within_device
FROM device_cat
ORDER BY device_type, category_rank_within_device;


-- Top Product per Category (PARTITION BY + RANK)
WITH product_cat_rev AS (
    SELECT
        product_id,
        product_category,
        SUM(revenue)   AS total_revenue,
        COUNT(*)       AS purchase_count,
        RANK() OVER (
            PARTITION BY product_category
            ORDER BY SUM(revenue) DESC
        ) AS rank_within_category
    FROM ecommerce
    WHERE purchased = 1
    GROUP BY product_id, product_category
)
SELECT *
FROM product_cat_rev
WHERE rank_within_category = 1
ORDER BY total_revenue DESC;


-- Running Revenue Total by Category (SUM OVER)
WITH cat_revenue AS (
    SELECT
        product_category,
        SUM(revenue) AS category_revenue
    FROM ecommerce
    WHERE purchased = 1
    GROUP BY product_category
)
SELECT
    product_category,
    category_revenue,
    SUM(category_revenue) OVER (ORDER BY category_revenue DESC)        AS running_total,
    ROUND(category_revenue * 100.0 / SUM(category_revenue) OVER (), 2) AS pct_of_total,
    ROUND(SUM(category_revenue) OVER (ORDER BY category_revenue DESC)
          * 100.0 / SUM(category_revenue) OVER (), 2)                  AS cumulative_pct
FROM cat_revenue
ORDER BY category_revenue DESC;


-- Customer Spend Quartiles (NTILE)
WITH customer_spend AS (
    SELECT
        customer_id,
        SUM(revenue)     AS total_spend,
        COUNT(*)         AS sessions,
        SUM(purchased)   AS purchases
    FROM ecommerce
    GROUP BY customer_id
)
SELECT
    customer_id,
    total_spend,
    sessions,
    purchases,
    NTILE(4) OVER (ORDER BY total_spend DESC) AS spend_quartile
FROM customer_spend
ORDER BY total_spend DESC;

-- Conversion Funnel Analysis
SELECT
    COUNT(*)                                                   AS total_sessions,
    SUM(added_to_cart)                                         AS added_to_cart,
    SUM(purchased)                                             AS purchased,
    ROUND(SUM(added_to_cart) * 100.0 / COUNT(*), 2)            AS add_to_cart_rate_pct,
    ROUND(SUM(purchased) * 100.0 / COUNT(*), 2)                AS overall_conversion_pct,
    ROUND(SUM(purchased) * 100.0 / NULLIF(SUM(added_to_cart), 0), 2) AS cart_to_purchase_pct
FROM ecommerce;

-- Channel + Category Revenue Matrix (Advanced CTE)
WITH channel_cat AS (
    SELECT
        marketing_channel,
        product_category,
        SUM(revenue)    AS total_revenue,
        COUNT(*)        AS orders,
        DENSE_RANK() OVER (
            PARTITION BY product_category
            ORDER BY SUM(revenue) DESC
        ) AS channel_rank_in_category
    FROM ecommerce
    WHERE purchased = 1
    GROUP BY marketing_channel, product_category
)
SELECT *
FROM channel_cat
WHERE channel_rank_in_category = 1
ORDER BY total_revenue DESC;

-- Customer Recency Segmentation (NTILE + CTE)
WITH customer_stats AS (
    SELECT
        customer_id,
        COUNT(*)          AS total_sessions,
        SUM(purchased)    AS total_purchases,
        SUM(revenue)      AS total_revenue,
        MAX(visit_day)    AS last_visit_day,
        MIN(visit_day)    AS first_visit_day
    FROM ecommerce
    GROUP BY customer_id
),
quartiled AS (
    SELECT
        *,
        NTILE(4) OVER (ORDER BY last_visit_day DESC) AS recency_quartile
    FROM customer_stats
)
SELECT
    CASE recency_quartile
        WHEN 1 THEN 'Active (Most Recent)'
        WHEN 2 THEN 'Lapsing'
        WHEN 3 THEN 'At Risk'
        WHEN 4 THEN 'Churned (Oldest)'
    END AS customer_segment,
    COUNT(*)                        AS customers,
    SUM(total_purchases)            AS total_purchases,
    ROUND(SUM(total_revenue), 2)    AS segment_revenue,
    ROUND(AVG(total_revenue), 2)    AS avg_revenue_per_customer
FROM quartiled
GROUP BY recency_quartile
ORDER BY recency_quartile;


-- Full Business Summary: Channel × Category × Device (Showstopper Query)
WITH full_combo AS (
    SELECT
        marketing_channel,
        product_category,
        device_type,
        COUNT(*)                                         AS sessions,
        SUM(purchased)                                   AS purchases,
        ROUND(SUM(purchased) * 100.0 / COUNT(*), 2)      AS conversion_pct,
        SUM(revenue)                                     AS total_revenue,
        ROUND(AVG(revenue), 2)                           AS avg_revenue
    FROM ecommerce
    GROUP BY marketing_channel, product_category, device_type
    HAVING COUNT(*) >= 5
),
ranked AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY marketing_channel
            ORDER BY total_revenue DESC
        ) AS rank_within_channel
    FROM full_combo
)
SELECT *
FROM ranked
WHERE rank_within_channel <= 3
ORDER BY marketing_channel, rank_within_channel;