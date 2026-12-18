# Cleaning tasks — Samriti

Move to the GitHub board when ready (Backlog → Ready → In Progress → Review → Done).
Rule IDs refer to [cleaning_rules.md](cleaning_rules.md).

## Setup
- [x] Raw data downloaded by Samir (`python scripts/download_data.py`, see `data/README.md`)
- [ ] Scaffold notebooks, pipeline and validation script
- [ ] `requirements.txt` (pandas, pyarrow, duckdb, jupyter)

## Profiling (`01_profiling`)
- [ ] Shape, grain, keys, nulls, duplicates per table
- [ ] Categorical values: `origin`, `business_segment`, `lead_type`, `lead_behaviour_profile`, `business_type`
- [ ] Dates: lead, deal and order windows side by side (see R09)
- [ ] Join coverage: MQL → deal → seller → order items
- [ ] Confirm the first checks in `data/README.md` and fill rows affected in `cleaning_rules.md`

## Early handoff (unblocks Samir's model)
- [ ] **v0** files: R01, R02, R08 (dates parsed, nulls labelled, categories translated)
- [ ] Tell Samir the v0 is ready

## Cleaning
- [ ] R01–R03 dates and close time
- [ ] R04–R07 deal attributes
- [ ] R08 categories
- [ ] R09 observation window flag
- [ ] R10 order status flags
- [ ] Fill "rows affected"; set status → implemented

## Validation
- [ ] Row counts: 8,000 leads, 842 deals, order items from closed sellers
- [ ] Keys unique (`mql_id`, `order_id` + `order_item_id`)
- [ ] Every deal matches a lead; flags are boolean; dates in expected windows
- [ ] Control totals: leads, deals, conversion %, sellers with ≥1 sale, revenue (all / excl. canceled / within window)
- [ ] Share control totals with Samir and Rebal

## Docs + handoff
- [ ] `data_dictionary.md`
- [ ] `cleaning_report.md`
- [ ] `Model/handoff_plan.md` (what Samir receives, things to know before SQL)
- [ ] PR for review
- [ ] LinkedIn posts 2 and 3 (Jan 14 and Jan 19, see `docs/POST_TIMELINE.md`); merge by **Wed Jan 13**
