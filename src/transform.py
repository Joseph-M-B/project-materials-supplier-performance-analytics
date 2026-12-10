import pandas as pd


def transform_all(clean):
    data = {name: df.copy() for name, df in clean.items()}

    # Standardise PO statuses
    po = data["purchase_orders"]
    po["po_status"] = po["po_status"].astype(str).str.strip().str.title()

    # Delivery timing
    po["promised_delivery_date"] = pd.to_datetime(
        po["promised_delivery_date"], errors="coerce"
    )
    po["actual_delivery_date"] = pd.to_datetime(
        po["actual_delivery_date"], errors="coerce"
    )

    po["delivery_delay_days"] = (
        po["actual_delivery_date"] - po["promised_delivery_date"]
    ).dt.days

    po["is_late"] = po["delivery_delay_days"].gt(0).fillna(False)

    po["delivery_status"] = "Pending"
    po.loc[po["is_late"], "delivery_status"] = "Late"
    po.loc[
        po["actual_delivery_date"].notna() & ~po["is_late"], "delivery_status"
    ] = "On Time"

    # Line values
    items = data["purchase_order_items"]
    price_col = next(
        (c for c in ["unit_price", "price", "po_price"] if c in items.columns),
        None,
    )
    if price_col:
        items["line_value"] = (
            items["ordered_qty"] * items[price_col].fillna(0)
        ).round(2)

    # Audit timestamp
    for df in data.values():
        df["etl_loaded_at"] = pd.Timestamp.now()

    return data