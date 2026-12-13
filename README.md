# Project Materials & Supplier Performance Analytics

An end-to-end analytics project for project materials and supplier performance. It uses synthetic procurement, warehouse, and project data. Python handles the ETL, PostgreSQL stores the data, SQL answers the business questions, and Power BI presents the results.

The data model reflects materials coordination, SAP MM-style procurement, and construction/maintenance project workflows.

## Business Questions

- Which suppliers deliver on time, and which ones are consistently late?
- How much is spent per supplier and per material?
- How closely do received quantities match ordered quantities?
- How long do purchase orders take from order date to delivery?
- Which projects issue more or less material than planned?
- What is the stock balance by material and warehouse?

## Tech Stack

- Python (pandas, SQLAlchemy, psycopg2)
- PostgreSQL
- SQL
- Power BI

## Project Structure

```text
Project-Materials-Analytics/
├── data/
│   ├── raw/             # Generated source CSVs (not committed)
│   ├── processed/       # Cleaned CSVs (not committed)
│   └── rejected/        # Rows that failed validation (not committed)
├── src/
│   ├── config.py            # Paths and database settings
│   ├── generate_data.py     # Creates synthetic raw data
│   ├── enrich_raw_data.py   # Adds issue movements and data-quality problems
│   ├── extract.py           # Reads raw CSVs
│   ├── validate.py          # Data-quality checks and rejected rows
│   ├── transform.py         # Cleans and prepares tables
│   ├── load.py              # Loads tables into PostgreSQL
│   └── run_etl.py           # Runs the full pipeline
├── sql/
│   ├── 01_create_tables.sql
│   ├── 02_insert_values_into_tables.sql
│   └── 03_analytics.sql
├── powerbi/
├── notebooks/
├── .env.example
├── requirements.txt
└── README.md
```

## Data Model

The database has 12 tables:

- Master data: `suppliers`, `materials`, `projects`, `sites`, `warehouses`, `work_packages`
- Procurement: `purchase_orders`, `purchase_order_items`, `goods_receipts`
- Inventory: `stock_movements`
- Project usage: `project_material_issues`, `project_material_plan`

## Data Quality Checks

The raw data includes deliberate errors so the validation step has real work to do. The pipeline rejects and logs:

- Duplicate PO numbers
- Missing promised delivery dates
- Actual delivery dates before the PO date
- Negative ordered quantities
- Unknown material codes
- PO items whose parent PO was rejected
- Goods receipts linked to removed PO items
- Receipt stock movements tied to rejected POs

Rejected rows are written to `data/rejected/` for review.

### ETL Results

| Table | Raw rows | Clean rows |
|---|---:|---:|
| purchase_orders | 203 | 192 |
| purchase_order_items | 509 | 488 |
| goods_receipts | 441 | 420 |
| stock_movements | 775 | 754 |

## SQL Analytics

`sql/03_analytics.sql` contains queries for:

- Supplier spend, PO count, on-time delivery rate, and lead time
- PO cycle time, late POs, and open POs
- Material spend, spend share, and cumulative spend
- Receipt accuracy and over/under-receipts
- Project planned versus issued material variance
- Stock movement summaries by material, warehouse, and movement type
- Reconciliation checks (total spend of 1,368,645,000 ties out across supplier, material, and PO views)

## Power BI

The dashboard connects to PostgreSQL in Import mode and uses a star-schema model with supplier, material, project, warehouse, PO, and date dimensions. Core measures include total spend, on-time delivery %, receipt accuracy %, inventory balance, and project material variance.

## How to Run

1. Create a virtual environment and install dependencies:

   ```powershell
   python -m venv venv
   venv\Scripts\activate
   pip install -r requirements.txt
   ```

2. Copy `.env.example` to `.env` and fill in your PostgreSQL settings.

3. Create the database tables by running `sql/01_create_tables.sql` in PostgreSQL.

4. Generate the raw data:

   ```powershell
   python -m src.generate_data
   python -m src.enrich_raw_data
   ```

5. Run the ETL pipeline:

   ```powershell
   python -m src.run_etl
   ```

6. Run `sql/03_analytics.sql` to produce the analysis results.

## Notes

- All data is synthetic. No real company or supplier data is used.
- Generated CSVs, `.env`, and `venv/` are excluded from version control.