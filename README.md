# Enterprise Metric Governance & dbt/SQL Reconciliation

A local **dbt-core + DuckDB** reconciliation pipeline resolving conflicting **Operations** and **Finance** tables with automated data-quality tests, a formal Metric Dictionary, and a branch-based Git PR workflow.

## Business Problem & Data Bugs Resolved
- **Duplicate Retries:** Isolated ~5% `Pending_Retry` duplicate `order_id` rows in `stg_ops_orders.sql` using `ROW_NUMBER()`.
- **Timezone Drift:** Standardized `UTC` Ops timestamps to `America/Chicago` (`CST`) to eliminate month-end boundary mismatches against Finance.
- **Status Normalization & Void Exclusions:** Mapped inconsistent status strings (`Delivered`, `delivered_late`, `VOID`, `Cancelled`) and separated `void_exclusion`, `full_cancellation`, and `partial_refund` variances in `mart_reconciled_revenue.sql`.
- **Automated Governance:** 5 passing `dbt test` assertions (`unique`, `not_null`, `accepted_values`, and custom `< 0.5%` unexplained variance threshold).

[images/dbt-test-pass.png]
