# FunnelIQ

**Lead-to-revenue intelligence:** where a business loses potential customers, and which leads, channels and sales reps turn into real revenue.

> **Status:** planning. Dataset A (Olist) is downloaded and every stage folder has its plan; no pipeline code yet.

## The question

> *"Where do we lose potential customers, and which leads, channels and sales reps turn into real revenue?"*

Most funnel analyses stop at "deal closed". FunnelIQ follows the customer one step further: did that deal ever turn into actual sales?

```
Lead → Deal closed → First sale → Revenue
```

## Team

| | Role |
|---|---|
| **Samir Omer** | Data collection + data model + Power BI dashboard + report |
| **Samriti** | Data cleaning + validation |
| **Rebal** | SQL analysis |

Same team and way of working as [SupplyChainIQ](https://github.com/mallick-rebal/SupplyChain_Analysis): Raw → Clean → Model → Analyze → Act, with pull requests, reviews and reconciled totals (Python = SQL = Power BI).

## Folder structure

```
FunnelIQ/
├── docs/            project idea + PROJECT_PLAN.md
├── PitchDeck/       team pitch deck
├── data/            Samir: raw/ (gitignored, see data/README.md) · cleaned/
├── Clean/           Samriti: profiling, cleaning rules, validation
├── Model/           Samir: star schema (DuckDB), reconciliation checks
├── Analyze/         Rebal: SQL per question, findings
└── Business Act/    Samir: Power BI dashboard + report
```

Get the data: `python scripts/download_data.py`

## Documents

| File | What |
|---|---|
| [`PitchDeck/FunnelIQ_Team_Pitch_Deck.pptx`](PitchDeck/FunnelIQ_Team_Pitch_Deck.pptx) | 12-slide team pitch, with speaker notes |
| [`docs/project_idea.md`](docs/project_idea.md) | Full project idea: datasets, six questions, scope, roles, post plan, timeline |
| [`docs/PROJECT_PLAN.md`](docs/PROJECT_PLAN.md) | Working plan: roles, folders, timeline, decisions, definition of done |
| [`data/README.md`](data/README.md) | Data sources, files, row counts, first checks |
| [`docs/POST_TIMELINE.md`](docs/POST_TIMELINE.md) | LinkedIn post dates, posting times and why |

## Decisions for the kickoff meeting

- [ ] Dataset: A (Olist marketing funnel + e-commerce, recommended and downloaded), B (CRM sales pipeline) or C (Google Merchandise Store)
- [ ] The four data findings in [`docs/PROJECT_PLAN.md`](docs/PROJECT_PLAN.md#things-the-data-changes-about-the-original-idea)
- [ ] Project name
- [x] Roles: Samir collection + model + Power BI, Samriti cleaning, Rebal SQL analysis
- [x] Start date: week of Dec 14, 2026
- [x] Teaser LinkedIn posts: one from each of our accounts, Dec 15–17 ([timeline](docs/POST_TIMELINE.md))
