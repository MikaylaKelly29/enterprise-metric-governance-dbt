SELECT *
FROM {{ ref('mart_monthly_reconciliation') }}
WHERE unexplained_variance_pct > 0.005
