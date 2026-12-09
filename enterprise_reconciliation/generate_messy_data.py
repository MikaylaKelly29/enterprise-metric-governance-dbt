import random
from datetime import datetime, timedelta
import pandas as pd

random.seed(42)
ops_rows = []
fin_rows = []

start_dt = datetime(2026, 7, 1, 0, 0, 0)
statuses = ["Delivered", "Delivered", "delivered_late", "Cancelled", "VOID"]

for i in range(1, 501):
    order_id = f"ORD-{10000 + i}"
    if i % 25 == 0:
        utc_dt = datetime(2026, 9, 30, 23, 30) + timedelta(hours=random.randint(1, 4))
    else:
        utc_dt = start_dt + timedelta(days=random.randint(0, 150), hours=random.randint(0, 23), minutes=random.randint(0, 59))

    status = random.choice(statuses)
    gross_amt = round(random.uniform(45.0, 420.0), 2)
    handoff = "" if random.random() < 0.03 else (utc_dt + timedelta(hours=random.randint(2, 18))).strftime("%Y-%m-%d %H:%M:%S")

    ops_rows.append({
        "order_id": order_id,
        "order_status": status,
        "ops_gross_amount": gross_amt,
        "updated_at_utc": utc_dt.strftime("%Y-%m-%d %H:%M:%S"),
        "carrier_handoff_utc": handoff,
    })

    if random.random() < 0.05:
        ops_rows.append({
            "order_id": order_id,
            "order_status": "Pending_Retry",
            "ops_gross_amount": gross_amt,
            "updated_at_utc": (utc_dt - timedelta(minutes=15)).strftime("%Y-%m-%d %H:%M:%S"),
            "carrier_handoff_utc": "",
        })

    if status != "VOID":
        cst_dt = utc_dt - timedelta(hours=6)
        refund = round(gross_amt * random.uniform(0.15, 0.35), 2) if (status != "Cancelled" and random.random() < 0.12) else (gross_amt if status == "Cancelled" else 0.0)
        fin_rows.append({
            "order_id": order_id,
            "invoice_at_cst": cst_dt.strftime("%Y-%m-%d %H:%M:%S"),
            "gross_amount": gross_amt,
            "refund_amount": refund,
            "net_recognized_revenue": round(gross_amt - refund, 2),
        })

pd.DataFrame(ops_rows).to_csv("seeds/raw_ops_orders.csv", index=False)
pd.DataFrame(fin_rows).to_csv("seeds/raw_finance_ledger.csv", index=False)
print(f"Generated {len(ops_rows)} ops rows and {len(fin_rows)} finance rows.")
