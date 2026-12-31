# Model — Star schema stage

Owner: **Samir** · Upstream: Samriti (Clean) · Downstream: Rebal (SQL analysis) → Samir (Power BI)

Input: `data/cleaned/leads_clean` + `order_items_clean` + `control_totals.json`. Engine: **DuckDB** (reads Parquet directly, no server, SQL files live in the repo).

## Build it

```bash
pip install -r requirements.txt
python Model/build_model.py
```

It runs `sql/` in order, then the 27 checks, and exports to `output/` only if all of them pass.

## Star schema

```mermaid
erDiagram
    fact_funnel }o--|| dim_date : first_contact_date_key
    fact_funnel }o--|| dim_lead_source : origin_key
    fact_funnel }o--o| dim_rep : sr_key
    fact_funnel }o--o| dim_sdr : sdr_key
    fact_funnel }o--o| dim_segment : segment_key
    fact_funnel }o--o| dim_seller : seller_id
    fact_orders }o--|| dim_seller : seller_id
    fact_orders }o--|| dim_date : order_date_key
    fact_orders }o--|| dim_product_category : category_key
```

| Table | Grain | Key columns | Notes |
|---|---|---|---|
| `fact_funnel` | 1 row per lead (8,000) | `mql_id`, date keys, `is_closed`, `days_to_close`, `has_sale`, `days_to_first_sale`, `seller_revenue` (excl. canceled) | Deal columns are null for the 7,158 leads that didn't close |
| `fact_orders` | 1 row per order item from a closed seller | `order_id`, `order_item_id`, `seller_id`, `price`, `freight_value`, `revenue`, `is_canceled` | Revenue for Q05. Canceled items are included, so filter `is_canceled = false` |
| `dim_date` | 1 row per day, 2017-06-01 → 2018-12-31 | generated | Includes `is_order_data_window` (up to 2018-08-31) |
| `dim_lead_source` | 1 row per `origin` (10) | `origin` | |
| `dim_rep` | 1 row per SR (22) | `sr_id`, `sr_label` | Sales rep who closed the deal. Labels (SR 01…) stand in for the hashed IDs |
| `dim_sdr` | 1 row per SDR (32) | `sdr_id`, `sdr_label` | Rep who qualified the lead |
| `dim_segment` | 1 row per segment × lead type × business type found in closed deals (239) | `business_segment`, `lead_type`, `business_type` | |
| `dim_seller` | 1 row per closed seller (842) | `seller_id`, state, city | Only 380 appear in the raw sellers table; the other 462 have location `unknown`, so don't build a map of all sellers |
| `dim_product_category` | 1 row per category (59) | English name | |

## Checks (`checks/`)

- Fact row counts match `control_totals.json`
- Every FK joins to a dimension row (or is an allowed null for unclosed leads)
- Conversion %, sellers with sale, revenue = control totals
- `fact_funnel` revenue = `fact_orders` revenue, and no duplicate keys

**Rounding:** lead-to-deal is exactly 10.525%. Python shows 10.52, SQL and Power BI may show 10.53. Show it with one decimal (10.5%) everywhere.

## Using it in SQL and Power BI

- **Revenue lives in both facts.** Use `fact_funnel.seller_revenue` for source, rep and segment questions, and `fact_orders.revenue` for category and order-date questions. Never add them together.
- **Three dates on `fact_funnel`:** in Power BI, make `first_contact_date_key` the active relationship and use `USERELATIONSHIP` for `won_date_key` and `first_sale_date_key`.
- **Don't link `dim_seller` to `fact_funnel` with a two-way filter.** Use single-direction filters from each dimension to the facts.
- **Leads without a deal** have empty rep, segment and seller keys. That's expected.

## KPI definitions (draft, agree with Rebal so the SQL and DAX match)

| KPI | Definition |
|---|---|
| Lead-to-deal % | closed deals / leads |
| Activation % | closed sellers with ≥ 1 sale / closed sellers (observable only) |
| Lead-to-revenue % | leads whose seller sold / leads |
| Days to close | median `days_to_close` |
| Days to first sale | median `days_to_first_sale` |
| Revenue per closed deal | revenue / closed deals (observable only) |
| Revenue per lead | revenue / leads, by source |

## Folder layout

```
Model/
  README.md         ← this file
  handoff_plan.md   from Clean: what the cleaned tables contain
  sql/              00_staging … dims … facts
  checks/           reconciliation.sql
  build_model.py    builds, checks, exports
  output/           exported Parquet tables for SQL and Power BI
```

## Decisions

- [x] SDR is its own dimension (`dim_sdr`), so SR and SDR can be used in the same report
- [x] Export format: Parquet (keeps data types; both DuckDB and Power BI read it)
- [x] Observation window: 90 days, measured to 2018-08-31 (Clean R09)
- [ ] Revenue definition (Clean R11): built with `price`; `revenue_with_freight` is in both facts if the team switches (`seller_revenue_with_freight` in `fact_funnel`)
