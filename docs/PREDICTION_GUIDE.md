# Prediction guide for the team

Why we predict, why we do it this way, and how to reuse it on a real funnel. No machine learning background needed.

- Code and full results: [Predict/README.md](../Predict/README.md)
- The tables it reads: [Model/README.md](../Model/README.md)

## The short version

1. A sales team can't give every lead the same attention, so we **rank leads by how likely they are to become a deal**.
2. We use **logistic regression**, a simple method that can be explained to a manager.
3. We tested it on later leads that it had never seen. **Working the top half of the list reaches 77% of the deals.** Working half the leads at random would reach 50%.
4. It's a way to set priorities. It doesn't say for certain whether one lead will buy.

## Two meanings of "model"

| | Data model (`Model/`) | Predictive model (`Predict/`) |
|---|---|---|
| What it is | Organised tables (a star schema) | A formula that gives each lead a score |
| Answers | What happened? | What is likely to happen? |
| Used by | SQL and Power BI | The sales team, to decide who to contact first |

The second is built on the first. If the tables are wrong, the predictions are wrong too.

## Step by step: what we did and why

### 1. Start from a decision

The question isn't "can we use machine learning?" It's **"who should sales contact first?"** If no decision would change, don't build a prediction.

### 2. Split the funnel into steps

```
Lead  →  Deal  →  First sale
```

We predict each arrow separately, because we know different things at each moment and a different team acts on it.

| Step | Who acts | What they do with the score |
|---|---|---|
| Lead → deal | Sales | Contact high-scoring leads first |
| Deal → first sale | Onboarding | Help low-scoring new sellers early |

### 3. Give everyone the same amount of time

Success means "within 90 days". Without a limit, an old lead looks better than a new one only because it had longer to close.

### 4. Use only what we knew that day

This is the most important rule. In our data, the business segment and the sales rep are only filled in **after** a deal closes. A model given those columns would look almost perfect, and be useless for a new lead. This mistake is called **data leakage**.

Ask of every column: *"On the day we need the score, would this already be filled in?"* If not, leave it out.

### 5. Remove data that would teach the wrong lesson

Deals were only recorded from December 2017. Leads from before then look like they almost never closed, which isn't true, so we use leads from 2018 on.

### 6. Train on the past, test on the future

We trained on January to March 2018 and tested on what came after. That's how it would work in real life. Mixing the dates would make the results look better than they are.

### 7. Compare with something simple

A score only means something next to a baseline. Ours are "pick leads at random" and "give everyone the same answer".

## Why logistic regression?

It adds up the evidence (this source helps, that landing page hurts) and turns the total into a chance between 0% and 100%.

We compared the options on the training data. AUC measures how well the leads are ranked: 0.5 is a coin flip and 1.0 is perfect.

| Method | Lead → deal | Deal → first sale |
|---|---:|---:|
| **Logistic regression (chosen)** | **0.657** | **0.610** |
| Random forest | 0.657 | 0.613 |
| Logistic regression with target encoding | 0.651 | 0.551 |

The differences between the first two are far smaller than the normal variation between runs (about 0.03 to 0.06). When methods tie, take the simplest:

- **Easy to explain.** We can say why a lead scored high.
- **Works with little data.** We only have 333 deals to train the second step.
- **Gives a chance, not only yes or no,** so leads can be ranked.
- **Fast and easy to maintain.** It runs in seconds on a laptop.

**When to choose something else:** with tens of thousands of rows and many useful columns, also test random forest or gradient boosting. Switch only if they clearly win on later data. We didn't test neural networks: with two to four columns there is nothing extra for them to find.

## How good is it?

**Lead → deal**, tested on 2,655 later leads, of which 280 became deals:

| Sales works the top… | Leads to contact | Deals reached | At random |
|---|---:|---:|---:|
| 10% | 266 | 21% | 10% |
| 20% | 531 | 41% | 20% |
| 30% | 796 | 57% | 30% |
| **50%** | **1,328** | **77%** | **50%** |

**Deal → first sale**, tested on 331 later deals, of which 152 had a sale within 90 days:

| Top… | Sellers | Sales reached | At random |
|---|---:|---:|---:|
| 20% | 66 | 28% | 20% |
| 50% | 166 | 64% | 50% |

### What we can and can't say

