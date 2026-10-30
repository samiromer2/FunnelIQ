# Business Act — Power BI + report stage

Owner: **Samriti** · Input: exported star schema in `Model/output/` + KPI definitions in `Model/README.md`

## Dashboard pages (draft: one question per page)

| Page | Question | Main visuals (suggestions) |
|---|---|---|
| 1. Funnel Overview | 01 Where do we lose leads? | Funnel chart MQL → deal → first sale → revenue, KPI cards, trend by lead month |
| 2. Speed to Close | 02 Does speed matter? | Days-to-close histogram, activation % by speed band |
| 3. Lead Sources | 03 Which channels bring revenue? | Win rate and revenue per lead by origin, origin × segment matrix |
| 4. Sales Reps | 04 Whose sellers become active? | Rep table with min-volume filter, expected vs actual activation |
| 5. After the Deal | 05 Do closed sellers sell? | Activation %, days to first sale, revenue by segment, Pareto |
| 6. Focus Next Quarter | 06 Where to focus? | Ranked priority list (q16), with the formula shown on the page |

## Rules

- Measures use the KPI definitions agreed in `Model/README.md`; any filter is written in the measure description.
- Totals on page 1 must equal `control_totals.json` and the SQL results.
- Show the data window on every page (orders stop Aug 2018).

## Planned files

```
Business Act/
  README.md          ← this file
  FunnelIQ.pbix
  report.md          recommendations for sales + marketing
  screenshots/       one per page, for README and posts
```

## Open decisions

- [ ] Theme and colours (reuse SupplyChainIQ?)
- [ ] Parquet or CSV import
- [ ] Demo GIF for post 7
