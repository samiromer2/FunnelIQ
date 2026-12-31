-- Facts: the "what happened" tables, with keys pointing at the dimensions.

-- One row per order item from a closed seller. Canceled items are kept and flagged (R10).
CREATE OR REPLACE TABLE fact_orders AS
SELECT
    i.order_id,
    CAST(i.order_item_id AS INTEGER) AS order_item_id,
    i.seller_id,
    CAST(strftime(i.order_purchase_timestamp, '%Y%m%d') AS INTEGER) AS order_date_key,
    c.category_key,
    i.product_id,
    i.order_status,
    i.is_canceled,
    i.price,
    i.freight_value,
    i.revenue,               -- R11: price only
    i.revenue_with_freight   -- R11: alternative
FROM stg_order_items i
LEFT JOIN dim_product_category c ON c.category = i.product_category_name_english;

-- One row per lead. Deal columns are null when the lead never closed.
CREATE OR REPLACE TABLE fact_funnel AS
WITH seller_sales AS (   -- one row per seller BEFORE joining, so leads are never duplicated
    SELECT
        seller_id,
        count(*)                  AS items_sold,
        count(DISTINCT order_id)  AS orders_sold,
        sum(revenue)              AS revenue,
        sum(revenue_with_freight) AS revenue_with_freight
    FROM fact_orders
    WHERE NOT is_canceled
    GROUP BY seller_id
)
SELECT
    l.mql_id,
    CAST(strftime(l.first_contact_date, '%Y%m%d') AS INTEGER) AS first_contact_date_key,
    CAST(strftime(l.won_date, '%Y%m%d') AS INTEGER)           AS won_date_key,
    CAST(strftime(l.first_sale_date, '%Y%m%d') AS INTEGER)    AS first_sale_date_key,
    o.origin_key,
    r.sr_key,
    d.sdr_key,
    g.segment_key,
    l.seller_id,
    l.landing_page_id,
    l.lead_behaviour_profile,
    l.is_closed,
    l.has_sale,
    l.is_observable,          -- filter on this for activation and revenue per deal
    l.is_invalid_close_time,  -- exclude from days_to_close
    l.days_to_close,
    l.days_to_first_sale,
    l.days_observable,
    -- closed but never sold = 0; never closed = null
    CASE WHEN l.is_closed THEN CAST(coalesce(s.items_sold, 0) AS INTEGER) END           AS seller_items_sold,
    CASE WHEN l.is_closed THEN CAST(coalesce(s.orders_sold, 0) AS INTEGER) END          AS seller_orders,
    CASE WHEN l.is_closed THEN CAST(coalesce(s.revenue, 0) AS DECIMAL(12, 2)) END       AS seller_revenue,
    CASE WHEN l.is_closed THEN CAST(coalesce(s.revenue_with_freight, 0) AS DECIMAL(12, 2)) END AS seller_revenue_with_freight
FROM stg_leads l
LEFT JOIN dim_lead_source o ON o.origin = l.origin
LEFT JOIN dim_rep r         ON r.sr_id = l.sr_id
LEFT JOIN dim_sdr d         ON d.sdr_id = l.sdr_id
LEFT JOIN dim_segment g     ON g.business_segment = l.business_segment
                           AND g.lead_type = l.lead_type
                           AND g.business_type = l.business_type
LEFT JOIN seller_sales s    ON s.seller_id = l.seller_id;
