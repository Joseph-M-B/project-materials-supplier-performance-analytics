CREATE INDEX idx_po_supplier ON purchase_orders(supplier_id);
CREATE INDEX idx_po_project ON purchase_orders(project_id);
CREATE INDEX idx_po_date ON purchase_orders(po_date);
CREATE INDEX idx_poi_po ON purchase_order_items(po_id);
CREATE INDEX idx_poi_material ON purchase_order_items(material_id);

CREATE INDEX idx_grn_po_item ON goods_receipts(po_item_id);
CREATE INDEX idx_stock_material ON stock_movements(material_id);
CREATE INDEX idx_stock_warehouse ON stock_movements(warehouse_id);
CREATE INDEX idx_stock_date ON stock_movements(movement_date);

CREATE INDEX idx_issue_work_package ON project_material_issues(work_package_id);
CREATE INDEX idx_issue_material ON project_material_issues(material_id);
CREATE INDEX idx_issue_date ON project_material_issues(issue_date);