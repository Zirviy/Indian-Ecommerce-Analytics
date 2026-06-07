DESCRIBE ecommerce;

-- Total Records in Dataset
SELECT COUNT(*) AS total_records
FROM ecommerce;

-- Core KPIs: Revenue, Orders, Customers, AOV
SELECT
    SUM(revenue)                          AS total_revenue,
    SUM(purchased) 	                      AS total_orders,
    COUNT(DISTINCT customer_id)           AS unique_customers,
    ROUND(AVG(revenue), 2)                AS avg_order_value,
    ROUND(SUM(revenue) / COUNT(DISTINCT customer_id), 2) AS revenue_per_customer
FROM ecommerce
WHERE purchased = 1;

-- Revenue by Payment Method
SELECT
    payment_method,
    COUNT(*)                    AS order_count,
    SUM(revenue)                AS total_revenue,
    ROUND(AVG(revenue), 2)      AS avg_order_value,
    ROUND(AVG(discount_percent), 2) AS avg_discount_percent
FROM ecommerce
WHERE purchased = 1
GROUP BY payment_method
ORDER BY total_revenue DESC;

-- Device Type Performance
SELECT
    device_type,
    COUNT(*)                                         AS sessions,
    SUM(purchased)                                   AS purchases,
    ROUND(SUM(purchased) * 100.0 / COUNT(*), 2)      AS conversion_rate_pct,
    ROUND(AVG(CASE WHEN purchased = 1 THEN revenue END), 2) AS avg_revenue_when_purchased
FROM ecommerce
GROUP BY device_type
ORDER BY conversion_rate_pct DESC;

-- Marketing Channel Effectiveness
SELECT
    marketing_channel,
    COUNT(*)                                         AS total_sessions,
    SUM(purchased)                                   AS total_purchases,
    ROUND(SUM(purchased) * 100.0 / COUNT(*), 2)      AS conversion_rate_pct,
    SUM(revenue)                                     AS total_revenue,
    ROUND(AVG(revenue), 2)                           AS avg_revenue
FROM ecommerce
GROUP BY marketing_channel
ORDER BY total_revenue DESC;

-- Cart Abandonment Rate by Category
SELECT
    product_category,
    COUNT(*)                                                AS total_add_to_cart,
    SUM(cart_abandoned)                                     AS abandoned,
    SUM(purchased)                                          AS purchased,
    ROUND(SUM(cart_abandoned) * 100.0 / COUNT(*), 2)        AS abandonment_rate_pct
FROM ecommerce
WHERE added_to_cart = 1
GROUP BY product_category
ORDER BY abandonment_rate_pct DESC;

-- User Type Behaviour (New vs Returning)
SELECT
    user_type,
    COUNT(*)                                         AS sessions,
    SUM(purchased)                                   AS purchases,
    ROUND(SUM(purchased) * 100.0 / COUNT(*), 2)      AS conversion_rate_pct,
    ROUND(AVG(CASE WHEN purchased = 1 THEN revenue END), 2) AS avg_spend,
    ROUND(AVG(pages_viewed), 1)                      AS avg_pages_viewed,
    ROUND(AVG(time_on_site_sec), 1)                      AS avg_time_on_site
FROM ecommerce
GROUP BY user_type
ORDER BY conversion_rate_pct DESC;

-- Rating Distribution
SELECT
    rating,
    COUNT(*)                                                        AS count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2)             AS pct_of_total
FROM ecommerce
WHERE purchased = 1 AND rating IS NOT NULL
GROUP BY rating
ORDER BY rating DESC;

SELECT * FROM ecommerce;
SELECT COUNT(*) FROM ecommerce;