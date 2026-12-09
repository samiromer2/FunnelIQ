# Project 2 idea: Sales Funnel Analytics

**Status:** idea for team discussion. Nothing is built yet.
**Team:** Samir · Samriti · Rebal (same team as SupplyChainIQ)
**Goal:** a second portfolio project, built in public on LinkedIn, that shows recruiters we can do **sales and revenue analytics**, not just operations.

---

## 1. Why this project

SupplyChainIQ shows we can clean messy data, build a star schema, write SQL and ship a Power BI dashboard, all on **operations** data.

Most analyst job posts, though, are about **sales, marketing and revenue**: conversion rates, pipelines, sales-rep performance, "where are we losing customers?". A funnel project covers exactly that, and it reuses the way of working we already have.

**What a recruiter should take away:**
- We understand how a business makes money, from first contact to revenue.
- We can measure conversion and speed, and compare teams fairly.
- We work like an analytics team: same pipeline, reviews, matching totals.

## 2. The core question

> **"Where do we lose potential customers, and which leads, channels and sales reps turn into real revenue?"**

The same style as SupplyChainIQ: start from a manager's decision, not a chart.

## 3. Dataset options (team decision)

We need public data with funnel **stages**, preferably **sales agents**, and ideally what happens **after** the sale.

| | A. Olist marketing funnel + e-commerce ⭐ | B. CRM sales pipeline (Maven Analytics) | C. Google Merchandise Store (GA4 sample) |
|---|---|---|---|
| What it is | Brazilian marketplace: leads (sellers wanting to join) → closed deals → those sellers' actual orders | B2B pipeline: opportunities moving through stages, by sales agent, manager and product | Website funnel: visit → product view → add to cart → checkout → purchase |
| Size (approx., verify on download) | ~8,000 leads, ~840 closed deals, ~100k orders | ~8,800 opportunities, ~35 agents | Millions of events |
| Funnel stages | Lead → deal → first sale → revenue | Prospecting → Engaging → Won / Lost | Session → view → cart → checkout → purchase |
| Sales agents | ✅ SDRs and sales reps | ✅ agents, managers, regional offices | ❌ |
| After the sale | ✅ links to real order revenue | ❌ deal value only | ✅ purchase revenue |
| Messiness (good for cleaning posts) | High: Portuguese text, many tables, missing fields | Low: already clean | Medium: nested event data |
| Access | Kaggle CSVs | Free CSVs | BigQuery public dataset (needs a Google Cloud account) |
| Story strength | **"Which leads become revenue, not just deals?"** | "Which reps win, and why?" | "Where do shoppers drop off?" |

**Recommendation: A (Olist).** It's the only option that follows a customer from **first contact all the way to revenue**, and it has real sales reps. It's also messy in realistic ways, which gives the cleaning stage a real story again. Option B is a good backup if we want a faster, simpler build.

## 4. Six questions, six decisions (draft, for option A)

| # | Area | Question | Key metrics |
|---|---|---|---|
| 01 | Funnel | Where in the funnel do we lose the most leads? | Conversion at each stage, drop-off % |
| 02 | Speed | How long does it take to close a deal, and does speed matter? | Days to close, seller activation % by speed band (only closed deals have dates) |
| 03 | Channels | Which lead sources bring leads that actually close? | Win rate and revenue per lead, by origin |
| 04 | Sales reps | Whose closed sellers actually become active, fairly compared on similar leads? | Deals, activation %, revenue per deal, days to close, adjusted for lead mix (no rep win rate: reps only exist on closed deals) |
| 05 | After the deal | Do closed sellers actually sell? Which segments bring revenue? | Sellers with ≥1 sale, revenue per closed deal, time to first sale |
| 06 | Priority | Where should sales and marketing focus next quarter? | Volume × conversion × revenue score |

As before, priority is a **transparent business rule**, not a black-box model.

## 5. Honest scope (what we will NOT claim)

- **No marketing spend data**, so no cost per lead, CAC or ROI. We measure *quality*, not *efficiency*.
- **No causal claims.** "Leads from channel X close more" is a comparison, not proof that X *causes* it.
- **No machine learning in V1.** A lead-scoring model is an option for Phase 2.
- **Public data.** Small samples (e.g. a rep with 10 deals) get a minimum-volume rule, like q03 in SupplyChainIQ.

