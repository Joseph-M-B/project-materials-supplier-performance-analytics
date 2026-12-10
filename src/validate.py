import pandas as pd

from src.config import REJECTED_DIR


def _first_existing(columns, candidates):
    for name in candidates:
        if name in columns:
            return name
    return None


def validate_all(raw):
    clean = {name: df.copy() for name, df in raw.items()}
    rejected = {}
    checks = []

    # Purchase order checks
    po = clean["purchase_orders"]
    po_date_col = _first_existing(
        po.columns, ["po_date", "order_date", "created_date"]
    )

    duplicate_mask = po["po_number"].duplicated(keep="first")
    missing_promise_mask = po["promised_delivery_date"].isna()

    bad_date_mask = pd.Series(False, index=po.index)
    if po_date_col:
        po_dates = pd.to_datetime(po[po_date_col], errors="coerce")
        actual_dates = pd.to_datetime(
            po["actual_delivery_date"], errors="coerce"
        )
        bad_date_mask = actual_dates.notna() & (actual_dates < po_dates)

    invalid_po_mask = duplicate_mask | missing_promise_mask | bad_date_mask

    checks.extend(
        [
            ("Duplicate PO numbers", int(duplicate_mask.sum())),
            ("Missing promised delivery dates", int(missing_promise_mask.sum())),
            ("Actual delivery before PO date", int(bad_date_mask.sum())),
            ("Purchase orders rejected", int(invalid_po_mask.sum())),
        ]
    )

    rejected["purchase_orders"] = po[invalid_po_mask].copy()
    clean["purchase_orders"] = po[~invalid_po_mask].copy()

    # Purchase order item checks
    items = clean["purchase_order_items"]
    negative_qty_mask = items["ordered_qty"] < 0
    unknown_material_mask = ~items["material_code"].isin(
        clean["materials"]["material_code"]
    )
    invalid_item_mask = negative_qty_mask | unknown_material_mask

    checks.extend(
        [
            ("Negative ordered quantities", int(negative_qty_mask.sum())),
            ("Unknown material codes", int(unknown_material_mask.sum())),
            ("Purchase order items rejected", int(invalid_item_mask.sum())),
        ]
    )

    rejected["purchase_order_items"] = items[invalid_item_mask].copy()
    clean["purchase_order_items"] = items[~invalid_item_mask].copy()

    # Save rejected rows
    REJECTED_DIR.mkdir(parents=True, exist_ok=True)
    for table, df in rejected.items():
        if not df.empty:
            df.to_csv(REJECTED_DIR / f"{table}_rejected.csv", index=False)

    return clean, checks