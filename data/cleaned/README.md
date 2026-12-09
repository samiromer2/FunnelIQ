# Cleaned data

Output of the Clean stage (owner: Samriti). Empty until the cleaning pipeline runs.

| File | Grain |
|---|---|
| `leads_clean.parquet` (+ `.csv`) | one row per lead, closed-deal columns joined on |
| `order_items_clean.parquet` (+ `.csv`) | one row per order item from a closed seller |
| `control_totals.json` | official counts and totals that SQL and Power BI must match |

Rules and column definitions: [`Clean/cleaning_rules.md`](../../Clean/cleaning_rules.md), `Clean/data_dictionary.md`.
