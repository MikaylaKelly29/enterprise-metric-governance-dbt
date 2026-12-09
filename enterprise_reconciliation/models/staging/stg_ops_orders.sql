WITH ranked_ops AS (
    SELECT
        order_id,
        order_status,
        CAST(ops_gross_amount AS DOUBLE) AS ops_gross_amount,
        CAST(updated_at_utc AS TIMESTAMP) AS updated_at_utc,
        CAST(updated_at_utc AS TIMESTAMP) - INTERVAL '6 hours' AS updated_at_cst,
        NULLIF(TRIM(CAST(carrier_handoff_utc AS VARCHAR)), '') AS carrier_handoff_utc,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY CAST(updated_at_utc AS TIMESTAMP) DESC
        ) AS rn
    FROM {{ ref('raw_ops_orders') }}
)
SELECT
    order_id,
    CASE LOWER(TRIM(order_status))
        WHEN 'delivered' THEN 'delivered'
        WHEN 'delivered_late' THEN 'delivered_late'
        WHEN 'cancelled' THEN 'cancelled'
        WHEN 'void' THEN 'void'
        ELSE 'other'
    END AS normalized_status,
    ops_gross_amount,
    updated_at_utc,
    updated_at_cst,
    DATE_TRUNC('month', updated_at_cst) AS order_month_cst,
    carrier_handoff_utc IS NULL AS is_missing_handoff
FROM ranked_ops
WHERE rn = 1
