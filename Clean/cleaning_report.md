# Cleaning report — FunnelIQ

**Owner:** Samriti · **Stage:** Clean + validate · **Branch:** `clean/profiling`

## What we started with

Two public Olist datasets joined into one funnel: 8,000 marketing-qualified leads, 842 closed deals, and the e-commerce orders of those sellers. Seven raw tables were in scope (leads, deals, orders, order items, products, category translation, sellers).

## How we worked

1. **Profile first** (`01_profiling.ipynb`): check size, keys, empty values, categories, dates and joins before changing anything. Every finding became a rule.
2. **Write the rules** (`cleaning_rules.md`): evidence → action → rows affected, R01–R11.
3. **One pipeline** (`clean_pipeline.py`): raw → cleaned in one command. Raw files are never edited.
4. **Validate** (`validate.py`): 7 checks must pass before the files are shared, then the control totals are written.

Two principles: **no rows are deleted** (problems get `is_*` flags), and **two tables, not one**, because leads and order items have different grains.

## Main findings

| Finding | Why it matters | What we did |
|---|---|---|
| Orders drop from 6,512 in Aug 2018 to 16 in Sep and 4 in Oct, but 50 deals closed Sep–Nov 2018 | Those sellers had no chance to show a sale; calling them "never sold" would be wrong | R09: `days_observable` + `is_observable` (≥ 90 days, measured to 2018-08-31). 667 of 842 deals are observable |
| 797 of 842 deals declare a monthly revenue of exactly 0 | 0 means "not answered", not zero revenue | R04: treated as missing and flagged; never used as deal value |
| Product categories are in Portuguese; 2 have no translation; 610 products have no category | Category charts would be unreadable or incomplete | R08: translated, 2 added by hand, empty → `unknown` |
| 1 deal closed 2 days before first contact | Impossible date order | R03: flagged `is_invalid_close_time`, kept |
| 1,234 orders are canceled or unavailable | Would inflate revenue | R10: flagged `is_canceled`; revenue KPIs exclude them |
| 4 deal columns are ~92% empty | Too sparse to analyse | R05: kept, documented |
| Revenue could be price, price + freight, or payment value | Different totals depending on the choice | R11: both `revenue_price` and `revenue_with_freight` kept; `revenue` = price by default |

## Before → after

| | Raw | Cleaned |
|---|---|---|
| Tables | 7 raw files | 2 tables + control totals |
| Leads | 8,000 | 8,000 (none deleted) |
| Closed deals | 842 | 842, joined onto their leads |
| Order items | 112,650 (all sellers) | 5,044 (closed sellers only) |
| Empty lead sources | 60 | 0 (`unknown` + flag) |
| Categories in English | 71 of 73 | all, plus `unknown` |
| Dates | text | real dates |

## Validation (all pass)

8,000 leads · `mql_id` unique · 842 closed deals · order item key unique · items only from closed sellers · no empty origin · all flags True/False.

## Control totals

| | Value |
|---|---:|
| Lead → deal conversion | 10.52% |
| Closed sellers with a real sale | 379 of 842 |
| Revenue, price only (excl. canceled) | 674,005.39 |
| Revenue with freight (excl. canceled) | 772,816.77 |
| Observable deals (≥ 90 days) with a sale | 345 of 667 |

## Limits

- Order data effectively ends in Aug 2018 (last order 2018-10-17, but only 20 orders after August), so late deals can't be judged (handled by R09).
- Reps are only recorded on closed deals, so there is no rep win rate.
- `declared_monthly_revenue` and the sparse columns are not used for analysis.
- `payment_value` (payments table) is not included in V1.

## How to rerun

```bash
python Clean/clean_pipeline.py
python Clean/validate.py
```