-- ==============================================================================
-- 00_exploratory_data_analysis.sql
-- Description: Initial data exploration, schema validation, and preprocessing
--              checks to understand the dataset scale and data quality before
--              deep-dive analytics.
-- ==============================================================================

-- 1. Dataset Scale (Row Counts)
-- Insight: Demonstrates the sheer volume of the dataset to stakeholders.
SELECT 'departments' AS table_name, COUNT(*) AS row_count FROM departments
UNION ALL
SELECT 'aisles', COUNT(*) FROM aisles
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_products_prior', COUNT(*) FROM order_products_prior
ORDER BY row_count DESC;


-- 2. Data Quality Check: NULL Values in Orders
-- Insight: Understanding missing data. 'days_since_prior_order' will be NULL 
--          if it is a user's very first order. We must account for this in averages!
SELECT 
    COUNT(*) AS total_orders,
    SUM(CASE WHEN days_since_prior_order IS NULL THEN 1 ELSE 0 END) AS first_time_orders,
    SUM(CASE WHEN days_since_prior_order IS NOT NULL THEN 1 ELSE 0 END) AS returning_orders
FROM orders;


-- 3. Preprocessing/Validation: Order Time Distribution Boundaries
-- Insight: Validating that hour_of_day strictly falls between 0 and 23, and 
--          day_of_week falls between 0 and 6. If not, data needs cleaning.
SELECT 
    MIN(order_hour_of_day) AS min_hour,
    MAX(order_hour_of_day) AS max_hour,
    MIN(order_dow) AS min_day,
    MAX(order_dow) AS max_day
FROM orders;


-- 4. Customer Behavior Scale
-- Insight: What is the maximum number of orders a single customer has made?
--          This helps us understand the ceiling for our RFM segmentation later.
SELECT 
    MIN(order_number) AS min_orders_per_user,
    MAX(order_number) AS max_orders_per_user,
    AVG(order_number) AS avg_orders_per_user
FROM orders;


-- 5. Product Portfolio Complexity
-- Insight: How many unique products does the retailer sell, and how are they
--          distributed across departments? (Helps gauge inventory spread).
SELECT 
    d.department,
    COUNT(p.product_id) AS unique_products_in_department
FROM products p
JOIN departments d ON p.department_id = d.department_id
GROUP BY d.department
ORDER BY unique_products_in_department DESC;
