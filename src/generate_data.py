import os
import random
from datetime import date, timedelta

import pandas as pd
from faker import Faker

fake = Faker()
random.seed(42)
Faker.seed(42)

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RAW_DIR = os.path.join(BASE_DIR, "data", "raw")
os.makedirs(RAW_DIR, exist_ok=True)

START_DATE = date(2026, 1, 1)
END_DATE = date(2026, 12, 8)

suppliers = [
    ("SUP-001", "NigerDelta Steel Supply Ltd", "Nigeria", "Net 30", 82.50),
    ("SUP-002", "Gulf Pipeline Materials Ltd", "Nigeria", "Net 45", 68.20),
    ("SUP-003", "Lagos Industrial Valves Ltd", "Nigeria", "Net 30", 91.40),
    ("SUP-004", "Port Harcourt Fasteners Ltd", "Nigeria", "Net 15", 74.80),
    ("SUP-005", "Akwa Ibom Construction Supplies", "Nigeria", "Net 30", 79.60),
]

materials = [
    ("MAT-001", "Carbon Steel Pipe 6 inch", "Piping", "Metre", 50, 45000),
    ("MAT-002", "Carbon Steel Pipe 10 inch", "Piping", "Metre", 30, 78000),
    ("MAT-003", "Pipe Elbow 6 inch", "Piping Fittings", "Piece", 40, 12500),
    ("MAT-004", "Pipe Flange 10 inch", "Piping Fittings", "Piece", 25, 32000),
    ("MAT-005", "Gate Valve 6 inch", "Valves", "Piece", 10, 145000),
    ("MAT-006", "Welding Electrode E7018", "Consumables", "Packet", 100, 8500),
    ("MAT-007", "Structural Steel Beam", "Structural", "Metre", 40, 92000),
    ("MAT-008", "Hydraulic Oil ISO VG 46", "Lubricants", "Litre", 200, 3200),
    ("MAT-009", "Diesel Fuel", "Fuel", "Litre", 5000, 1150),
    ("MAT-010", "Bearing 6205", "Spares", "Piece", 30, 14500),
]

projects = [
    ("PRJ-001", "ASASA Well Revitalization Project", "Oil and Gas", "2026-01-15", "2026-12-31", "Active"),
    ("PRJ-002", "ETIM Platform Crane Installation", "Oil and Gas", "2026-03-01", "2026-11-30", "Active"),
    ("PRJ-003", "Field Maintenance Services", "Maintenance", "2026-01-01", "2026-12-31", "Active"),
    ("PRJ-004", "Uyo Road Construction Package", "Construction", "2026-02-01", "2026-12-15", "Active"),
    ("PRJ-005", "Equipment Overhaul Programme", "Maintenance", "2026-04-01", "2026-12-31", "Active"),
]

sites = [
    ("SITE-001", "ASASA Well Site", "Niger Delta", "PRJ-001"),
    ("SITE-002", "ETIM Platform", "Offshore", "PRJ-002"),
    ("SITE-003", "Field Maintenance Base", "Port Harcourt", "PRJ-003"),
    ("SITE-004", "Uyo Road Project Site", "Uyo", "PRJ-004"),
    ("SITE-005", "Central Equipment Workshop", "Uyo", "PRJ-005"),
]

warehouses = [
    ("WH-001", "ASASA Site Store", "SITE-001"),
    ("WH-002", "ETIM Platform Store", "SITE-002"),
    ("WH-003", "Maintenance Base Store", "SITE-003"),
    ("WH-004", "Uyo Road Store", "SITE-004"),
    ("WH-005", "Central Workshop Store", "SITE-005"),
]

work_packages = [
    ("WP-001", "PRJ-001", "Piping Spool Installation", "2026-05-01", "2026-10-31"),
    ("WP-002", "PRJ-002", "Crane Foundation and Installation", "2026-06-01", "2026-11-15"),
    ("WP-003", "PRJ-003", "Preventive Maintenance Campaign", "2026-01-15", "2026-12-31"),
    ("WP-004", "PRJ-004", "Road Base and Asphalt Works", "2026-03-15", "2026-11-30"),
    ("WP-005", "PRJ-005", "Excavator and Crane Overhaul", "2026-05-15", "2026-12-15"),
]


def random_date(start, end):
    return start + timedelta(days=random.randint(0, (end - start).days))


def save_csv(filename, rows, columns):
    df = pd.DataFrame(rows, columns=columns)
    path = os.path.join(RAW_DIR, filename)
    df.to_csv(path, index=False, encoding="utf-8")
    print(f"Created {filename}: {len(df)} rows")


supplier_rows = [
    [code, name, country, terms, score]
    for code, name, country, terms, score in suppliers
]

save_csv(
    "suppliers.csv",
    supplier_rows,
    [
        "supplier_code",
        "supplier_name",
        "country",
        "payment_terms",
        "reliability_score"
    ]
)

material_rows = [
    [code, name, category, uom, reorder, cost]
    for code, name, category, uom, reorder, cost in materials
]

save_csv(
    "materials.csv",
    material_rows,
    [
        "material_code",
        "material_name",
        "material_category",
        "unit_of_measure",
        "reorder_level",
        "standard_cost"
    ]
)

project_rows = [
    [code, name, project_type, start, end, status]
    for code, name, project_type, start, end, status in projects
]

save_csv(
    "projects.csv",
    project_rows,
    [
        "project_code",
        "project_name",
        "project_type",
        "start_date",
        "planned_end_date",
        "status"
    ]
)

site_rows = [
    [code, name, location, project_code]
    for code, name, location, project_code in sites
]

save_csv(
    "sites.csv",
    site_rows,
    [
        "site_code",
        "site_name",
        "location",
        "project_code"
    ]
)

