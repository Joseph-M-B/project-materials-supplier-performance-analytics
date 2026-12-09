import os

import pandas as pd

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RAW_DIR = os.path.join(BASE_DIR, "data", "raw")


def read(name):
    return pd.read_csv(os.path.join(RAW_DIR, name))


def write(df, name):
    df.to_csv(os.path.join(RAW_DIR, name), index=False, encoding="utf-8")


# 1. Add ISSUE movements so stock balances can go down
issues = read("project_material_issues.csv")
stock = read("stock_movements.csv")

if not (stock["movement_type"] == "ISSUE").any():
    start = len(stock) + 1
    issue_moves = pd.DataFrame({
        "movement_code": [f"MOV-{i:06d}" for i in range(start, start + len(issues))],
        "material_code": issues["material_code"],
        "warehouse_code": issues["work_package_code"].str.replace("WP-", "WH-"),
        "movement_date": issues["issue_date"],
        "movement_type": "ISSUE",
        "quantity_in": 0,
        "quantity_out": issues["issued_qty"],
        "reference_document": issues["issue_code"],
    })
    stock = pd.concat([stock, issue_moves], ignore_index=True)
    write(stock, "stock_movements.csv")
    print(f"Added {len(issue_moves)} ISSUE movements")
else:
    print("ISSUE movements already present - skipped")

# 2. Inject realistic data-quality problems
po = read("purchase_orders.csv")
poi = read("purchase_order_items.csv")

if po["po_number"].is_unique:
    dups = po.sample(3, random_state=1)
    po = pd.concat([po, dups], ignore_index=True)

    idx = po.sample(5, random_state=2).index
    po.loc[idx, "promised_delivery_date"] = pd.NA

    idx = po.sample(6, random_state=3).index
    po.loc[idx, "po_status"] = po.loc[idx, "po_status"].str.upper() + " "

    received = po[po["actual_delivery_date"].notna()]
    idx = received.sample(3, random_state=4).index
    bad_dates = pd.to_datetime(po.loc[idx, "po_date"]) - pd.Timedelta(days=5)
    po.loc[idx, "actual_delivery_date"] = bad_dates.dt.strftime("%Y-%m-%d")

    idx = poi.sample(3, random_state=5).index
    poi.loc[idx, "ordered_qty"] = -poi.loc[idx, "ordered_qty"]

    idx = poi.sample(2, random_state=6).index
    poi.loc[idx, "material_code"] = "MAT-999"

    write(po, "purchase_orders.csv")
    write(poi, "purchase_order_items.csv")
    print("Injected: 3 duplicate POs, 5 missing promised dates, 6 messy statuses,")
    print("          3 delivery dates before PO date, 3 negative quantities,")
    print("          2 unknown material codes")
else:
    print("Data-quality issues already injected - skipped")