-- ==============================================================================
-- 02_advanced_queries.sql
-- Description: Advanced analytics using Window Functions, CTEs, and CASE statements.
--              These queries represent the Decision Science use cases.
-- ==============================================================================

-- 1. Product Reorder Probability (CTE & Aggregation)
-- Insight: Calculates probability that a product will be bought again (High probability = staple item).
WITH product_reorder_stats AS (
    SELECT 
        product_id,
        COUNT(*) AS total_purchases,
        SUM(reordered) AS total_reorders
    FROM order_products_prior
    GROUP BY product_id
)
SELECT 
    p.product_name,
    prs.total_purchases,
    prs.total_reorders,
    CAST(prs.total_reorders AS FLOAT) / prs.total_purchases AS reorder_probability
FROM product_reorder_stats prs
JOIN products p ON prs.product_id = p.product_id
WHERE prs.total_purchases > 100 -- Filter out novelty items
ORDER BY reorder_probability DESC
LIMIT 15;


-- 2. Customer Segmentation (RFM: Recency, Frequency)
-- Insight: Segments customers based on how recently and frequently they order.
WITH user_metrics AS (
    SELECT 
        user_id,
        COUNT(order_id) AS total_orders,
        MIN(days_since_prior_order) AS min_days_since,
        AVG(days_since_prior_order) AS avg_days_between_orders
    FROM orders
    WHERE eval_set = 'prior'
    GROUP BY user_id
)
SELECT 
    user_id,
    total_orders,
    avg_days_between_orders,
    CASE 
        WHEN total_orders > 30 AND avg_days_between_orders < 7 THEN 'Champion'
        WHEN total_orders >= 10 AND avg_days_between_orders <= 14 THEN 'Loyal Customer'
        WHEN total_orders < 5 AND avg_days_between_orders > 21 THEN 'At Risk / Churning'
        ELSE 'Regular Customer'
    END AS customer_segment
FROM user_metrics
ORDER BY total_orders DESC
LIMIT 20;


-- 3. Market Basket Analysis (Self-Join directly identifying Co-Purchases)
-- Insight: Identifies combinations of products bought together frequently in the same cart.
-- NOTE: We are running this on a subset (first 10,000 orders) because a self-join 
-- on 32 million rows takes hours on a local machine and locks the database.
WITH sampled_ops AS (
    SELECT order_id, product_id 
    FROM order_products_prior 
    WHERE order_id < 10000
)
SELECT 
    p1.product_name AS product_A,
    p2.product_name AS product_B,
    COUNT(*) AS times_bought_together
FROM sampled_ops op1
JOIN sampled_ops op2 
    ON op1.order_id = op2.order_id 
    AND op1.product_id < op2.product_id -- avoid duplicates (A-B and B-A)
JOIN products p1 ON op1.product_id = p1.product_id
JOIN products p2 ON op2.product_id = p2.product_id
GROUP BY p1.product_name, p2.product_name
ORDER BY times_bought_together DESC
LIMIT 10;


-- 4. Cumulative Orders over time per Department (Window Function)
-- Insight: Computes a running total of products sold partitioned by department across hour of day.
WITH department_hourly_sales AS (
    SELECT 
        d.department,
        o.order_hour_of_day,
        COUNT(op.product_id) AS items_sold
    FROM order_products_prior op
    JOIN orders o ON op.order_id = o.order_id
    JOIN products p ON op.product_id = p.product_id
    JOIN departments d ON p.department_id = d.department_id
    GROUP BY d.department, o.order_hour_of_day
)
SELECT 
    department,
    order_hour_of_day,
    items_sold,
    SUM(items_sold) OVER (
        PARTITION BY department 
        ORDER BY order_hour_of_day 
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_items_sold
FROM department_hourly_sales
ORDER BY department, order_hour_of_day;
