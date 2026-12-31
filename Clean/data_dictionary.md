
# Data dictionary — cleaned tables

Output of `Clean/clean_pipeline.py`. Rules (R01–R11) are in [cleaning_rules.md](cleaning_rules.md).
Flags are True/False. **No rows are deleted**: filter on the flags instead.

## `data/cleaned/leads_clean` (.parquet + .csv)

**Grain:** one row per marketing-qualified lead (MQL). **Rows:** 8,000. Closed-deal columns are empty for the 7,158 leads without a deal.

| Column | Type | Meaning | Source / rule |
|---|---|---|---|
| `mql_id` | text | Lead ID (unique key) | raw leads |
| `first_contact_date` | date | Date of first contact | raw leads, R01 |
| `landing_page_id` | text | Landing page the lead came through | raw leads |
| `origin` | text | Lead source (organic_search, paid_search, social, …); empty filled with `unknown` | raw leads, R02 |
| `is_origin_missing` | flag | `origin` was empty in the raw data (60) | R02 |
| `seller_id` | text | Seller ID once the deal closed; joins to `order_items_clean` | raw deals |
| `sdr_id` | text | Sales development rep who qualified the lead | raw deals |
| `sr_id` | text | Sales rep who closed the deal | raw deals |
| `won_date` | date | Date the deal closed (time removed) | raw deals, R01 |
| `won_datetime` | datetime | Original close date and time | raw deals, R01 |
| `business_segment` | text | Seller's business segment; empty filled with `unknown` | raw deals, R07 |
| `lead_type` | text | Lead type (online_medium, industry, …); empty filled with `unknown` | raw deals, R07 |
| `business_type` | text | reseller / manufacturer / other; empty filled with `unknown` | raw deals, R07 |
| `lead_behaviour_profile` | text | Behaviour profile (cat, eagle, wolf, shark); empty filled with `unknown` | raw deals, R06 |
| `is_multi_profile` | flag | Lead has more than one profile, e.g. "cat, wolf" (16) | R06 |
| `has_company`, `has_gtin`, `average_stock`, `declared_product_catalog_size` | mixed | Kept as raw; ~92% empty, too sparse for analysis | R05 |
| `declared_monthly_revenue` | number | Revenue the seller declared; 0 replaced with empty | R04 |
| `is_declared_revenue_missing` | flag | Declared revenue was 0, i.e. not answered (797). Never use as deal value | R04 |
| `is_closed` | flag | Lead became a closed deal (842) | derived |
| `days_to_close` | number | `won_date − first_contact_date` (median 14) | derived |
| `is_invalid_close_time` | flag | Deal closed before first contact (1) | R03 |
| `first_sale_date` | date | Seller's first non-canceled order | derived |
| `has_sale` | flag | Seller has ≥ 1 non-canceled order item (379) | derived |
| `days_to_first_sale` | number | `first_sale_date − won_date` (median 44) | derived |
| `days_observable` | number | Days of order data after `won_date` up to 2018-08-31, when order data effectively ends. Negative for the 50 deals won after that date (they are correctly not observable) | R09 |
| `is_observable` | flag | `days_observable` ≥ 90, so "did they sell?" can be judged fairly (667 of 842) | R09 |

## `data/cleaned/order_items_clean` (.parquet + .csv)

**Grain:** one row per order item sold by a closed seller. **Rows:** 5,044.

| Column | Type | Meaning | Source / rule |
|---|---|---|---|
| `order_id` + `order_item_id` | text + integer | Unique key of the order item | raw order items |
| `product_id` | text | Product ID | raw order items |
| `seller_id` | text | Seller ID; joins to `leads_clean` | raw order items |
| `shipping_limit_date` | text | Seller's shipping deadline | raw order items |
| `price` | number | Item price | raw order items |
| `freight_value` | number | Shipping cost for the item | raw order items |
| `order_status` | text | delivered, shipped, canceled, unavailable, … | raw orders |
| `order_purchase_timestamp` | datetime | When the customer placed the order | raw orders, R01 |
| `is_canceled` | flag | Status is canceled or unavailable (8 items here). Revenue KPIs exclude these | R10 |
| `product_category_name_english` | text | Category in English; 2 missing translations added by hand; empty → `unknown` | R08 |
| `revenue_price` | number | Revenue = `price` | R11 |
| `revenue_with_freight` | number | Revenue = `price + freight_value` | R11 |
| `revenue` | number | Default revenue for KPIs (= `revenue_price` until the team decides) | R11 |

## `data/cleaned/control_totals.json`

Official numbers written by `Clean/validate.py`. SQL and Power BI must match them.

| Key | Value |
|---|---:|
| `leads` | 8,000 |
| `closed_deals` | 842 |
| `lead_to_deal_pct` | 10.52 |
| `sellers_with_sale` | 379 |
| `order_items_closed_sellers` | 5,044 |
| `revenue_all` | 676,851.48 |
| `revenue_excl_canceled` | 674,005.39 |
| `revenue_with_freight_excl_canceled` | 772,816.77 |
| `observable_deals` | 667 |
| `observable_deals_with_sale` | 345 |