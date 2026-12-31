"""Scores each funnel step and measures how well the scores work on later, unseen data.
    python Predict/score_funnel.py

To reuse it on another funnel: write one SQL file per step that returns id, event_date, target and
the feature columns, then edit STEPS. See Predict/README.md.
"""
import json
import os
from pathlib import Path

import duckdb
import numpy as np
import pandas as pd
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import roc_auc_score
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import OneHotEncoder

HERE = Path(__file__).resolve().parent
OUT = HERE / "output"

STEPS = {
    # test_from: train on everything before this date, test on everything from it
    "lead_to_deal": dict(test_from="2018-04-01", features=["origin", "landing_page_id"]),
    "deal_to_sale": dict(test_from="2018-04-01",
                         features=["origin", "business_segment", "lead_type", "business_type"]),
}
TOP_SHARE = 0.20   # "if the team can only call the best 20%"
MIN_ROWS = 10      # categories rarer than this are grouped together


def build_model():
    return make_pipeline(
        OneHotEncoder(handle_unknown="infrequent_if_exist", min_frequency=MIN_ROWS),
        LogisticRegression(C=0.1, max_iter=1000),
    )


def auc_range(y, score, n=1000):
    """95% range of the AUC, by resampling the test rows."""
    rng = np.random.default_rng(0)
    aucs = []
    while len(aucs) < n:
        i = rng.integers(0, len(y), len(y))
        if 0 < y[i].sum() < len(y):
            aucs.append(roc_auc_score(y[i], score[i]))
    return [round(float(x), 3) for x in np.percentile(aucs, [2.5, 97.5])]


def run_step(name, cfg):
    df = duckdb.sql((HERE / "sql" / f"{name}.sql").read_text(encoding="utf-8")).df()
    assert df["id"].is_unique, f"{name}: ids are not unique"
    assert set(df.columns) == {"id", "event_date", "target", *cfg["features"]}, f"{name}: unexpected columns"
    is_test = pd.to_datetime(df["event_date"]) >= pd.Timestamp(cfg["test_from"])
    train, test = df[~is_test], df[is_test]

    model = build_model().fit(train[cfg["features"]], train["target"])
    df["score"] = model.predict_proba(df[cfg["features"]])[:, 1]
    y, s = test["target"].to_numpy().astype(int), df.loc[is_test, "score"].to_numpy()

    # Ties are common (same source + page = same score), so spread them evenly at the cut-off
    cut = int(round(TOP_SHARE * len(y)))
    edge = np.sort(s)[::-1][cut - 1]
    above, tied = s > edge, s == edge
    hits = y[above].sum() + y[tied].mean() * (cut - above.sum())

    metrics = dict(
        train_rows=len(train), test_rows=len(test),
        actual_rate_pct=round(100 * y.mean(), 1),
        auc=round(roc_auc_score(y, s), 3), auc_95_range=auc_range(y, s),
        accuracy_pct=round(100 * float(((s >= 0.5) == y).mean()), 1),
        accuracy_always_same_answer_pct=round(100 * max(y.mean(), 1 - y.mean()), 1),
        top20_rate_pct=round(100 * hits / cut, 1),
        top20_share_of_successes_pct=round(100 * hits / y.sum(), 1),
        predicted_successes=round(float(s.sum()), 1), actual_successes=int(y.sum()),
    )
    # Bands use training scores only, so the test rows never influence them
    lo, hi = np.quantile(df.loc[~is_test, "score"], [0.5, 0.8])
    df["band"] = np.select([df["score"] > hi, df["score"] > lo], ["high", "medium"], "low")
    df["sample"] = np.where(is_test, "test", "train")
    df["step"] = name
    return metrics, df[["step", "id", "event_date", "sample", "score", "band", "target"]]


def main():
    os.chdir(HERE.parent)
    OUT.mkdir(exist_ok=True)
    metrics, scores = {}, []
    for name, cfg in STEPS.items():
        metrics[name], s = run_step(name, cfg)
        scores.append(s)
    pd.concat(scores, ignore_index=True).to_parquet(OUT / "funnel_scores.parquet", index=False)
    (OUT / "metrics.json").write_text(json.dumps(metrics, indent=2) + "\n")
    print(json.dumps(metrics, indent=2))


if __name__ == "__main__":
    main()
