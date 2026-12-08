-- =========================================================
-- PROJECT: Olist Market & Logistics Intelligence
-- FILE: 04_shipping_analysis.sql
-- PURPOSE: Compare shipping distance and freight in PB and SP
-- =========================================================

SELECT
    c.customer_state,
    COUNT(*) AS total_items,

    ROUND(AVG(
        ST_Distance(
            ST_SetSRID(ST_MakePoint(
                seller_geo.seller_lng,
                seller_geo.seller_lat
            ), 4326)::geography,
            ST_SetSRID(ST_MakePoint(
                customer_geo.customer_lng,
                customer_geo.customer_lat
            ), 4326)::geography
        ) / 1000
    )::numeric, 2) AS avg_distance_km,

    ROUND(AVG(oi.freight_value)::numeric, 2) AS avg_freight

FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN sellers s
    ON oi.seller_id = s.seller_id

JOIN (
    SELECT
        geolocation_zip_code_prefix,
        AVG(geolocation_lat) AS seller_lat,
        AVG(geolocation_lng) AS seller_lng
    FROM geolocation
    GROUP BY geolocation_zip_code_prefix
) seller_geo
    ON s.seller_zip_code_prefix =
       seller_geo.geolocation_zip_code_prefix

JOIN (
    SELECT
        geolocation_zip_code_prefix,
        AVG(geolocation_lat) AS customer_lat,
        AVG(geolocation_lng) AS customer_lng
    FROM geolocation
    GROUP BY geolocation_zip_code_prefix
) customer_geo
    ON c.customer_zip_code_prefix =
       customer_geo.geolocation_zip_code_prefix

WHERE o.order_status = 'delivered'
  AND c.customer_state IN ('PB', 'SP')

GROUP BY c.customer_state
ORDER BY c.customer_state;


-- 2. Compare product weight and freight

SELECT
    c.customer_state,
    COUNT(*) AS total_items,

    ROUND(
        AVG(p.product_weight_g)::numeric, 2
    ) AS avg_weight_g,

    ROUND(
        AVG(oi.freight_value)::numeric, 2
    ) AS avg_freight,

    ROUND(
        CORR(
            p.product_weight_g,
            oi.freight_value
        )::numeric, 3
    ) AS weight_freight_correlation

FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN products p
    ON oi.product_id = p.product_id

WHERE o.order_status = 'delivered'
  AND c.customer_state IN ('PB', 'SP')
  AND p.product_weight_g IS NOT NULL

GROUP BY c.customer_state
ORDER BY c.customer_state;

-- 3. Local vs external seller sourcing

WITH geo AS (
    SELECT
        geolocation_zip_code_prefix,
        AVG(geolocation_lat) AS lat,
        AVG(geolocation_lng) AS lng
    FROM geolocation
    GROUP BY geolocation_zip_code_prefix
),

shipping AS (
    SELECT
        c.customer_state,
        s.seller_state,
        oi.freight_value,

        6371 * ACOS(
            LEAST(1.0, GREATEST(-1.0,
                SIN(RADIANS(cg.lat)) * SIN(RADIANS(sg.lat))
                +
                COS(RADIANS(cg.lat)) * COS(RADIANS(sg.lat))
                *
                COS(RADIANS(sg.lng - cg.lng))
            ))
        ) AS distance_km,

        o.order_id

    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN sellers s ON oi.seller_id = s.seller_id
    JOIN geo cg ON c.customer_zip_code_prefix =
                  cg.geolocation_zip_code_prefix
    JOIN geo sg ON s.seller_zip_code_prefix =
                  sg.geolocation_zip_code_prefix

    WHERE o.order_status = 'delivered'
      AND c.customer_state IN ('PB', 'SP')
)

SELECT
    customer_state,

    CASE
        WHEN customer_state = seller_state THEN 'Local'
        ELSE 'External'
    END AS seller_location,

    COUNT(*) AS total_items,
    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(AVG(freight_value)::numeric, 2) AS avg_freight,
    ROUND(AVG(distance_km)::numeric, 2) AS avg_distance_km

FROM shipping

GROUP BY
    customer_state,
    CASE
        WHEN customer_state = seller_state THEN 'Local'
        ELSE 'External'
    END

ORDER BY customer_state, seller_location;

-- 4. PB shipping dependence by seller state

WITH geo AS (
    SELECT
        geolocation_zip_code_prefix,
        AVG(geolocation_lat) AS lat,
        AVG(geolocation_lng) AS lng
    FROM geolocation
    GROUP BY geolocation_zip_code_prefix
),

shipping AS (
    SELECT
        c.customer_state,
        s.seller_state,
        oi.freight_value,

        6371 * ACOS(
            LEAST(1.0, GREATEST(-1.0,
                SIN(RADIANS(cg.lat)) * SIN(RADIANS(sg.lat))
                +
                COS(RADIANS(cg.lat)) * COS(RADIANS(sg.lat))
                *
                COS(RADIANS(sg.lng - cg.lng))
            ))
        ) AS distance_km,

        oi.order_id,
        oi.price

    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN sellers s ON oi.seller_id = s.seller_id
    JOIN geo cg ON c.customer_zip_code_prefix =
                  cg.geolocation_zip_code_prefix
    JOIN geo sg ON s.seller_zip_code_prefix =
                  sg.geolocation_zip_code_prefix

    WHERE o.order_status = 'delivered'
      AND c.customer_state = 'PB'
)

SELECT
    seller_state,
    COUNT(*) AS total_items,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(price)::numeric, 2) AS item_revenue,
    ROUND(AVG(freight_value)::numeric, 2) AS avg_freight,
    ROUND(AVG(distance_km)::numeric, 2) AS avg_distance_km

FROM shipping
GROUP BY seller_state
ORDER BY total_items DESC;