# Data

Owner (collection): **Samir**. Cleaning: TBD.

Raw CSVs are **not committed** (about 125 MB). To get them, run this from the repo root:

```bash
python scripts/download_data.py
```

Source: two public Olist datasets on Kaggle (dataset option A).

- [Marketing Funnel by Olist](https://www.kaggle.com/datasets/olistbr/marketing-funnel-olist), in `raw/marketing_funnel/`
- [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), in `raw/ecommerce/`

## Files (downloaded 2026-10-30)

| File | Rows | Grain |
|---|---:|---|
| `marketing_funnel/olist_marketing_qualified_leads_dataset.csv` | 8,000 | one marketing-qualified lead (MQL) |
| `marketing_funnel/olist_closed_deals_dataset.csv` | 842 | one closed deal (lead that signed up as a seller) |
| `ecommerce/olist_orders_dataset.csv` | 99,441 | one order |
| `ecommerce/olist_order_items_dataset.csv` | 112,650 | one item in an order (has `seller_id`, `price`) |
| `ecommerce/olist_order_payments_dataset.csv` | 103,886 | one payment on an order |
| `ecommerce/olist_order_reviews_dataset.csv` | 99,224 | one review (contains line breaks inside text fields) |
| `ecommerce/olist_customers_dataset.csv` | 99,441 | one customer per order |
| `ecommerce/olist_sellers_dataset.csv` | 3,095 | one seller |
| `ecommerce/olist_products_dataset.csv` | 32,951 | one product |
| `ecommerce/olist_geolocation_dataset.csv` | 1,000,163 | zip-code prefix to lat/lng (many duplicates) |
| `ecommerce/product_category_name_translation.csv` | 71 | Portuguese to English category name |

## How the funnel joins

```
MQL (mql_id) ──► closed deal (mql_id, seller_id) ──► order_items (seller_id) ──► orders (order_id)
```

## First checks (not cleaning yet, just facts)

- All 842 closed deals match a lead (`mql_id`). Lead-to-deal conversion is **10.5%**.
- Only **380 of 842** closed sellers (45%) appear in `order_items`. That's the "do closed sellers actually sell?" story (Q05), but it's also a **date-window issue**: leads run from 2017-06 to 2018-05 and deals close up to 2018-11, while orders effectively stop in Aug 2018 (the last order is 2018-10-17, but Sep–Oct 2018 have only 20 orders). The Clean owner should check this during cleaning before it goes into a post.
- `origin` (lead source) has 60 nulls plus 1,099 `unknown`. Decide whether to merge them.
