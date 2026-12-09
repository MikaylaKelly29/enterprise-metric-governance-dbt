SELECT
    order_id,
    CAST(invoice_at_cst AS TIMESTAMP) AS invoice_at_cst,
    DATE_TRUNC('month', CAST(invoice_at_cst AS TIMESTAMP)) AS invoice_month_cst,
    CAST(gross_amount AS DOUBLE) AS finance_gross_amount,
    CAST(refund_amount AS DOUBLE) AS refund_amount,
    CAST(net_recognized_revenue AS DOUBLE) AS net_recognized_revenue
FROM {{ ref('raw_finance_ledger') }}
