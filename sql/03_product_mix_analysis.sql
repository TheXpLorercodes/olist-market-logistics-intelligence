-- =========================================================
-- PROJECT: Olist Market & Logistics Intelligence
-- FILE: 03_product_mix_analysis.sql
-- PURPOSE: Compare product purchasing patterns in PB and SP
-- =========================================================

-- 1. Identify products purchased in both states

WITH product_state AS (
    SELECT
        oi.product_id,
        c.customer_state,
        COUNT(*) AS units_sold,
        ROUND(AVG(oi.price)::numeric, 2) AS avg_price
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
      AND c.customer_state IN ('PB', 'SP')
    GROUP BY oi.product_id, c.customer_state
)

SELECT
    product_id,
    MAX(units_sold) FILTER (
        WHERE customer_state = 'PB'
    ) AS pb_units,
    MAX(units_sold) FILTER (
        WHERE customer_state = 'SP'
    ) AS sp_units,
    MAX(avg_price) FILTER (
        WHERE customer_state = 'PB'
    ) AS pb_avg_price,
    MAX(avg_price) FILTER (
        WHERE customer_state = 'SP'
    ) AS sp_avg_price
FROM product_state
GROUP BY product_id
HAVING COUNT(DISTINCT customer_state) = 2
ORDER BY product_id;

WITH product_state AS (
    SELECT
        oi.product_id,
        c.customer_state,
        COUNT(*) AS units_sold,
        AVG(oi.price) AS avg_price
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
      AND c.customer_state IN ('PB', 'SP')
    GROUP BY oi.product_id, c.customer_state
),

matched_products AS (
    SELECT
        product_id,
        MAX(units_sold) FILTER (
            WHERE customer_state = 'PB'
        ) AS pb_units,
        MAX(units_sold) FILTER (
            WHERE customer_state = 'SP'
        ) AS sp_units,
        MAX(avg_price) FILTER (
            WHERE customer_state = 'PB'
        ) AS pb_avg_price,
        MAX(avg_price) FILTER (
            WHERE customer_state = 'SP'
        ) AS sp_avg_price
    FROM product_state
    GROUP BY product_id
    HAVING COUNT(DISTINCT customer_state) = 2
)

SELECT
    COUNT(*) AS matched_products,
    SUM(pb_units) AS pb_units,
    SUM(sp_units) AS sp_units,
    ROUND(
        SUM(pb_units * pb_avg_price) /
        NULLIF(SUM(pb_units), 0), 2
    ) AS pb_weighted_avg_price,
    ROUND(
        SUM(sp_units * sp_avg_price) /
        NULLIF(SUM(sp_units), 0), 2
    ) AS sp_weighted_avg_price
FROM matched_products;


WITH product_state AS (
    SELECT
        oi.product_id,
        c.customer_state,
        COUNT(*) AS units_sold,
        AVG(oi.price) AS avg_price
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
      AND c.customer_state IN ('PB', 'SP')
    GROUP BY oi.product_id, c.customer_state
),

matched AS (
    SELECT
        product_id,
        MAX(units_sold) FILTER (WHERE customer_state = 'PB') AS pb_units,
        MAX(units_sold) FILTER (WHERE customer_state = 'SP') AS sp_units,
        MAX(avg_price) FILTER (WHERE customer_state = 'PB') AS pb_price,
        MAX(avg_price) FILTER (WHERE customer_state = 'SP') AS sp_price
    FROM product_state
    GROUP BY product_id
    HAVING COUNT(DISTINCT customer_state) = 2
),

shares AS (
    SELECT
        *,
        pb_units::numeric / SUM(pb_units) OVER () AS pb_share,
        sp_units::numeric / SUM(sp_units) OVER () AS sp_share
    FROM matched
),

effects AS (
    SELECT
        SUM(
            (pb_share + sp_share) / 2 *
            (pb_price - sp_price)
        ) AS price_effect,

        SUM(
            (pb_price + sp_price) / 2 *
            (pb_share - sp_share)
        ) AS mix_effect
    FROM shares
)

SELECT
    ROUND(price_effect, 2) AS price_effect,
    ROUND(mix_effect, 2) AS product_mix_effect,
    ROUND((price_effect + mix_effect), 2) AS total_difference
FROM effects;

/*
KEY FINDING:
Among 305 products purchased in both PB and SP,
the weighted average item-price gap was R$48.08.

Symmetric decomposition:
- Price effect: R$0.87 (1.8%)
- Product mix effect: R$47.21 (98.2%)

Interpretation:
The price gap is primarily associated with differences
in product purchasing mix, not average prices for the
same products.

Limitation:
This analysis covers matched products only.
*/

-- 4. PB-only purchased products by category

WITH product_state AS (
    SELECT
        oi.product_id,
        c.customer_state,
        COUNT(*) AS units_sold,
        SUM(oi.price) AS revenue
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
      AND c.customer_state IN ('PB', 'SP')
    GROUP BY oi.product_id, c.customer_state
),

pb_only AS (
    SELECT
        p.product_id,
        p.units_sold,
        p.revenue
    FROM product_state p
    WHERE p.customer_state = 'PB'
      AND NOT EXISTS (
          SELECT 1
          FROM product_state s
          WHERE s.product_id = p.product_id
            AND s.customer_state = 'SP'
      )
)

SELECT
    COALESCE(ct.product_category_name_english,
             'unknown') AS category,
    COUNT(DISTINCT pb.product_id) AS products,
    SUM(pb.units_sold) AS units,
    ROUND(SUM(pb.revenue)::numeric, 2) AS revenue,
    ROUND(
        AVG(pb.revenue / pb.units_sold)::numeric, 2
    ) AS avg_unit_price
FROM pb_only pb
LEFT JOIN products p
    ON pb.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY 1
ORDER BY revenue DESC;

-- 5. Seller origin for PB-only purchased products

WITH product_state AS (
    SELECT DISTINCT
        oi.product_id,
        c.customer_state
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
      AND c.customer_state IN ('PB', 'SP')
),

pb_only AS (
    SELECT product_id
    FROM product_state
    WHERE customer_state = 'PB'
      AND product_id NOT IN (
          SELECT product_id
          FROM product_state
          WHERE customer_state = 'SP'
      )
)

SELECT
    s.seller_state,
    COUNT(DISTINCT oi.product_id) AS products,
    COUNT(*) AS units,
    ROUND(SUM(oi.price)::numeric, 2) AS revenue
FROM pb_only p
JOIN order_items oi
    ON p.product_id = oi.product_id
JOIN orders o
    ON oi.order_id = o.order_id
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN sellers s
    ON oi.seller_id = s.seller_id
WHERE o.order_status = 'delivered'
  AND c.customer_state = 'PB'
GROUP BY s.seller_state
ORDER BY revenue DESC;

/*
KEY FINDINGS — PRODUCT MIX

1. 305 products were purchased in both PB and SP.
2. Weighted average price:
   PB = R$151.98
   SP = R$103.90
3. Symmetric decomposition:
   Price effect = R$0.87 (1.8%)
   Product mix effect = R$47.21 (98.2%)
4. PB-only purchased products account for:
   R$53,467.27 (47.49% of PB item revenue).
5. SP sellers account for:
   R$27,191.22 (50.9% of PB-only revenue).

LIMITATION:
PB-only means not observed in SP purchases,
not necessarily unavailable in SP.
*/