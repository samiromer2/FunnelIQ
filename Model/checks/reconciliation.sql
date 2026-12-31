-- Every row is one check: actual must equal expected. build_model.py stops if any differ.
WITH t AS (SELECT * FROM read_json('data/cleaned/control_totals.json')),
checks(check_name, actual, expected) AS (
    -- 1. Totals match Samriti's control totals
    SELECT 'leads', (SELECT count(*) FROM fact_funnel)::DOUBLE, (SELECT leads FROM t)::DOUBLE
    UNION ALL SELECT 'closed deals', (SELECT count(*) FROM fact_funnel WHERE is_closed), (SELECT closed_deals FROM t)
    UNION ALL SELECT 'lead-to-deal %', (SELECT 100.0 * count(*) FILTER (is_closed) / count(*) FROM fact_funnel), (SELECT lead_to_deal_pct FROM t)
    UNION ALL SELECT 'sellers with a sale', (SELECT count(*) FROM fact_funnel WHERE has_sale), (SELECT sellers_with_sale FROM t)
    UNION ALL SELECT 'order items', (SELECT count(*) FROM fact_orders), (SELECT order_items_closed_sellers FROM t)
    UNION ALL SELECT 'revenue, all', (SELECT sum(revenue) FROM fact_orders), (SELECT revenue_all FROM t)
    UNION ALL SELECT 'revenue excl. canceled', (SELECT sum(revenue) FROM fact_orders WHERE NOT is_canceled), (SELECT revenue_excl_canceled FROM t)
    UNION ALL SELECT 'revenue with freight excl. canceled', (SELECT sum(revenue_with_freight) FROM fact_orders WHERE NOT is_canceled), (SELECT revenue_with_freight_excl_canceled FROM t)
    UNION ALL SELECT 'observable deals', (SELECT count(*) FROM fact_funnel WHERE is_closed AND is_observable), (SELECT observable_deals FROM t)
    UNION ALL SELECT 'observable deals with a sale', (SELECT count(*) FROM fact_funnel WHERE is_observable AND has_sale), (SELECT observable_deals_with_sale FROM t)
    -- 2. The two facts agree with each other
    UNION ALL SELECT 'funnel revenue = orders revenue', (SELECT sum(seller_revenue) FROM fact_funnel), (SELECT sum(revenue) FROM fact_orders WHERE NOT is_canceled)
    UNION ALL SELECT 'has_sale disagrees with items sold', (SELECT count(*) FROM fact_funnel WHERE is_closed AND has_sale <> (seller_items_sold > 0)), 0
    -- 3. Keys are unique (duplicates = 0)
    UNION ALL SELECT 'duplicate leads', (SELECT count(*) - count(DISTINCT mql_id) FROM fact_funnel), 0
    UNION ALL SELECT 'duplicate order items', (SELECT count(*) - count(DISTINCT (order_id, order_item_id)) FROM fact_orders), 0
    UNION ALL SELECT 'duplicate sellers', (SELECT count(*) - count(DISTINCT seller_id) FROM dim_seller), 0
    UNION ALL SELECT 'duplicate dates', (SELECT count(*) - count(DISTINCT date_key) FROM dim_date), 0
    -- 4. Every key finds its dimension row (orphans = 0). Leads without a deal may have null deal keys.
    UNION ALL SELECT 'funnel: contact date orphans', (SELECT count(*) FROM fact_funnel f ANTI JOIN dim_date d ON d.date_key = f.first_contact_date_key), 0
    UNION ALL SELECT 'funnel: won date orphans', (SELECT count(*) FROM (FROM fact_funnel WHERE is_closed) f ANTI JOIN dim_date d ON d.date_key = f.won_date_key), 0
    UNION ALL SELECT 'funnel: first sale date orphans', (SELECT count(*) FROM (FROM fact_funnel WHERE has_sale) f ANTI JOIN dim_date d ON d.date_key = f.first_sale_date_key), 0
    UNION ALL SELECT 'funnel: source orphans', (SELECT count(*) FROM fact_funnel f ANTI JOIN dim_lead_source d USING (origin_key)), 0
    UNION ALL SELECT 'funnel: SR orphans', (SELECT count(*) FROM (FROM fact_funnel WHERE is_closed) f ANTI JOIN dim_rep d USING (sr_key)), 0
    UNION ALL SELECT 'funnel: SDR orphans', (SELECT count(*) FROM (FROM fact_funnel WHERE is_closed) f ANTI JOIN dim_sdr d USING (sdr_key)), 0
    UNION ALL SELECT 'funnel: segment orphans', (SELECT count(*) FROM (FROM fact_funnel WHERE is_closed) f ANTI JOIN dim_segment d USING (segment_key)), 0
    UNION ALL SELECT 'funnel: seller orphans', (SELECT count(*) FROM (FROM fact_funnel WHERE is_closed) f ANTI JOIN dim_seller d USING (seller_id)), 0
    UNION ALL SELECT 'orders: seller orphans', (SELECT count(*) FROM fact_orders f ANTI JOIN dim_seller d USING (seller_id)), 0
    UNION ALL SELECT 'orders: date orphans', (SELECT count(*) FROM fact_orders f ANTI JOIN dim_date d ON d.date_key = f.order_date_key), 0
    UNION ALL SELECT 'orders: category orphans', (SELECT count(*) FROM fact_orders f ANTI JOIN dim_product_category d USING (category_key)), 0
)
-- Tolerance: half a cent. The lead-to-deal rate is exactly 10.525%, which Python rounds to 10.52
-- and SQL to 10.53, so it is compared unrounded and may sit right on that limit.
SELECT check_name, actual, expected, coalesce(abs(actual - expected) < 0.00501, false) AS passed
FROM checks;