warehouse_rows = [
    [code, name, site_code]
    for code, name, site_code in warehouses
]

save_csv(
    "warehouses.csv",
    warehouse_rows,
    [
        "warehouse_code",
        "warehouse_name",
        "site_code"
    ]
)

work_package_rows = [
    [code, project_code, name, start, end]
    for code, project_code, name, start, end in work_packages
]

save_csv(
    "work_packages.csv",
    work_package_rows,
    [
        "work_package_code",
        "project_code",
        "work_package_name",
        "planned_start_date",
        "planned_end_date"
    ]
)

po_rows = []
po_item_rows = []
grn_rows = []
stock_rows = []
issue_rows = []
plan_rows = []

po_counter = 1
po_item_counter = 1
grn_counter = 1
movement_counter = 1
issue_counter = 1
plan_counter = 1

for project_code, _, _, _, _, _ in projects:
    for _ in range(40):
        po_number = f"PO-{po_counter:05d}"
        po_counter += 1

        supplier_code = random.choice(suppliers)[0]
        po_date = random_date(START_DATE, END_DATE - timedelta(days=30))
        promised_date = po_date + timedelta(days=random.randint(7, 45))

        delivery_chance = random.random()

        if delivery_chance < 0.30:
            actual_date = promised_date + timedelta(days=random.randint(3, 30))
        elif delivery_chance < 0.85:
            actual_date = promised_date
        else:
            actual_date = None

        if actual_date:
            po_status = "Received"
        else:
            po_status = "Open"

        po_rows.append([
            po_number,
            supplier_code,
            project_code,
            po_date.isoformat(),
            promised_date.isoformat(),
            actual_date.isoformat() if actual_date else "",
            po_status,
            "NGN"
        ])

        for _ in range(random.randint(1, 4)):
            material = random.choice(materials)
            material_code = material[0]
            unit_price = material[5]
            ordered_qty = random.choice([5, 10, 20, 25, 40, 50, 100, 200])

            if actual_date:
                if random.random() > 0.15:
                    received_qty = ordered_qty
                else:
                    received_qty = round(
                        ordered_qty * random.uniform(0.5, 0.9), 2
                    )
            else:
                received_qty = 0

            line_amount = round(ordered_qty * unit_price, 2)

            po_item_rows.append([
                f"POI-{po_item_counter:06d}",
                po_number,
                material_code,
                ordered_qty,
                received_qty,
                unit_price,
                line_amount
            ])

            if received_qty > 0:
                receipt_date = actual_date + timedelta(days=random.randint(0, 2))
                warehouse_code = random.choice(warehouses)[0]

                grn_rows.append([
                    f"GRN-{grn_counter:06d}",
                    f"POI-{po_item_counter:06d}",
                    receipt_date.isoformat(),
                    received_qty,
                    warehouse_code,
                    random.choice([
                        "Accepted",
                        "Accepted",
                        "Accepted",
                        "Rejected"
                    ])
                ])
                grn_counter += 1

                stock_rows.append([
                    f"MOV-{movement_counter:06d}",
                    material_code,
                    warehouse_code,
                    receipt_date.isoformat(),
                    "RECEIPT",
                    received_qty,
                    0,
                    po_number
                ])
                movement_counter += 1

            if random.random() < 0.65:
                issued_qty = round(
                    ordered_qty * random.uniform(0.2, 1.1), 2
                )

                matching_packages = [
                    wp for wp in work_packages
                    if wp[1] == project_code
                ]

                work_package_code = random.choice(matching_packages)[0]

                issue_rows.append([
                    f"ISS-{issue_counter:06d}",
                    work_package_code,
                    material_code,
                    random_date(po_date, END_DATE).isoformat(),
                    issued_qty,
                    random.choice([
                        "Piping Spool",
                        "Crane Installation",
                        "Equipment Maintenance",
                        "Road Works",
                        "Workshop Overhaul"
                    ]),
                    fake.name()
                ])
                issue_counter += 1

            if random.random() < 0.50:
                plan_rows.append([
                    f"PLAN-{plan_counter:06d}",
                    project_code,
                    material_code,
                    ordered_qty,
                    random_date(po_date, END_DATE).isoformat()
                ])
                plan_counter += 1

            po_item_counter += 1

save_csv(
    "purchase_orders.csv",
    po_rows,
    [
        "po_number",
        "supplier_code",
        "project_code",
        "po_date",
        "promised_delivery_date",
        "actual_delivery_date",
        "po_status",
        "currency"
    ]
)

save_csv(
    "purchase_order_items.csv",
    po_item_rows,
    [
        "po_item_code",
        "po_number",
        "material_code",
        "ordered_qty",
        "received_qty",
        "unit_price",
        "line_amount"
    ]
)

save_csv(
    "goods_receipts.csv",
    grn_rows,
    [
        "grn_code",
        "po_item_code",
        "receipt_date",
        "received_qty",
        "warehouse_code",
        "quality_status"
    ]
)

save_csv(
    "stock_movements.csv",
    stock_rows,
    [
        "movement_code",
        "material_code",
        "warehouse_code",
        "movement_date",
        "movement_type",
        "quantity_in",
        "quantity_out",
        "reference_document"
    ]
)

save_csv(
    "project_material_issues.csv",
    issue_rows,
    [
        "issue_code",
        "work_package_code",
        "material_code",
        "issue_date",
        "issued_qty",
        "issued_to",
        "issued_by"
    ]
)

save_csv(
    "project_material_plan.csv",
    plan_rows,
    [
        "plan_code",
        "project_code",
        "material_code",
        "planned_qty",
        "planned_issue_date"
    ]
)

print("Raw data generation complete.")