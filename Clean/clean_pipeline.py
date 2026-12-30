"""FunnelIQ cleaning pipeline: raw CSVs -> data/cleaned/. Run from the repo root:
    python Clean/clean_pipeline.py
"""
from pathlib import Path
import pandas as pd

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "data" / "raw"
OUT = ROOT / "data" / "cleaned"
OBSERVE_DAYS = 90  # R09: team decision at kickoff, change here
ORDER_DATA_END = pd.Timestamp("2018-08-31")  # R09: orders effectively stop after Aug 2018

def load():
    mf, ec = RAW / "marketing_funnel", RAW / "ecommerce"
    return dict(
        leads=pd.read_csv(mf / "olist_marketing_qualified_leads_dataset.csv"),
        deals=pd.read_csv(mf / "olist_closed_deals_dataset.csv"),
        orders=pd.read_csv(ec / "olist_orders_dataset.csv"),
        items=pd.read_csv(ec / "olist_order_items_dataset.csv"),
        products=pd.read_csv(ec / "olist_products_dataset.csv"),
        translation=pd.read_csv(ec / "product_category_name_translation.csv"),
        sellers=pd.read_csv(ec / "olist_sellers_dataset.csv"),
    )

def clean_leads(leads, deals):
    leads, deals = leads.copy(), deals.copy()
    # R01: dates
    leads["first_contact_date"] = pd.to_datetime(leads["first_contact_date"])
    deals["won_datetime"] = pd.to_datetime(deals["won_date"])
    deals["won_date"] = deals["won_datetime"].dt.normalize()
    # R02: origin
    leads["is_origin_missing"] = leads["origin"].isna()
    leads["origin"] = leads["origin"].fillna("unknown")
    # R04: declared revenue 0 = missing
    deals["is_declared_revenue_missing"] = deals["declared_monthly_revenue"].eq(0)
    deals.loc[deals["is_declared_revenue_missing"], "declared_monthly_revenue"] = pd.NA
    # R06: behaviour profile
    deals["is_multi_profile"] = deals["lead_behaviour_profile"].str.contains(",", na=False)
    deals["lead_behaviour_profile"] = deals["lead_behaviour_profile"].fillna("unknown")
    # R07: other category nulls
    for c in ["business_segment", "lead_type", "business_type"]:
        deals[c] = deals[c].fillna("unknown")
    # R05: sparse columns are kept as they are (documented only)
    df = leads.merge(deals, on="mql_id", how="left", validate="one_to_one")
    # leads without a deal get False, not empty, in the deal flags
    for c in ["is_declared_revenue_missing", "is_multi_profile"]:
        df[c] = df[c].fillna(False).astype(bool)
    df["is_closed"] = df["seller_id"].notna()
    df["days_to_close"] = (df["won_date"] - df["first_contact_date"]).dt.days
    # R03: closed before first contact
    df["is_invalid_close_time"] = df["days_to_close"].lt(0)
    return df

def clean_items(items, orders, products, translation, closed_sellers):
    orders = orders.copy()
    orders["order_purchase_timestamp"] = pd.to_datetime(orders["order_purchase_timestamp"])
    # R10: status flags
    orders["is_canceled"] = orders["order_status"].isin(["canceled", "unavailable"])
    # R08: categories in English
    extra = pd.DataFrame({
        "product_category_name": ["pc_gamer", "portateis_cozinha_e_preparadores_de_alimentos"],
        "product_category_name_english": ["pc_gamer", "portable_kitchen_food_preparers"],
    })
    tr = pd.concat([translation, extra], ignore_index=True)
    prod = products[["product_id", "product_category_name"]].merge(tr, on="product_category_name", how="left")
    prod["product_category_name_english"] = prod["product_category_name_english"].fillna("unknown")
    df = items[items["seller_id"].isin(closed_sellers)]
    df = df.merge(orders[["order_id", "order_status", "order_purchase_timestamp", "is_canceled"]],
                  on="order_id", how="left", validate="many_to_one")
    df = df.merge(prod[["product_id", "product_category_name_english"]],
                  on="product_id", how="left", validate="many_to_one")
    # R11: keep both revenue options as their own columns
    df["revenue_price"] = df["price"]
    df["revenue_with_freight"] = df["price"] + df["freight_value"]
    df["revenue"] = df["revenue_price"]  # default for KPIs until the team decides
    return df, orders

def add_sales_columns(leads_df, items_df, orders):
    sold = items_df[~items_df["is_canceled"]]
    first_sale = sold.groupby("seller_id")["order_purchase_timestamp"].min().dt.normalize().rename("first_sale_date")
    df = leads_df.merge(first_sale, on="seller_id", how="left")
    df["has_sale"] = df["first_sale_date"].notna()
    df["days_to_first_sale"] = (df["first_sale_date"] - df["won_date"]).dt.days
    # R09: observation window
    df["days_observable"] = (ORDER_DATA_END - df["won_date"]).dt.days
    df["is_observable"] = df["days_observable"].ge(OBSERVE_DAYS)
    return df

def main():
    d = load()
    leads = clean_leads(d["leads"], d["deals"])
    closed = leads.loc[leads["is_closed"], "seller_id"]
    items, orders = clean_items(d["items"], d["orders"], d["products"], d["translation"], closed)
    leads = add_sales_columns(leads, items, orders)
    OUT.mkdir(parents=True, exist_ok=True)
    for name, df in [("leads_clean", leads), ("order_items_clean", items)]:
        df.to_parquet(OUT / f"{name}.parquet", index=False)
        df.to_csv(OUT / f"{name}.csv", index=False)
        print(f"{name}: {len(df):,} rows")

if __name__ == "__main__":
    main()