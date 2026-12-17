"""Checks the cleaned files and writes data/cleaned/control_totals.json.
    python Clean/validate.py
"""
import json
from pathlib import Path
import pandas as pd

OUT = Path(__file__).resolve().parent.parent / "data" / "cleaned"
leads = pd.read_parquet(OUT / "leads_clean.parquet")
items = pd.read_parquet(OUT / "order_items_clean.parquet")

checks = {
    "8,000 leads": len(leads) == 8000,
    "mql_id unique": leads["mql_id"].is_unique,
    "842 closed deals": int(leads["is_closed"].sum()) == 842,
    "order item key unique": not items.duplicated(["order_id", "order_item_id"]).any(),
    "items only from closed sellers": items["seller_id"].isin(leads["seller_id"].dropna()).all(),
    "no null origin": leads["origin"].notna().all(),
    "flags are boolean": all(leads[c].dtype == bool for c in leads.columns
                             if c.startswith(("is_", "has_")) and c not in ("has_company", "has_gtin")),
}
for name, ok in checks.items():
    print(("PASS " if ok else "FAIL ") + name)
assert all(checks.values()), "Validation failed, fix before sharing"

ok_items = items[~items["is_canceled"]]
obs = leads[leads["is_closed"] & leads["is_observable"]]
totals = {
    "leads": len(leads),
    "closed_deals": int(leads["is_closed"].sum()),
    "lead_to_deal_pct": round(leads["is_closed"].mean() * 100, 2),
    "sellers_with_sale": int(leads["has_sale"].sum()),
    "order_items_closed_sellers": len(items),
    "revenue_all": round(float(items["revenue"].sum()), 2),
    "revenue_excl_canceled": round(float(ok_items["revenue"].sum()), 2),
    "revenue_with_freight_excl_canceled": round(float(ok_items["revenue_with_freight"].sum()), 2),
    "observable_deals": len(obs),
    "observable_deals_with_sale": int(obs["has_sale"].sum()),
}
(OUT / "control_totals.json").write_text(json.dumps(totals, indent=2))
print(json.dumps(totals, indent=2))