-- ==============================================================================
-- 01_core_metrics.sql
-- Description: Core business metrics calculating top products, general trends,
--              and basic aggregates.
-- ==============================================================================

-- 1. Top 10 Best-Selling Products Overall
-- Insight: Identifies the highest volume products across the entire platform.
SELECT 
    p.product_name,
    COUNT(op.product_id) AS total_sales
FROM order_products_prior op
JOIN products p ON op.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_sales DESC
LIMIT 10;

-- 2. Sales Volume by Department
-- Insight: Shows which departments drive the most traffic.
SELECT 
    d.department,
    COUNT(op.product_id) AS total_products_sold
FROM order_products_prior op
JOIN products p ON op.product_id = p.product_id
JOIN departments d ON p.department_id = d.department_id
GROUP BY d.department
ORDER BY total_products_sold DESC;

-- 3. Busiest Day of the Week & Hour of the Day
-- Insight: Determines peak hours to optimize server load and delivery schedules.
SELECT 
    CASE order_dow 
        WHEN 0 THEN 'Saturday'
        WHEN 1 THEN 'Sunday'
        WHEN 2 THEN 'Monday'
        WHEN 3 THEN 'Tuesday'
        WHEN 4 THEN 'Wednesday'
        WHEN 5 THEN 'Thursday'
        WHEN 6 THEN 'Friday'
    END AS day_of_week,
    order_hour_of_day,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY order_dow, order_hour_of_day
ORDER BY total_orders DESC
LIMIT 10;

-- 4. Average Number of Items per Order
-- Insight: Helps understand average basket size.
SELECT 
    ROUND(AVG(basket_size), 2) AS avg_items_per_order
FROM (
    SELECT 
        order_id, 
        COUNT(product_id) AS basket_size
    FROM order_products_prior
    GROUP BY order_id
) sub;
