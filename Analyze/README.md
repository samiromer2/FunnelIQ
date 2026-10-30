# Analyze — SQL analysis stage

Owner: **Samir** · Input: the star schema in `Model/` · Output: `findings.md` + query results for Power BI

Every SQL file starts with a header:

```sql
-- question: 03 Channels
-- what: win rate and revenue per lead by origin
-- filter: excludes canceled orders; activation only for observable sellers
-- skills: CTE, conditional aggregation, RANK()
```

## Planned analyses (16, mapped to the six questions)

| # | Question | Analysis | SQL skills |
|---|---|---|---|
| q01 | 01 Funnel | Leads → deals → first sale → revenue, count and drop-off % per stage | CTE chain, conditional counts |
| q02 | 01 Funnel | Funnel by lead month (cohort) | `DATE_TRUNC`, `GROUP BY` |
| q03 | 01 Funnel | Funnel by landing page (min. volume, 495 pages) | `HAVING`, `RANK()` |
| q04 | 02 Speed | Days-to-close distribution | `PERCENTILE_CONT` |
| q05 | 02 Speed | Activation % and revenue by speed band (≤7, 8–30, 31–90, 90+ days) | `CASE` banding |
| q06 | 02 Speed | Days to close trend by month | window `AVG() OVER` |
| q07 | 03 Channels | Leads, win rate, revenue per lead by origin | conditional aggregation |
| q08 | 03 Channels | Origin × segment heatmap | pivot |
| q09 | 04 Reps | Deals, activation %, revenue per deal, days to close per SR (min. volume) | `HAVING`, `RANK()` |
| q10 | 04 Reps | Rep results adjusted for lead mix (expected vs actual activation by segment) | multi-CTE, weighted average |
| q11 | 04 Reps | SDR → SR pairs | self-join / grouping |
| q12 | 05 After the deal | Activation % for observable sellers; days to first sale | window `MIN() OVER` |
| q13 | 05 After the deal | Revenue by segment, lead type, business type | aggregation |
| q14 | 05 After the deal | Pareto: how many sellers make 80% of revenue | running `SUM() OVER` |
| q15 | 05 After the deal | Top categories sold by closed sellers | join to category |
| q16 | 06 Priority | **Priority score** per origin × segment: volume × conversion × revenue per lead, ranked | normalisation + `RANK()` |

q16 feeds Samriti's **Focus Next Quarter** page. Agree on the formula early.

## Things to remember

- Reps only exist on closed deals: no rep win rate (see `docs/PROJECT_PLAN.md`).
- Activation and revenue per deal use **observable sellers only** (Clean R09).
- Minimum volume rule for reps, sources and pages.
- Findings are comparisons, not causes.

## Planned folder layout

```
Analyze/
  README.md     ← this file
  sql/          q01_funnel_stages.sql … q16_priority_score.sql
  findings.md
```
