-- step: will a new lead become a deal within 90 days?
-- grain: one row per lead from 2018 on. 2017 leads are left out: deals are only recorded from
--        Dec 2017, so older leads look like they never closed.
-- features: only what is known on the day of first contact. Segment, reps and behaviour profile
--           exist only AFTER a deal closes, so using them would leak the answer.
SELECT
    f.mql_id AS id,
    d.date   AS event_date,
    coalesce(f.is_closed AND f.days_to_close <= 90, false) AS target,
    o.origin,
    f.landing_page_id
FROM 'Model/output/fact_funnel.parquet' f
JOIN 'Model/output/dim_date.parquet' d        ON d.date_key = f.first_contact_date_key
JOIN 'Model/output/dim_lead_source.parquet' o ON o.origin_key = f.origin_key
WHERE d.date >= DATE '2018-01-01'
ORDER BY id
