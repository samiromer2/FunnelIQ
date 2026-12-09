# Model — Star schema stage

Owner: **Samir** · Upstream: Samriti (Clean) · Downstream: Rebal (SQL analysis) → Samir (Power BI)

Input: `data/cleaned/leads_clean` + `order_items_clean` + `control_totals.json`. Engine: **DuckDB** (reads Parquet directly, no server, SQL files live in the repo).

## Star schema (draft)

```mermaid
erDiagram
    fact_funnel }o--|| dim_date : first_contact_date_key
    fact_funnel }o--|| dim_lead_source : origin_key
    fact_funnel }o--o| dim_rep : sr_key
    fact_funnel }o--o| dim_segment : segment_key
    fact_funnel }o--o| dim_seller : seller_id
    fact_orders }o--|| dim_seller : seller_id
    fact_orders }o--|| dim_date : order_date_key
    fact_orders }o--|| dim_product_category : category_key
```

| Table | Grain | Key columns | Notes |
|---|---|---|---|
| `fact_funnel` | 1 row per lead (8,000) | `mql_id`, date keys, `is_closed`, `days_to_close`, `has_sale`, `days_to_first_sale`, seller revenue | Deal columns are null for the 7,158 leads that didn't close |
| `fact_orders` | 1 row per order item from a closed seller | `order_id`, `order_item_id`, `seller_id`, `price`, `freight_value`, status flags | Revenue for Q05 |
| `dim_date` | 1 row per day, 2017-06-01 → 2018-12-31 | generated | Includes the observable-window flag |
| `dim_lead_source` | 1 row per `origin` (~11) | `origin` | |
| `dim_rep` | 1 row per SR (22) | `sr_id` | SDRs (32) as a second role dimension or a column; decide in build |
| `dim_segment` | 1 row per segment (33) × lead type | `business_segment`, `lead_type`, `business_type` | |
| `dim_seller` | 1 row per closed seller (842) | `seller_id`, state, city | Only 380 appear in the sellers table (the same 380 that have order items) |
| `dim_product_category` | 1 row per category | English name | |

## Checks (`checks/`)

- Fact row counts match `control_totals.json`
- Every FK joins to a dimension row (or is an allowed null for unclosed leads)
- Conversion %, sellers with sale, revenue = control totals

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

## Planned folder layout

```
Model/
  README.md         ← this file
  handoff_plan.md   from Clean: what the cleaned tables contain
  sql/              00_staging … dims … facts
  checks/           reconciliation.sql
  output/           exported tables for Power BI
```

## Open decisions

- [ ] SDR as its own dimension, or a column on `fact_funnel`
- [ ] Parquet or CSV export for Samir
- [ ] Observation window threshold (from Clean R09)
