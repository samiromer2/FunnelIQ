# Handoff: Clean → Model

From Samriti (Clean) to Samir (Model). Column definitions: [Clean/data_dictionary.md](../Clean/data_dictionary.md).

## What you receive

| File | Grain | Rows | Use for |
|---|---|---:|---|
| `data/cleaned/leads_clean.parquet` | one row per lead, deal columns joined on | 8,000 | `fact_funnel` |
| `data/cleaned/order_items_clean.parquet` | one row per order item from a closed seller | 5,044 | `fact_orders` |
| `data/cleaned/control_totals.json` | official totals | — | reconciliation (Python = SQL = Power BI) |

CSV copies sit next to each parquet file. Rebuild everything with `python Clean/clean_pipeline.py` then `python Clean/validate.py`.

## Join

`leads_clean.seller_id` → `order_items_clean.seller_id` (one seller, many order items). `seller_id` is empty for the 7,158 leads without a deal.

## Things to know before writing SQL

1. **Nothing is deleted.** Filter with the flags, and state the filter next to every number.
2. **Revenue:** use `revenue` (= price) and exclude `is_canceled = True`. `revenue_with_freight` is there if the team switches.
3. **"Did they sell?"** Only judge sellers with `is_observable = True` (≥ 90 days of order data before 2018-08-31). Otherwise late deals look like failures.
4. **Time to close:** exclude `is_invalid_close_time = True` (1 deal). Use the median: a few slow deals pull the mean up.
5. **Don't use `declared_monthly_revenue`** (empty for 797 deals) or the four sparse columns (R05).
6. **Reps** (`sdr_id`, `sr_id`) exist only on closed deals, so there is no rep win rate.
7. **`unknown`** is a real category value (lead source, segment, product category). Keep it visible rather than dropping it.

## Numbers your model must reproduce

| Check | Value |
|---|---:|
| Leads | 8,000 |
| Closed deals | 842 (10.52%) |
| Sellers with a sale | 379 |
| Order items (closed sellers) | 5,044 |
| Revenue excl. canceled | 674,005.39 |
| Observable deals / with a sale | 667 / 345 |