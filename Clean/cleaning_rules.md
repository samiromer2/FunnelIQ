# Cleaning rules

**Status:** confirmed in profiling (2026-12-14, see `01_profiling.ipynb`). R09 threshold and R11 revenue definition still open for the team.

Every rule: evidence → action → rows affected. **No rows are deleted.**

## Leads and deals

| ID | Table | Evidence | Proposed action | Rows affected | Status |
|---|---|---|---|---|---|
| R01 | leads, deals | `first_contact_date` is a date string; `won_date` has a time part | Parse both to dates; keep `won_datetime` | 8,000 / 842 | confirmed |
| R02 | leads | `origin`: 60 nulls and 1,099 `unknown` | Fill nulls with `unknown`; add `is_origin_missing` | 60 (+1,099 already unknown) | confirmed |
| R03 | deals | One deal is won 2 days *before* first contact | Flag `is_invalid_close_time`; keep the row | 1 | confirmed |
| R04 | deals | `declared_monthly_revenue` is 0 for 797 of 842 deals (one value is 50M) | Treat 0 as missing; flag; **don't** use as deal value | 797 | confirmed |
| R05 | deals | `has_company`, `has_gtin`, `average_stock`, `declared_product_catalog_size` are ~92% empty | Keep, document as "too sparse for analysis" | 779 / 778 / 776 / 773 | confirmed |
| R06 | deals | `lead_behaviour_profile`: 177 nulls, 16 multi-values (`cat, wolf`) | Fill `unknown`; add `is_multi_profile` | 177 + 16 | confirmed |
| R07 | deals | Nulls in `business_segment` (1), `lead_type` (6), `business_type` (10) | Fill `unknown` | 17 | confirmed |

## Orders

| ID | Table | Evidence | Proposed action | Rows affected | Status |
|---|---|---|---|---|---|
| R08 | products | Category names are in Portuguese; 2 categories (`pc_gamer`, `portateis_cozinha_e_preparadores_de_alimentos`) are missing from the translation file; 610 products have no category | Translate; add the 2 missing by hand; fill `unknown` | 2 categories + 610 products | confirmed |
| R09 | deals × orders | Orders effectively stop in Aug 2018 (Aug: 6,512 · Sep: 16 · Oct: 4), but deals close until 2018-11-14 | Add `days_observable` (days of order data after `won_date`) and `is_observable` (≥ agreed threshold) | 50 deals closed Sep–Nov 2018 | confirmed (threshold open) |
| R10 | orders | Statuses include `canceled` (625) and `unavailable` (609) | Flag `is_canceled`; revenue KPIs filter it | 1,234 | confirmed |
| R11 | order items | Revenue could be `price`, `price + freight_value` or `payment_value` | Team decision; document the choice here | — | open |

## Derived columns (for the Model stage)

| Column | Definition |
|---|---|
| `is_closed` | lead has a closed deal |
| `days_to_close` | `won_date − first_contact_date` |
| `first_sale_date` | first order purchase date for the seller |
| `days_to_first_sale` | `first_sale_date − won_date` |
| `has_sale` | seller has ≥ 1 non-canceled order item |