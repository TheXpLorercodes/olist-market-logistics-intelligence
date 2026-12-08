-- 1. Delivery performance comparison

SELECT
    c.customer_state,

    COUNT(*) AS delivered_orders,

    ROUND(
        AVG(
            EXTRACT(EPOCH FROM (
                o.order_delivered_customer_date -
                o.order_purchase_timestamp
            )) / 86400
        )::numeric, 2
    ) AS avg_delivery_days,

    ROUND(
        AVG(
            EXTRACT(EPOCH FROM (
                o.order_estimated_delivery_date -
                o.order_purchase_timestamp
            )) / 86400
        )::numeric, 2
    ) AS avg_estimated_days,

    COUNT(*) FILTER (
        WHERE o.order_delivered_customer_date >
              o.order_estimated_delivery_date
    ) AS delayed_orders,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE o.order_delivered_customer_date >
                  o.order_estimated_delivery_date
        ) / COUNT(*), 2
    ) AS delay_rate_pct

FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id

WHERE o.order_status = 'delivered'
  AND c.customer_state IN ('PB', 'SP')
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL

GROUP BY c.customer_state
ORDER BY c.customer_state;

-- 2. Delivery delays vs customer review scores

WITH review_per_order AS (
    SELECT
        order_id,
        AVG(review_score) AS avg_review_score
    FROM order_reviews
    GROUP BY order_id
),

order_delivery AS (
    SELECT
        c.customer_state,

        CASE
            WHEN o.order_delivered_customer_date >
                 o.order_estimated_delivery_date
            THEN 'Delayed'
            ELSE 'On-time'
        END AS delivery_status,

        r.avg_review_score

    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    JOIN review_per_order r
        ON o.order_id = r.order_id

    WHERE o.order_status = 'delivered'
      AND c.customer_state IN ('PB', 'SP')
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
)

SELECT
    customer_state,
    delivery_status,
    COUNT(*) AS reviewed_orders,

    ROUND(AVG(avg_review_score)::numeric, 2)
        AS avg_review_score,

    ROUND(
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY avg_review_score)::numeric,
        2
    ) AS median_review_score,

    COUNT(*) FILTER (
        WHERE avg_review_score <= 2
    ) AS negative_reviews,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE avg_review_score <= 2
        ) / COUNT(*), 2
    ) AS negative_review_pct

FROM order_delivery

GROUP BY customer_state, delivery_status

ORDER BY customer_state, delivery_status;