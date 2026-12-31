"""Builds the star schema from data/cleaned/, checks it, then exports it.
    python Model/build_model.py
Nothing is exported unless every check passes.
"""
import os
from pathlib import Path
import duckdb

MODEL = Path(__file__).resolve().parent
OUT = MODEL / "output"
TABLES = ["dim_date", "dim_lead_source", "dim_rep", "dim_sdr", "dim_segment",
          "dim_seller", "dim_product_category", "fact_orders", "fact_funnel"]


def main():
    os.chdir(MODEL.parent)  # the SQL files use paths from the repo root
    con = duckdb.connect()
    for f in sorted((MODEL / "sql").glob("*.sql")):
        con.execute(f.read_text(encoding="utf-8"))

    checks = con.execute((MODEL / "checks" / "reconciliation.sql").read_text(encoding="utf-8")).fetchall()
    for name, actual, expected, passed in checks:
        print(f"{'PASS' if passed else 'FAIL'}  {name}: {actual} (expected {expected})")
    failed = [c[0] for c in checks if not c[3]]
    if failed:
        raise SystemExit(f"{len(failed)} checks failed, nothing exported: {', '.join(failed)}")

    OUT.mkdir(exist_ok=True)
    print(f"\nAll {len(checks)} checks passed. Exported to Model/output/:")
    for t in TABLES:
        con.execute(f"COPY (SELECT * FROM {t} ORDER BY ALL) TO 'Model/output/{t}.parquet' (FORMAT parquet)")
        print(f"  {t}: {con.execute(f'SELECT count(*) FROM {t}').fetchone()[0]:,} rows")


if __name__ == "__main__":
    main()
