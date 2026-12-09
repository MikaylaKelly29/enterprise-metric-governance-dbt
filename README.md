# Enterprise Metric Governance & dbt/SQL Reconciliation

A local **dbt-core + DuckDB** reconciliation pipeline resolving conflicting **Operations** and **Finance** tables with automated data-quality tests, a formal Metric Dictionary, and a branch-based Git PR workflow.

## Business Problem & Data Bugs Resolved
- **Duplicate Retries:** Isolated ~5% `Pending_Retry` duplicate `order_id` rows in `stg_ops_orders.sql` using `ROW_NUMBER()`.
- **Timezone Drift:** Standardized `UTC` Ops timestamps to `America/Chicago` (`CST`) to eliminate month-end boundary mismatches against Finance.
- **Status Normalization & Void Exclusions:** Mapped inconsistent status strings (`Delivered`, `delivered_late`, `VOID`, `Cancelled`) and separated `void_exclusion`, `full_cancellation`, and `partial_refund` variances in `mart_reconciled_revenue.sql`.
- **Automated Governance:** 5 passing `dbt test` assertions (`unique`, `not_null`, `accepted_values`, and custom `< 0.5%` unexplained variance threshold).

[images/dbt-test-pass.png]

## Monthly Reconciliation Results (`mart_monthly_reconciliation`)
| Report Month | Orders | Ops Gross | Finance Net | Explained Variance | Unexplained Variance |
| :--- | ---: | ---: | ---: | ---: | ---: |
| 2026-07-01 | 85 | $19,254.10 | $11,099.00 | $8,155.10 | $0.00 (0.0%) |
| 2026-08-01 | 89 | $22,861.87 | $15,990.28 | $6,871.59 | $0.00 (0.0%) |
| 2026-09-01 | 116 | $27,587.76 | $17,063.14 | $10,524.62 | $0.00 (0.0%) |
| 2026-10-01 | 111 | $25,706.67 | $12,547.89 | $13,158.78 | $0.00 (0.0%) |
| 2026-11-01 | 99 | $24,244.74 | $14,391.00 | $9,853.74 | $0.00 (0.0%) |
| **Total** | **500** | **$119,655.14** | **$71,091.31** | **$48,563.83** | **$0.00 (0.0%)** |