## 6. Same pipeline, same way of working

```
RAW  →  CLEAN  →  MODEL  →  ANALYZE  →  ACT
```

Reused from SupplyChainIQ (this is a strength, not a shortcut):
- Cleaning rules with evidence and rows affected, flags instead of deletes
- Notebooks that import the pipeline, so they can't disagree with it
- `control_totals.json` + the **Python = SQL = Power BI** rule
- DuckDB star schema, SQL files with a header (question, filter, skills)
- Findings in the format **finding → $ impact → recommendation**
- Feature branches, pull requests, reviews

**First draft of the star schema (option A):**

| Table | Grain |
|---|---|
| `fact_funnel` | one row per lead, with the stage reached and dates |
| `fact_orders` | one row per order item from closed sellers |
| `dim_date`, `dim_rep`, `dim_lead_source`, `dim_segment`, `dim_seller`, `dim_product_category` | lookups |

**Power BI pages (draft):** Funnel Overview · Lead Sources · Sales Reps · Speed to Close · After the Deal · Focus Next Quarter

## 7. Roles: rotate

From Meeting 1: *each person avoids repeating their last project role.* Proposal:

| Stage | SupplyChainIQ | FunnelIQ (agreed) |
|---|---|---|
| Data collection | — | **Samir** |
| Clean + validate | Samir | **Samriti** |
| Data model | Samriti | **Samir** |
| SQL analysis | Samriti | **Rebal** |
| Power BI + report | Rebal | **Samir** |

After two projects, each of us will have owned two different stages on real team projects, which makes a strong CV and interview story.

Shared by everyone, as before: data-quality decisions, code review, QA, README, recommendations, demo.

## 8. LinkedIn post line (the main point)

Same format rules as the SupplyChainIQ series: hook in the first 2 lines, real numbers only, one visual per post, repo link in the first comment, tag the other two, 3–5 hashtags. Each person posts about the stage they owned.

| # | Step | Author | Working hook |
|---|---|---|---|
| 0 | Teaser (one from each account) | All three | "We just finished an operations project. Next, we're following the money: from first lead to revenue." |
| 1 | Kickoff | Samir | "Most funnels end at 'deal closed'. Ours keeps going: did that customer ever actually buy anything?" |
| 2 | Clean | Samriti | "[N] leads, [N] tables, two languages: what cleaning a sales funnel looked like." |
| 3 | Clean (finding) | Samriti | A surprising data issue found during profiling (like the "fake 60% drop" post) |
| 4 | Model | Samir | "A funnel isn't one table: how we modelled leads, deals and orders together." |
| 5 | Analyze: funnel + speed | Rebal | "[X]% of leads never made it past [stage]. Here's where they dropped." |
| 6 | Analyze: reps + channels | Rebal | "The rep with the most deals wasn't the best rep, once we compared like with like." |
| 7 | Act | Samir | "Six pages, one question each: the funnel dashboard." |
| 8a–c | Release | All three | One final post each, the same week |

**Timing:** start this series only after the SupplyChainIQ final posts are out, so the two series don't compete for attention. The teaser (post 0) can bridge them: it shows a team that ships one project and moves straight to the next.

## 9. Rough timeline (4–6 weeks, same as before)

| Week | Focus |
|---|---|
| 1 | Pick the dataset, charter, KPIs, data dictionary · posts 0–1 |
| 2 | Clean + validate · posts 2–3 |
| 3 | Star schema + reconciliation · post 4 |
| 4 | Funnel, speed, channel and rep analysis · posts 5–6 |
| 5 | Power BI + QA |
| 6 | Release: README, recommendations, demo · posts 7–8 |

## 10. To decide together (next sync)

- [ ] Dataset: A (Olist, recommended), B (CRM pipeline) or C (GA4)?
- [ ] Project name, e.g. **FunnelIQ**, **LeadToRevenue** or **PipelineIQ** (FunnelIQ matches SupplyChainIQ)
- [x] Roles: Samriti clean, Samir model, Rebal SQL (§7)
- [x] Start date: week of Dec 14, 2026 ([post timeline](POST_TIMELINE.md))
- [ ] New repo (recommended: one project per repo, like SupplyChain_Analysis), and whose GitHub account hosts it?
- [x] Teaser: yes, one from each of our accounts
