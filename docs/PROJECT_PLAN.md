# Project Plan — FunnelIQ

Internal working plan. The public overview is in the [README](../README.md). The original idea is in [project_idea.md](project_idea.md).

**Core question:** *"Where do we lose potential customers, and which leads, channels and sales reps turn into real revenue?"*

**Dataset:** option A, Olist marketing funnel + Olist e-commerce (Kaggle, public). See [data/README.md](../data/README.md).

## Roles (rotated from SupplyChainIQ)

| Stage | Folder | Owner | Output |
|---|---|---|---|
| Collect | `data/raw/`, `scripts/` | Samir | Raw data downloaded, sources and first checks documented |
| Clean + validate | `Clean/` → `data/cleaned/` | Samriti | Cleaned funnel + order tables, data dictionary, control totals |
| Model | `Model/` | Samir | Star schema (DuckDB), reconciliation checks |
| Analyze | `Analyze/` | Rebal | SQL analyses for the six questions, findings |
| Act | `Business Act/` | Samir | 6-page Power BI dashboard + report |

Nobody repeats their last role (SupplyChainIQ: Samir cleaned, Samriti modelled, Rebal built Power BI). **Shared by everyone:** data-quality decisions, code review, QA, README, business recommendations, final demo.

## Pipeline

```
COLLECT  →  CLEAN  →  MODEL  →  ANALYZE  →  ACT
data/raw     Clean/     Model/     Analyze/    Business Act/
```

## Folder structure

```
FunnelIQ/
├── README.md                 public overview + key findings (filled at release)
├── docs/
│   ├── project_idea.md       original pitch document
│   ├── PROJECT_PLAN.md       this file
│   └── POST_TIMELINE.md      LinkedIn post dates and posting times
├── PitchDeck/                team pitch deck (+ meeting notes)
├── data/                     Samir: collection
│   ├── README.md             sources, files, row counts, join path
│   ├── raw/                  downloaded CSVs (gitignored)
│   └── cleaned/              Clean stage output + control_totals.json
├── Clean/                    Samriti: profiling, rules, pipeline, validation
├── Model/                    Samir: star schema SQL, checks, exported tables
├── Analyze/                  Rebal: SQL per question, findings.md
└── Business Act/             Samir: Power BI file, report, screenshots
```

Each stage folder has a `README.md` with its plan, handoff contract and open decisions.

## The six questions

| # | Area | Question | Decision it supports |
|---|---|---|---|
| 01 | Funnel | Where in the funnel do we lose the most leads? | Which stage to fix first |
| 02 | Speed | How long does it take to close a deal, and does speed matter? | Follow-up time targets for SDRs |
| 03 | Channels | Which lead sources bring leads that close and then sell? | Where marketing puts effort |
| 04 | Sales reps | Whose closed sellers actually become active, on similar leads? | Coaching and lead routing |
| 05 | After the deal | Do closed sellers actually sell? Which segments bring revenue? | Onboarding focus |
| 06 | Priority | Where should sales and marketing focus next quarter? | One ranked list for the team |

## Things the data changes about the original idea

Found while downloading (2026-10-30). The team should agree on these at the kickoff.

1. **Reps only exist for closed deals.** `sdr_id` and `sr_id` are in the closed-deals table only, so there is no denominator for a rep's win rate. Q04 compares reps on what happens *after* the deal (seller activation, revenue per deal, days to close), not on win rate.
2. **The funnel has fewer stages than the pitch.** There's no "Contacted" stage. The observable funnel is **MQL → closed deal → first sale → revenue**.
3. **Data windows don't line up.** Leads: Jun 2017 – May 2018. Deals won: Dec 2017 – Nov 2018. Orders effectively stop in **Aug 2018** (Sep–Oct 2018 have 20 orders). A seller who closed in Oct 2018 never had a chance to sell. Q05 needs an observation-window rule (like the low-coverage flag in SupplyChainIQ).
4. **`declared_monthly_revenue` is 0 for 797 of 842 deals.** It can't be used as deal value. Revenue comes from real orders only.

## Execution plan (6 weeks + holiday break)

Starts the week of **Dec 14, 2026**. Post dates and times: [POST_TIMELINE.md](POST_TIMELINE.md).

| Week | Dates | Focus | Owner | Deliverable | Posts |
|---|---|---|---|---|---|
| 1 | Dec 14 – 18 | Charter, KPIs, decisions above | All | This plan, data dictionary draft | none (3 teaser pictures made) |
| — | Dec 21 – Jan 3 | Holiday break (cleaning can start) | Samriti | | none |
| 2 | Jan 4 – 8 | Clean + validate, merged by **Wed Jan 13** | Samriti | Cleaning rules, cleaned tables, control totals | 3 teasers (Jan 5–7) |
| 3 | Jan 11 – 15 | Model, merged by **Wed Jan 20** | Samir | Star schema + reconciliation | 1 (Jan 12), 2 (Jan 14) |
| 4 | Jan 18 – 22 | Analyze, merged by **Mon Jan 25** (Rebal starts on the v0 model in week 3) | Rebal | Funnel, speed, channel, rep and after-deal SQL, findings | 3 (Jan 19), 4 (Jan 21) |
| 5 | Jan 25 – 29 | Power BI + QA, MVP by **Tue Feb 2** | Samir | Dashboard MVP, totals reconciled | 5 (Jan 26), 6 (Jan 28) |
| 6 | Feb 1 – 5 | Release, merged by **Mon Feb 8** | All | README findings, recommendations, demo | sneak peek (Feb 3) |
| — | Feb 8 – 12 | Posts only | All | | 7 (Feb 9), finals (Feb 11) |

## Team rhythm

- 30-min weekly sync
- GitHub board: Backlog → Ready → In Progress → Review → Done
- Feature branches + pull requests; each stage merge reviewed by one other person
- One LinkedIn post per step (drafts live in the `linkedin-posts` repo, folder `FunnelIQ/`; dates in [POST_TIMELINE.md](POST_TIMELINE.md))

## Team decisions (to confirm at kickoff)

- [ ] Dataset A confirmed
- [x] Owners: Samriti cleans, Samir models, Rebal runs the SQL analysis
- [ ] **No rows are deleted.** Problems get flag columns, the team agrees which KPIs filter them.
- [ ] Revenue definition: `price` (item revenue to the seller) vs `price + freight_value` vs `payment_value`
- [ ] Observation window for "did the seller sell?" (e.g. sellers need ≥ 60 days of order data after `won_date`)
- [ ] Minimum volume for rep and channel comparisons (e.g. ≥ 20 deals)
- [ ] Geolocation and reviews tables out of scope for V1
- [ ] No external database: everything lives in GitHub, DuckDB for SQL

## Honest scope

- No marketing spend: no cost per lead, CAC or ROI.
- No causal claims: "channel X closes more" is a comparison.
- No machine learning in V1. Lead scoring is a Phase 2 idea.
- Small groups get a minimum-volume rule.

## Definition of done

- [ ] Reproducible cleaning + validation pipeline
- [ ] Documented cleaning rules with rows affected
- [ ] Star schema with passing reconciliation checks
- [ ] 15+ SQL analyses mapped to the six questions
- [ ] 6-page Power BI dashboard
- [ ] Python = SQL = Power BI totals reconciled
- [ ] Data dictionary + architecture diagram
- [ ] Recommendations in the format finding → $ impact → recommendation
- [ ] README with findings + 5–10 minute demo

**QA rule:** if Python ≠ SQL ≠ Power BI, we do not ship.
