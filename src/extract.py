import pandas as pd

from src.config import RAW_DIR

TABLES = [
    "suppliers",
    "materials",
    "projects",
    "sites",
    "warehouses",
    "work_packages",
    "purchase_orders",
    "purchase_order_items",
    "goods_receipts",
    "stock_movements",
    "project_material_issues",
    "project_material_plan",
]


def extract_all():
    data = {}
    for table in TABLES:
        path = RAW_DIR / f"{table}.csv"
        data[table] = pd.read_csv(path)
        print(f"Extracted {len(data[table]):>4} rows from {table}.csv")
    return data


if __name__ == "__main__":
    extract_all()