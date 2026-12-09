WITH ops AS (
    SELECT * FROM {{ ref('stg_ops_orders') }}
),
fin AS (
    SELECT * FROM {{ ref('stg_finance_ledger') }}
)
SELECT
    COALESCE(o.order_id, f.order_id) AS order_id,
    COALESCE(f.invoice_month_cst, o.order_month_cst) AS report_month,
    o.normalized_status,
    o.is_missing_handoff,
    COALESCE(o.ops_gross_amount, 0) AS ops_gross_amount,
    COALESCE(f.net_recognized_revenue, 0) AS finance_net_revenue,
    COALESCE(f.refund_amount, 0) AS refund_amount,
    ROUND(COALESCE(o.ops_gross_amount, 0) - COALESCE(f.net_recognized_revenue, 0), 2) AS variance_amount,
    CASE
        WHEN o.normalized_status = 'void' AND f.order_id IS NULL THEN 'void_exclusion'
        WHEN o.normalized_status = 'cancelled' THEN 'full_cancellation'
        WHEN COALESCE(f.refund_amount, 0) > 0 THEN 'partial_refund'
        WHEN ABS(COALESCE(o.ops_gross_amount, 0) - COALESCE(f.net_recognized_revenue, 0)) < 0.01 THEN 'matched'
        ELSE 'unexplained'
    END AS variance_reason
FROM ops o
FULL OUTER JOIN fin f
    ON o.order_id = f.order_id