| Say | Don't say | Why |
|---|---|---|
| "The top half of leads contains 77% of the deals" | "We predict deals with 77% accuracy" | It's how many deals we reach, not how often we're right |
| "The top 20% close at twice the average rate" | "The model is 89.5% accurate" | Answering "no" to every lead also scores 89.5% |
| "Leads from this source close more often" | "This source causes more deals" | We see a pattern, not a reason |

## What if it worked 100%?

A perfect model would point at exactly the 280 leads that became deals. Sales would contact **about 1 lead in 10** and miss nothing. That's the upper limit of the value: around 90% less wasted effort.

No real model gets there. People change their minds, budgets move, and much of what decides a deal is never recorded. **If a model ever scores close to 100%, look for data leakage before celebrating.**

It doesn't need to be perfect to help:

- **Sales** spends its time on better leads.
- **Onboarding** sees which new sellers may need help. In our data, 322 of 667 deals with enough history had no sale at all.
- **Marketing** sees which sources bring leads that close.
- **Managers** get a rough idea of what's coming. Treat it as rough: we predicted 150 deals for May leads and 109 happened.

We can't put a money value on it here, because the data has no marketing or sales costs. The revenue in our tables is what sellers sold on the marketplace, not what Olist earned.

## How much data do we need?

We trained on smaller samples to see what changes:

| Leads used | Deals among them | AUC on later leads |
|---:|---:|---:|
| 100 | 12 | 0.62 |
| 500 | 60 | 0.67 |
| 1,000 | 119 | 0.68 |
| 2,000 | 238 | 0.69 |
| 3,343 (all) | 398 | 0.69 |

- **Count successes, not rows.** 10,000 leads with 20 deals is a small dataset.
- **As a rule of thumb, aim for at least 100 successes per step,** and several hundred to be comfortable. Below that, use simple conversion rates by group.
- **For lead → deal, more rows would barely help.** The curve has gone flat. We need **better columns**.
- **For deal → first sale, more rows should help.** It went from 0.62 with 100 deals to 0.67 with 333, and was still rising.

### Columns worth collecting in a real project

| Column | Why it may help |
|---|---|
| Company size and industry, asked on the first form | Shows whether the lead fits the product |
| Time until the first reply | Often in sales' control |
| Number of calls, emails and meetings, each with a date | Shows real interest |
| Budget and expected start date | Shows how serious the lead is |
| Reason a deal was lost | Shows what to fix |
| Marketing cost per source | Lets us measure return on spend |

Save the **date each value was filled in**. Without it we can't tell what was known at the time (step 4).

## Using it on a real project

1. **Write down the decision** and who will act on the score.
2. **Define success and the time limit**, for example "paid within 60 days".
3. **Check the size:** are there about 100 successes or more per step?
4. **List the columns** and remove any that are filled in after the event.
5. **Write one SQL file per step** in `Predict/sql/`, returning `id`, `event_date`, `target` and the columns.
6. **Edit `STEPS`** in `Predict/score_funnel.py`: the columns, and the date where testing starts.
7. **Run it** and compare the top 20% with the average rate. If they're close, stop: the scores won't help.
8. **Try it small.** Let part of the team use the scores while the rest work as usual, then compare.
9. **Check it regularly**, for example every quarter, and retrain it when results drop or the business changes.

One change is needed for live use: the script measures past data, so it only scores rows whose result is already known. Scoring brand-new leads needs a small extra step that we haven't built.

### Before using it with real customers

- **Privacy:** use only data the company is allowed to use for this, and keep customer data out of public repos.
- **Fairness:** leave out personal traits such as gender, age or ethnicity, and watch for columns that stand in for them, like postal code.
- **People decide:** a low score means "later", not "never". If low-scoring leads are never contacted, we also stop learning whether the model is right.

### When not to use it

- There are too few successes.
- Nobody will act on the score.
- The business has just changed (new product, new market), so the past is a poor guide.
- A simple rule works as well. Try that first.

## Words to know

| Word | Meaning |
|---|---|
| Feature | A column the model uses to predict |
| Target | What we predict: yes or no |
| Training / test data | What the model learns from / later data used only to check it |
| Baseline | The simple answer the model has to beat |
| AUC | How well the model ranks: 0.5 is a coin flip, 1.0 is perfect |
| Data leakage | Using information we wouldn't have had at the time |
| Backtest | Testing on past data as if it were the future |

## For the team to decide

- [ ] Do we include this in the project as Phase 2? The pitch deck says no machine learning in V1.
- [ ] Is 90 days the right limit for both steps?
- [ ] Do we show the scores in Power BI, or only in the report?
