# Enterprise Metric Dictionary: Ops vs. Finance Reconciliation

## 1. Net Recognized Revenue (Governing Source: Finance Ledger)
- **Definition:** `gross_amount - refund_amount` for all non-voided orders.
- **Conflict Resolution:** Ops logs gross order value at shipment; Finance excludes `VOID` orders and deducts partial/full refunds. Finance governs external revenue reporting; Ops governs gross shipment volume.

## 2. Order Grain & Deduplication (Governing Source: Staging Ops)
- **Definition:** One row per unique `order_id`, keeping the latest `updated_at_utc` record via `ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY updated_at_utc DESC)`.
- **Conflict Resolution:** Eliminates ~5% `Pending_Retry` duplicate rows before downstream joins.

## 3. Month-End Cutoff & Timezone Standard (Governing Standard: America/Chicago CST)
- **Definition:** All reporting months align to `America/Chicago` (`UTC - 6h`).
- **Conflict Resolution:** Prevents late-evening month-end orders (e.g., `2026-09-30 23:45 UTC`) from being bucketed into October in Ops while Finance records them in September.

## 4. Automated Quality Threshold
- **Rule:** Unexplained monthly variance (`ABS(ops_gross - finance_net)` not explained by `void_exclusion`, `full_cancellation`, or `partial_refund`) must remain `< 0.5%` (`assert_unexplained_variance_under_half_pct.sql`).
