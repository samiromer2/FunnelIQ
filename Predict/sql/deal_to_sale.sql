-- step: will a closed seller make a first sale within 90 days of the deal?
-- grain: one row per closed deal from 2018 on with at least 90 days of order data (R09)
-- features: only what is known on the day the deal closes
SELECT
    f.mql_id AS id,
    d.date   AS event_date,
    coalesce(f.days_to_first_sale <= 90, false) AS target,
    o.origin,
    g.business_segment,
    g.lead_type,
    g.business_type
FROM 'Model/output/fact_funnel.parquet' f
JOIN 'Model/output/dim_date.parquet' d        ON d.date_key = f.won_date_key
JOIN 'Model/output/dim_lead_source.parquet' o ON o.origin_key = f.origin_key
JOIN 'Model/output/dim_segment.parquet' g     ON g.segment_key = f.segment_key
WHERE f.is_closed AND f.is_observable AND d.date >= DATE '2018-01-01'
ORDER BY id
