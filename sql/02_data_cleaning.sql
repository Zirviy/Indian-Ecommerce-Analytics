-- Total rows
SELECT COUNT(*) AS total_rows
FROM ecommerce;

-- Check NULLs
SELECT
SUM(customer_id IS NULL) AS null_customer_id,
SUM(session_id IS NULL) AS null_session_id,
SUM(product_id IS NULL) AS null_product_id,
SUM(product_category IS NULL) AS null_product_category,
SUM(revenue IS NULL) AS null_revenue,
SUM(payment_method IS NULL) AS null_payment_method
FROM ecommerce;

-- Revenue sanity check
SELECT MIN(revenue), MAX(revenue)
FROM ecommerce;

-- Distinct categories
SELECT DISTINCT product_category
FROM ecommerce;

-- Cart abandonment flags
SELECT DISTINCT cart_abandoned
FROM ecommerce;