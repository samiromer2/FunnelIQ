-- Staging: read the cleaned files as they are, fix types only. No business rules here.
CREATE OR REPLACE VIEW stg_leads AS
SELECT * REPLACE (
    CAST(first_contact_date AS DATE) AS first_contact_date,
    CAST(won_date AS DATE)           AS won_date,
    CAST(first_sale_date AS DATE)    AS first_sale_date,
    CAST(days_to_close AS INTEGER)      AS days_to_close,
    CAST(days_to_first_sale AS INTEGER) AS days_to_first_sale,
    CAST(days_observable AS INTEGER)    AS days_observable
)
FROM read_parquet('data/cleaned/leads_clean.parquet');

CREATE OR REPLACE VIEW stg_order_items AS
SELECT * REPLACE (
    CAST(price AS DECIMAL(12, 2))                AS price,
    CAST(freight_value AS DECIMAL(12, 2))        AS freight_value,
    CAST(revenue AS DECIMAL(12, 2))              AS revenue,
    CAST(revenue_with_freight AS DECIMAL(12, 2)) AS revenue_with_freight
)
FROM read_parquet('data/cleaned/order_items_clean.parquet');

-- Seller location is only in the raw sellers file. Zip prefix stays text (leading zeros).
CREATE OR REPLACE VIEW stg_sellers AS
SELECT seller_id, seller_city, seller_state
FROM read_csv('data/raw/ecommerce/olist_sellers_dataset.csv', header = true, all_varchar = true);
