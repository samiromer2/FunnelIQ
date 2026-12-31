# FunnelIQ

**Lead-to-revenue intelligence:** where a business loses potential customers, and which leads, channels and sales reps turn into real revenue.

> **Status:** in progress. The data is cleaned and modelled, and every total is checked. SQL analysis is next, then the Power BI dashboard.

## The question

> *"Where do we lose potential customers, and which leads, channels and sales reps turn into real revenue?"*

Most funnel analyses stop at "deal closed". FunnelIQ follows the customer one step further: did that deal ever turn into actual sales?

```
Lead → Deal closed → First sale → Revenue
```

## The funnel so far

| Step | Count | |
|---|---:|---|
| Leads | 8,000 | |
| Deals closed | 842 | 10.5% of leads |
| Sellers with a sale | 379 | 45% of deals |
| Marketplace sales by those sellers | R$ 674,005 | item price, canceled orders excluded |

Some deals closed too late for a sale to show up in the data. Among the 667 deals with at least 90 days of order data, 345 (52%) had a sale.

*Data: Olist public datasets, leads from Jun 2017 to May 2018, orders up to Aug 2018.*

## Progress

| Stage | Owner | Status |
|---|---|---|
| Collect | Samir | ✅ Done |
| Clean + validate | Samriti | ✅ Done, 7 checks pass |
| Model (star schema) | Samir | ✅ Done, 27 checks pass |
| Predict (Phase 2 idea) | Samir | 🧪 Built, team to confirm at kickoff |
| SQL analysis | Rebal | ⏭️ Next |
| Power BI + report | Samir | Planned |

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
├── data/            Samir: raw/ (see data/README.md) · cleaned/
├── Clean/           Samriti: profiling, cleaning rules, validation
├── Model/           Samir: star schema (DuckDB), reconciliation checks
├── Predict/         Samir: lead and deal scoring (Phase 2 idea)
├── Analyze/         Rebal: SQL per question, findings
└── Business Act/    Samir: Power BI dashboard + report
```

## Run it

The data is already in the repo. To rebuild everything from the raw files:

```bash
pip install -r requirements.txt
python Clean/clean_pipeline.py
python Clean/validate.py
python Model/build_model.py
python Predict/score_funnel.py
```

To download the raw data again: `python scripts/download_data.py`

## Documents

| File | What |
|---|---|
| [`PitchDeck/FunnelIQ_Team_Pitch_Deck.pptx`](PitchDeck/FunnelIQ_Team_Pitch_Deck.pptx) | 12-slide team pitch, with speaker notes |
| [`docs/project_idea.md`](docs/project_idea.md) | Full project idea: datasets, six questions, scope, roles, post plan, timeline |
| [`docs/PROJECT_PLAN.md`](docs/PROJECT_PLAN.md) | Working plan: roles, folders, timeline, decisions, definition of done |
| [`data/README.md`](data/README.md) | Data sources, files, row counts, first checks |
| [`Clean/cleaning_report.md`](Clean/cleaning_report.md) | What was wrong in the data and how it was handled |
| [`Model/README.md`](Model/README.md) | Star schema, KPI definitions, how to use the tables |
| [`docs/PREDICTION_GUIDE.md`](docs/PREDICTION_GUIDE.md) | Why and how we predict, and how to reuse it |
| [`docs/POST_TIMELINE.md`](docs/POST_TIMELINE.md) | LinkedIn post dates, posting times and why |

## Decisions for the kickoff meeting

- [ ] Dataset: A (Olist marketing funnel + e-commerce, recommended and downloaded), B (CRM sales pipeline) or C (Google Merchandise Store)
- [ ] The four data findings in [`docs/PROJECT_PLAN.md`](docs/PROJECT_PLAN.md#things-the-data-changes-about-the-original-idea)
- [ ] Project name
- [ ] Revenue: item price only (used now) or price + freight
- [ ] Keep the prediction stage as Phase 2?
- [x] Roles: Samir collection + model + Power BI, Samriti cleaning, Rebal SQL analysis
- [x] Start date: week of Dec 14, 2026
- [x] Teaser LinkedIn posts: one from each of our accounts, Jan 5–7 ([timeline](docs/POST_TIMELINE.md))
