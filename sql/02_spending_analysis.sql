-- =========================================================
-- PROJECT: Olist Market & Logistics Intelligence
-- FILE: 02_spending_analysis.sql
-- ANALYSIS: PB vs SP customer spending
-- =========================================================

WITH order_spending AS (
    SELECT
        order_id,
        SUM(price) AS item_value,
        SUM(freight_value) AS freight_value
    FROM order_items
    GROUP BY order_id
)

SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    ROUND(AVG(os.item_value)::numeric, 2) AS avg_item_spend,
    ROUND(AVG(os.freight_value)::numeric, 2) AS avg_freight,
    ROUND(AVG(os.item_value + os.freight_value)::numeric, 2)
        AS avg_total_spend
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_spending os
    ON o.order_id = os.order_id
WHERE o.order_status = 'delivered'
  AND c.customer_state IN ('PB', 'SP')
GROUP BY c.customer_state
ORDER BY c.customer_state;

-- 2. Average number of items per delivered order

WITH order_item_counts AS (
    SELECT
        order_id,
        COUNT(*) AS item_count
    FROM order_items
    GROUP BY order_id
)

SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    ROUND(AVG(oi.item_count)::numeric, 2) AS avg_items_per_order,
    PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY oi.item_count) AS median_items_per_order
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_item_counts oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
  AND c.customer_state IN ('PB', 'SP')
GROUP BY c.customer_state
ORDER BY c.customer_state;

-- 3. Average item price and freight per item

SELECT
    c.customer_state,
    COUNT(*) AS total_items,
    ROUND(AVG(oi.price)::numeric, 2) AS avg_item_price,
    ROUND(AVG(oi.freight_value)::numeric, 2) AS avg_freight_per_item
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
  AND c.customer_state IN ('PB', 'SP')
GROUP BY c.customer_state
ORDER BY c.customer_state;

-- 4. Category-level comparison between PB and SP

SELECT
    c.customer_state,
    COALESCE(p.product_category_name, 'unknown') AS category,
    COUNT(*) AS items_sold,
    ROUND(AVG(oi.price)::numeric, 2) AS avg_item_price,
    ROUND(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (PARTITION BY c.customer_state),
        2
    ) AS item_share_pct
FROM orders o
JOIN customers cs
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN products p
    ON oi.product_id = p.product_id
WHERE o.order_status = 'delivered'
  AND c.customer_state IN ('PB', 'SP')
GROUP BY
    c.customer_state,
    COALESCE(p.product_category_name, 'unknown')
ORDER BY
    category,
    c.customer_state;