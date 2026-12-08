
-- =========================================================
-- PROJECT: Olist Market & Logistics Intelligence
-- FILE: 01_data_validation.sql
-- PURPOSE: Validate source tables and dataset integrity
-- DATABASE: olist_analytics_project1
-- =========================================================


-- 1. Check row counts of core tables

SELECT 'customers' AS table_name, COUNT(*) AS total_rows
FROM customers

UNION ALL

SELECT 'orders', COUNT(*) FROM orders

UNION ALL

SELECT 'order_items', COUNT(*) FROM order_items

UNION ALL

SELECT 'order_reviews', COUNT(*) FROM order_reviews

UNION ALL

SELECT 'products', COUNT(*) FROM products

UNION ALL

SELECT 'sellers', COUNT(*) FROM sellers;


-- 2. Check customer distribution between PB and SP

SELECT
    customer_state,
    COUNT(*) AS total_customers
FROM customers
WHERE customer_state IN ('PB', 'SP')
GROUP BY customer_state
ORDER BY customer_state;


-- 3. Check order status distribution

SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- 4. Check duplicate order-item keys

SELECT
    order_id,
    order_item_id,
    COUNT(*) AS duplicate_count
FROM order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;


-- 5. Check missing values in important order-item fields

SELECT
    COUNT(*) AS total_items,
    COUNT(*) FILTER (WHERE price IS NULL) AS missing_price,
    COUNT(*) FILTER (WHERE freight_value IS NULL) AS missing_freight
FROM order_items;


-- 6. Check PB and SP delivered order counts

SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS delivered_orders
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND c.customer_state IN ('PB', 'SP')
GROUP BY c.customer_state
ORDER BY c.customer_state;
