# FunnelIQ

**Lead-to-revenue intelligence:** where a business loses potential customers, and which leads, channels and sales reps turn into real revenue.

> **Status:** planning. Dataset A (Olist) is downloaded and every stage folder has its plan; no pipeline code yet.

## The question

> *"Where do we lose potential customers, and which leads, channels and sales reps turn into real revenue?"*

Most funnel analyses stop at "deal closed". FunnelIQ follows the customer one step further: did that deal ever turn into actual sales?

```
Lead → Contacted → Deal closed → First sale → Revenue
```

## Team

| | Role |
|---|---|
| **Samir Omer** | Data collection + Power BI dashboard + report |
| **Samriti** | Data cleaning + validation |
| **Rebal** | Data model + SQL analysis |

Same team and way of working as [SupplyChainIQ](https://github.com/mallick-rebal/SupplyChain_Analysis): Raw → Clean → Model → Analyze → Act, with pull requests, reviews and reconciled totals (Python = SQL = Power BI).

## Folder structure

```
FunnelIQ/
├── docs/            project idea + PROJECT_PLAN.md
├── PitchDeck/       team pitch deck
├── data/            Samir: raw/ (gitignored, see data/README.md) · cleaned/
├── Clean/           Samriti: profiling, cleaning rules, validation
├── Model/           Rebal: star schema (DuckDB), reconciliation checks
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

## Decisions for the kickoff meeting

- [ ] Dataset: A (Olist marketing funnel + e-commerce, recommended and downloaded), B (CRM sales pipeline) or C (Google Merchandise Store)
- [ ] The four data findings in [`docs/PROJECT_PLAN.md`](docs/PROJECT_PLAN.md#things-the-data-changes-about-the-original-idea)
- [ ] Project name
- [x] Role rotation: Samir collection + Power BI, Samriti cleaning, Rebal model + SQL
- [ ] Start date
- [ ] Teaser LinkedIn post
