-- Dimensions: the "by what" tables used to slice and filter.

-- One row per day. Covers every date in the funnel and the orders.
CREATE OR REPLACE TABLE dim_date AS
SELECT
    CAST(strftime(d, '%Y%m%d') AS INTEGER) AS date_key,
    CAST(d AS DATE)                        AS date,
    CAST(year(d) AS INTEGER)               AS year,
    CAST(quarter(d) AS INTEGER)            AS quarter,
    CAST(month(d) AS INTEGER)              AS month,
    strftime(d, '%b %Y')                   AS month_label,
    CAST(strftime(d, '%Y%m') AS INTEGER)   AS month_sort,   -- sort month_label by this in Power BI
    CAST(date_trunc('month', d) AS DATE)   AS month_start,
    CAST(isodow(d) AS INTEGER)             AS weekday_number,  -- 1 = Monday
    strftime(d, '%a')                      AS weekday_label,
    CAST(d AS DATE) <= DATE '2018-08-31'   AS is_order_data_window  -- R09: orders effectively stop after this
FROM generate_series(TIMESTAMP '2017-06-01', TIMESTAMP '2018-12-31', INTERVAL 1 DAY) AS t(d);

CREATE OR REPLACE TABLE dim_lead_source AS
SELECT CAST(row_number() OVER (ORDER BY origin) AS INTEGER) AS origin_key, origin
FROM (SELECT DISTINCT origin FROM stg_leads);

-- Sales rep who closed the deal. IDs are anonymous hashes, so each gets a short readable label.
CREATE OR REPLACE TABLE dim_rep AS
SELECT
    CAST(row_number() OVER (ORDER BY sr_id) AS INTEGER) AS sr_key,
    sr_id,
    'SR ' || lpad(CAST(row_number() OVER (ORDER BY sr_id) AS VARCHAR), 2, '0') AS sr_label
FROM (SELECT DISTINCT sr_id FROM stg_leads WHERE is_closed);

-- Sales development rep who qualified the lead. Own table, so a report can use SR and SDR together.
CREATE OR REPLACE TABLE dim_sdr AS
SELECT
    CAST(row_number() OVER (ORDER BY sdr_id) AS INTEGER) AS sdr_key,
    sdr_id,
    'SDR ' || lpad(CAST(row_number() OVER (ORDER BY sdr_id) AS VARCHAR), 2, '0') AS sdr_label
FROM (SELECT DISTINCT sdr_id FROM stg_leads WHERE is_closed);

-- One row per combination that occurs in the closed deals.
CREATE OR REPLACE TABLE dim_segment AS
SELECT
    CAST(row_number() OVER (ORDER BY business_segment, lead_type, business_type) AS INTEGER) AS segment_key,
    business_segment, lead_type, business_type
FROM (SELECT DISTINCT business_segment, lead_type, business_type FROM stg_leads WHERE is_closed);

-- Every closed seller. Sellers missing from the raw sellers file get 'unknown' location.
CREATE OR REPLACE TABLE dim_seller AS
SELECT
    l.seller_id,
    coalesce(s.seller_city, 'unknown')  AS seller_city,
    coalesce(s.seller_state, 'unknown') AS seller_state
FROM stg_leads l
LEFT JOIN stg_sellers s USING (seller_id)
WHERE l.is_closed;

CREATE OR REPLACE TABLE dim_product_category AS
SELECT
    CAST(row_number() OVER (ORDER BY product_category_name_english) AS INTEGER) AS category_key,
    product_category_name_english AS category
FROM (SELECT DISTINCT product_category_name_english FROM stg_order_items);
