# Cleaning rules — proposed

**Status:** proposed from first checks on the raw data (2026-10-30). The Clean owner (TBD) owns these: confirm in profiling, change anything, fill "rows affected" when implemented.

Every rule: evidence → action → rows affected. **No rows are deleted.**

## Leads and deals

| ID | Table | Evidence | Proposed action | Rows affected | Status |
|---|---|---|---|---|---|
| R01 | leads, deals | `first_contact_date` is a date string; `won_date` has a time part | Parse both to dates; keep `won_datetime` if useful | 8,000 / 842 | proposed |
| R02 | leads | `origin`: 60 nulls and 1,099 `unknown` | Fill nulls with `unknown`; add `is_origin_missing` | 60 (+1,099 already unknown) | proposed |
| R03 | deals | One deal is won 2 days *before* first contact | Flag `is_invalid_close_time`; keep the row | 1 | proposed |
| R04 | deals | `declared_monthly_revenue` is 0 for 797 of 842 deals (one value is 50M) | Treat 0 as missing; flag; **don't** use as deal value | 797 | proposed |
| R05 | deals | `has_company`, `has_gtin`, `average_stock`, `declared_product_catalog_size` are ~92% empty | Keep, document as "too sparse for analysis" | ~775 each | proposed |
| R06 | deals | `lead_behaviour_profile`: 177 nulls, some multi-values (`cat, wolf`) | Fill `unknown`; add `is_multi_profile` | 177 + multi | proposed |
| R07 | deals | Nulls in `business_segment` (1), `lead_type` (6), `business_type` (10) | Fill `unknown` | 17 | proposed |

## Orders

| ID | Table | Evidence | Proposed action | Rows affected | Status |
|---|---|---|---|---|---|
| R08 | products | Category names are in Portuguese; 2 categories (`pc_gamer`, `portateis_cozinha_e_preparadores_de_alimentos`) are missing from the translation file; 610 products have no category | Translate; add the 2 missing by hand; fill `unknown` | to measure | proposed |
| R09 | deals × orders | Orders effectively stop in Aug 2018 (Sep–Oct: 20 orders), but deals close until Nov 2018 | Add `days_observable` (days of order data after `won_date`) and `is_observable` (≥ agreed threshold) | to measure | proposed |
| R10 | orders | Statuses include `canceled` (625) and `unavailable` (609) | Flag `is_canceled`; revenue KPIs filter it | to measure | proposed |
| R11 | order items | Revenue could be `price`, `price + freight_value` or `payment_value` | Team decision; document the choice here | — | open |

## Derived columns (for the Model stage)

| Column | Definition |
|---|---|
| `is_closed` | lead has a closed deal |
| `days_to_close` | `won_date − first_contact_date` |
| `first_sale_date` | first order purchase date for the seller |
| `days_to_first_sale` | `first_sale_date − won_date` |
| `has_sale` | seller has ≥ 1 non-canceled order item |
