SELECT
    report_month,
    COUNT(*) AS total_orders,
    ROUND(SUM(ops_gross_amount), 2) AS ops_gross_total,
    ROUND(SUM(finance_net_revenue), 2) AS finance_net_total,
    ROUND(SUM(variance_amount), 2) AS total_variance,
    ROUND(SUM(CASE WHEN variance_reason = 'unexplained' THEN ABS(variance_amount) ELSE 0 END), 2) AS unexplained_variance,
    ROUND(
        SUM(CASE WHEN variance_reason = 'unexplained' THEN ABS(variance_amount) ELSE 0 END)
        / NULLIF(SUM(ops_gross_amount), 0),
        4
    ) AS unexplained_variance_pct
FROM {{ ref('mart_reconciled_revenue') }}
GROUP BY 1
ORDER BY 1
