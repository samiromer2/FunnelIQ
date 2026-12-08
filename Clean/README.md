# Clean — Data cleaning stage

Owner: **TBD** · Upstream: Samir (data collection) · Downstream: Model owner, TBD (star schema + SQL) → Samir (Power BI)

## Handoff contract

| Output | Path | For |
|---|---|---|
| Cleaned leads (one row per MQL, closed-deal columns joined on) | `data/cleaned/leads_clean.parquet` (+ `.csv`) | Model's `fact_funnel` |
| Cleaned order items from closed sellers | `data/cleaned/order_items_clean.parquet` (+ `.csv`) | Model's `fact_orders` |
| Control totals | `data/cleaned/control_totals.json` | Reconciliation: Python = SQL = Power BI |
| Column definitions | `Clean/data_dictionary.md` | Everyone |
| Cleaning plan + report | `Clean/cleaning_rules.md`, `Clean/cleaning_report.md` | Everyone / README |
| Handoff notes | `Model/handoff_plan.md` | Model owner |

Two tables, not one: leads and orders have different grains (one lead vs one order item), so flattening them would duplicate leads.

## Settled decisions

- **No rows are deleted.** Problems get `is_*` flag columns.
- Only tables needed for the six questions are cleaned in V1 (see scope below).
- Raw files in `data/raw/` are never edited.

## Scope

| Raw table | V1 | Why |
|---|---|---|
| `olist_marketing_qualified_leads_dataset` | ✅ | Top of the funnel |
| `olist_closed_deals_dataset` | ✅ | Deal stage, reps, segments |
| `olist_order_items_dataset` | ✅ (closed sellers only, but keep a flag rather than filtering if simpler) | Revenue |
| `olist_orders_dataset` | ✅ | Order dates and status |
| `olist_products_dataset` + `product_category_name_translation` | ✅ | Category in English |
| `olist_sellers_dataset` | ✅ | Seller state/city |
| `olist_order_payments_dataset` | ⚪ only if the team picks `payment_value` as revenue | |
| `olist_order_reviews_dataset` | ❌ Phase 2 | Multi-line text, not needed for the six questions |
| `olist_customers_dataset` | ❌ Phase 2 | Buyer side, not the funnel |
| `olist_geolocation_dataset` | ❌ Phase 2 | 1M rows, many duplicates |

## Planned files

| File | Purpose |
|---|---|
| `01_profiling` notebook | Evidence: every finding becomes a rule |
| `02_cleaning_decisions` notebook | Before/after for each rule, imports the pipeline |
| cleaning pipeline script | Raw → cleaned, one command |
| validation script | Quality checks + writes control totals |
| `cleaning_rules.md` | Every rule with evidence and rows affected |
| `cleaning_report.md` | Why we cleaned it this way |
| `data_dictionary.md` | Output column definitions |
| `TASKS.md` | Task checklist |

Same pattern as SupplyChainIQ's `Clean/` folder.
