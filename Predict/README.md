# Predict — funnel scoring stage (Phase 2)

Input: the star schema in `Model/output/`. Output: a score per lead and per deal, plus an honest test of how good the scores are.

The pitch deck lists lead scoring as a Phase 2 idea, so this is an add-on: nothing in V1 depends on it.

**New here? Start with the [team guide](../docs/PREDICTION_GUIDE.md):** why we predict, why this method, and how to reuse it.

```bash
pip install -r requirements.txt
python Model/build_model.py
python Predict/score_funnel.py
```

## What it predicts

| Step | Question | Known at that moment |
|---|---|---|
| `lead_to_deal` | Will this lead become a deal within 90 days? | lead source, landing page |
| `deal_to_sale` | Will this new seller make a first sale within 90 days? | lead source, segment, lead type, business type |

Method: logistic regression. On the training data, random forest and other variants did no better, and this one is easier to explain.

## Results

Trained on Jan–Mar 2018, tested on later leads and deals (Apr–Jun 2018) that played no part in choosing the model.

| | Lead → deal | Deal → first sale |
|---|---:|---:|
| Tested on | 2,655 leads | 331 deals |
| Actual success rate | 10.5% | 45.9% |
| **Success rate in the top-scored 20%** | **21.4%** | **65.2%** |
| Share of all successes found in that 20% | 40.6% | 28.3% |
| AUC (0.5 = coin flip, 1 = perfect) | 0.69 (0.66–0.73) | 0.67 (0.61–0.72) |
| Accuracy | 89.5% | 62.2% |
| Accuracy of always giving the same answer | 89.5% | 54.1% |
| Successes predicted / actual | 307 / 280 | 139 / 152 |

**In plain words:** call the top 20% of leads first and you reach about 40% of the future deals, twice as many as calling at random.

## What we don't claim

- **Not "89.5% accurate".** Saying "no" to every lead scores the same, because only 1 in 10 closes. Use the top-20% numbers instead.
- **It ranks leads; it doesn't decide them.** Even in the top 20%, about 4 in 5 leads don't close.
- **Monthly forecasts are rough.** April was close (157 predicted, 171 actual), but May was not (150 predicted, 109 actual).
- **It's a backtest on five months of 2018 data.** The 90-day outcomes of March leads were only known after April began, so a live version would have had slightly less to learn from.
- **No causes.** A high-scoring source is a pattern, not a reason.

The data limits the result more than the method does: for a new lead we only know the source and the landing page. Company size, budget, number of contacts or response time would probably help most.

## Why some data is left out

- **2017 leads.** Deals are only recorded from Dec 2017, so earlier leads look like they never closed.
- **Segment, reps and behaviour profile in `lead_to_deal`.** They're only filled in after a deal closes. Using them would give a near-perfect score that is useless in real life.
- **Deals with under 90 days of order data** (Clean R09).

## Use it as a template

1. Write one SQL file per funnel step in `sql/`, returning `id`, `event_date`, `target` (true/false) and the feature columns.
2. Only include what is known **on the event date**, and give every row the same time to succeed (here 90 days).
3. Edit `STEPS` in `score_funnel.py`: the features and the date where testing starts.
4. Run it, then compare the top-20% rate with the actual rate. If they're about the same, the scores aren't useful.

## Output

| File | What |
|---|---|
| `output/funnel_scores.parquet` | `step`, `id` (= `mql_id`), `event_date`, `sample`, `score`, `band` (high / medium / low), `target` |
| `output/metrics.json` | the numbers above |

In reports, use only rows with `sample = 'test'` to show performance.
