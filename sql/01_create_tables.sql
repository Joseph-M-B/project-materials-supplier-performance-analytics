select current_database();


CREATE USER materials_user WITH PASSWORD 'Identity4#';

GRANT CONNECT ON DATABASE materials_analytics TO materials_user;

GRANT USAGE ON SCHEMA public TO materials_user;

GRANT CREATE ON SCHEMA public TO materials_user;


-- Drop existing objects for a clean rebuild
DROP TABLE IF EXISTS project_material_issues CASCADE;
DROP TABLE IF EXISTS project_material_plan CASCADE;
DROP TABLE IF EXISTS stock_movements CASCADE;
DROP TABLE IF EXISTS goods_receipts CASCADE;
DROP TABLE IF EXISTS purchase_order_items CASCADE;
DROP TABLE IF EXISTS purchase_orders CASCADE;
DROP TABLE IF EXISTS work_packages CASCADE;
DROP TABLE IF EXISTS warehouses CASCADE;
DROP TABLE IF EXISTS sites CASCADE;
DROP TABLE IF EXISTS projects CASCADE;
DROP TABLE IF EXISTS materials CASCADE;
DROP TABLE IF EXISTS suppliers CASCADE;

CREATE TABLE suppliers (
    supplier_id SERIAL PRIMARY KEY,
    supplier_code VARCHAR(30) UNIQUE NOT NULL,
    supplier_name VARCHAR(150) NOT NULL,
    country VARCHAR(60),
    payment_terms VARCHAR(50),
    reliability_score NUMERIC(5,2),
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE materials (
    material_id SERIAL PRIMARY KEY,
    material_code VARCHAR(30) UNIQUE NOT NULL,
    material_name VARCHAR(150) NOT NULL,
    material_category VARCHAR(80),
    unit_of_measure VARCHAR(20),
    reorder_level NUMERIC(14,2),
    standard_cost NUMERIC(14,2),
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE projects (
    project_id SERIAL PRIMARY KEY,
    project_code VARCHAR(30) UNIQUE NOT NULL,
    project_name VARCHAR(150) NOT NULL,
    project_type VARCHAR(80),
    start_date DATE,
    planned_end_date DATE,
    status VARCHAR(30),
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE sites (
    site_id SERIAL PRIMARY KEY,
    site_code VARCHAR(30) UNIQUE NOT NULL,
    site_name VARCHAR(120),
    location VARCHAR(120),
    project_id INT REFERENCES projects(project_id),
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE warehouses (
    warehouse_id SERIAL PRIMARY KEY,
    warehouse_code VARCHAR(30) UNIQUE NOT NULL,
    warehouse_name VARCHAR(120),
    site_id INT REFERENCES sites(site_id),
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE purchase_orders (
    po_id SERIAL PRIMARY KEY,
    po_number VARCHAR(30) UNIQUE NOT NULL,
    supplier_id INT REFERENCES suppliers(supplier_id),
    project_id INT REFERENCES projects(project_id),
    po_date DATE NOT NULL,
    promised_delivery_date DATE,
    actual_delivery_date DATE,
    po_status VARCHAR(30),
    currency VARCHAR(5) DEFAULT 'NGN',
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE purchase_order_items (
    po_item_id SERIAL PRIMARY KEY,
    po_id INT REFERENCES purchase_orders(po_id),
    material_id INT REFERENCES materials(material_id),
    ordered_qty NUMERIC(14,2) NOT NULL,
    received_qty NUMERIC(14,2) DEFAULT 0,
    unit_price NUMERIC(14,2),
    line_amount NUMERIC(16,2),
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE goods_receipts (
    grn_id SERIAL PRIMARY KEY,
    po_item_id INT REFERENCES purchase_order_items(po_item_id),
    receipt_date DATE,
    received_qty NUMERIC(14,2),
    warehouse_id INT REFERENCES warehouses(warehouse_id),
    quality_status VARCHAR(30),
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE stock_movements (
    movement_id SERIAL PRIMARY KEY,
    material_id INT REFERENCES materials(material_id),
    warehouse_id INT REFERENCES warehouses(warehouse_id),
    movement_date DATE,
    movement_type VARCHAR(30),
    quantity_in NUMERIC(14,2),
    quantity_out NUMERIC(14,2),
    reference_document VARCHAR(50),
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE work_packages (
    work_package_id SERIAL PRIMARY KEY,
    project_id INT REFERENCES projects(project_id),
    work_package_code VARCHAR(30) UNIQUE NOT NULL,
    work_package_name VARCHAR(150),
    planned_start_date DATE,
    planned_end_date DATE,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE project_material_plan (
    plan_id SERIAL PRIMARY KEY,
    project_id INT REFERENCES projects(project_id),
    material_id INT REFERENCES materials(material_id),
    planned_qty NUMERIC(14,2),
    planned_issue_date DATE,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE project_material_issues (
    issue_id SERIAL PRIMARY KEY,
    work_package_id INT REFERENCES work_packages(work_package_id),
    material_id INT REFERENCES materials(material_id),
    issue_date DATE,
    issued_qty NUMERIC(14,2),
    issued_to VARCHAR(100),
    issued_by VARCHAR(100),
    created_at TIMESTAMP DEFAULT NOW()
);