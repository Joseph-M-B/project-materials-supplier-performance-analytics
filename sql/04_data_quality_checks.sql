--duplicate business codes check
SELECT 'materials' AS table_name, material_code AS business_code, COUNT(*) AS occurrences
FROM materials
GROUP BY material_code
HAVING COUNT(*) > 1

UNION ALL

SELECT 'projects', project_code, COUNT(*)
FROM projects
GROUP BY project_code
HAVING COUNT(*) > 1

UNION ALL

SELECT 'purchase_orders', po_number, COUNT(*)
FROM purchase_orders
GROUP BY po_number
HAVING COUNT(*) > 1

UNION ALL

SELECT 'purchase_order_items', po_item_code, COUNT(*)
FROM purchase_order_items
GROUP BY po_item_code
HAVING COUNT(*) > 1

UNION ALL

SELECT 'suppliers', supplier_code, COUNT(*)
FROM suppliers
GROUP BY supplier_code
HAVING COUNT(*) > 1

UNION ALL

SELECT 'sites', site_code, COUNT(*)
FROM sites
GROUP BY site_code
HAVING COUNT(*) > 1

UNION ALL

SELECT 'warehouses', warehouse_code, COUNT(*)
FROM warehouses
GROUP BY warehouse_code
HAVING COUNT(*) > 1

UNION ALL

SELECT 'work_packages', work_package_code, COUNT(*)
FROM work_packages
GROUP BY work_package_code
HAVING COUNT(*) > 1

UNION ALL

SELECT 'goods_receipts', grn_code, COUNT(*)
FROM goods_receipts
GROUP BY grn_code
HAVING COUNT(*) > 1

UNION ALL

SELECT 'project_material_issues', issue_code, COUNT(*)
FROM project_material_issues
GROUP BY issue_code
HAVING COUNT(*) > 1

UNION ALL

SELECT 'project_material_plan', plan_code, COUNT(*)
FROM project_material_plan
GROUP BY plan_code
HAVING COUNT(*) > 1

UNION ALL

SELECT 'stock_movements', movement_code, COUNT(*)
FROM stock_movements
GROUP BY movement_code
HAVING COUNT(*) > 1

ORDER BY table_name, business_code;


--missing values checks
SELECT 'materials' AS table_name, 'material_code' AS column_name, COUNT(*) AS missing_count
FROM materials WHERE material_code IS NULL

UNION ALL

SELECT 'materials', 'material_name', COUNT(*)
FROM materials WHERE material_name IS NULL

UNION ALL

SELECT 'projects', 'project_code', COUNT(*)
FROM projects WHERE project_code IS NULL

UNION ALL

SELECT 'projects', 'project_name', COUNT(*)
FROM projects WHERE project_name IS NULL

UNION ALL

SELECT 'purchase_orders', 'po_number', COUNT(*)
FROM purchase_orders WHERE po_number IS NULL

UNION ALL

SELECT 'purchase_orders', 'po_date', COUNT(*)
FROM purchase_orders WHERE po_date IS NULL

UNION ALL

SELECT 'purchase_order_items', 'ordered_qty', COUNT(*)
FROM purchase_order_items WHERE ordered_qty IS NULL

UNION ALL

SELECT 'suppliers', 'supplier_code', COUNT(*)
FROM suppliers WHERE supplier_code IS NULL

UNION ALL

SELECT 'suppliers', 'supplier_name', COUNT(*)
FROM suppliers WHERE supplier_name IS NULL

UNION ALL

SELECT 'sites', 'site_code', COUNT(*)
FROM sites WHERE site_code IS NULL

UNION ALL

SELECT 'warehouses', 'warehouse_code', COUNT(*)
FROM warehouses WHERE warehouse_code IS NULL

UNION ALL

SELECT 'work_packages', 'work_package_code', COUNT(*)
FROM work_packages WHERE work_package_code IS null

ORDER BY table_name, column_name;


--invalid quantities check
SELECT
    'purchase_order_items' AS table_name,
    po_item_id AS record_id,
    'Negative ordered quantity' AS issue,
    ordered_qty AS quantity
FROM purchase_order_items
WHERE ordered_qty < 0

UNION ALL

SELECT
    'purchase_order_items',
    po_item_id,
    'Negative received quantity',
    received_qty
FROM purchase_order_items
WHERE received_qty < 0

UNION ALL

SELECT
    'purchase_order_items',
    po_item_id,
    'Received quantity exceeds ordered quantity',
    received_qty
FROM purchase_order_items
WHERE received_qty > ordered_qty

UNION ALL

SELECT
    'goods_receipts',
    grn_id,
    'Negative received quantity',
    received_qty
FROM goods_receipts
WHERE received_qty < 0

UNION ALL

SELECT
    'project_material_issues',
    issue_id,
    'Negative issued quantity',
    issued_qty
FROM project_material_issues
WHERE issued_qty < 0

UNION ALL

SELECT
    'project_material_plan',
    plan_id,
    'Negative planned quantity',
    planned_qty
FROM project_material_plan
WHERE planned_qty < 0

UNION ALL

SELECT
    'stock_movements',
    movement_id,
    'Negative quantity received into stock',
    quantity_in
FROM stock_movements
WHERE quantity_in < 0

UNION ALL

SELECT
    'stock_movements',
    movement_id,
    'Negative quantity issued from stock',
    quantity_out
FROM stock_movements
WHERE quantity_out < 0

ORDER BY table_name, record_id;


--purchase order financial calculations check
SELECT
    po_item_id,
    po_item_code,
    ordered_qty,
    unit_price,
    line_amount,
    line_value,
    ROUND(ordered_qty * unit_price, 2) AS expected_amount,
    ROUND(line_amount - (ordered_qty * unit_price), 2) AS amount_difference,
    ROUND(line_value - (ordered_qty * unit_price), 2) AS value_difference
FROM purchase_order_items
WHERE
    (
        line_amount IS NOT NULL
        AND ABS(line_amount - (ordered_qty * unit_price)) > 0.01
    )
    OR
    (
        line_value IS NOT NULL
        AND ABS(line_value - (ordered_qty * unit_price)) > 0.01
    )
ORDER BY po_item_id;


--purchase orders for invalid supplier and project references check
SELECT
    po.po_id,
    po.po_number,
    po.supplier_id,
    po.supplier_code,
    po.project_id,
    po.project_code,
    CASE
        WHEN po.supplier_id IS NOT NULL
             AND s.supplier_id IS NULL
            THEN 'Invalid supplier_id'
        WHEN po.project_id IS NOT NULL
             AND p.project_id IS NULL
            THEN 'Invalid project_id'
    END AS issue
FROM purchase_orders po
LEFT JOIN suppliers s
    ON po.supplier_id = s.supplier_id
LEFT JOIN projects p
    ON po.project_id = p.project_id
WHERE
    (po.supplier_id IS NOT NULL AND s.supplier_id IS NULL)
    OR
    (po.project_id IS NOT NULL AND p.project_id IS NULL)
ORDER BY po.po_id;


--consistency of purchase order dates checks
SELECT
    po_id,
    po_number,
    po_date,
    promised_delivery_date,
    actual_delivery_date,
    CASE
        WHEN actual_delivery_date < po_date
            THEN 'Actual delivery before order date'
        WHEN actual_delivery_date > CURRENT_DATE
            THEN 'Future actual delivery date'
    END AS issue
FROM purchase_orders
WHERE
    actual_delivery_date < po_date
    OR actual_delivery_date > CURRENT_DATE
ORDER BY actual_delivery_date, po_id;

--Supplier Delivery Performance Audit.
SELECT
    po_id,
    po_number,
    supplier_code,
    promised_delivery_date,
    actual_delivery_date,
    delivery_delay_days,
    is_late,
    delivery_status,
    CASE
        WHEN actual_delivery_date IS NOT NULL
             AND delivery_delay_days IS DISTINCT FROM
                 GREATEST(
                     actual_delivery_date - promised_delivery_date,
                     0
                 )
            THEN 'Delay days do not match dates'

        WHEN actual_delivery_date IS NOT NULL
             AND is_late IS DISTINCT FROM
                 (actual_delivery_date > promised_delivery_date)
            THEN 'Late flag does not match dates'

        WHEN actual_delivery_date IS NOT NULL
             AND delivery_status IS DISTINCT FROM
                 CASE
                     WHEN actual_delivery_date > promised_delivery_date
                         THEN 'Late'
                     ELSE 'On Time'
                 END
            THEN 'Delivery status does not match dates'

        WHEN actual_delivery_date IS NULL
             AND delivery_status IS DISTINCT FROM 'Pending'
            THEN 'Missing actual date but status is not Pending'
    END AS audit_issue
FROM purchase_orders
WHERE
    (
        actual_delivery_date IS NOT NULL
        AND delivery_delay_days IS DISTINCT FROM
            GREATEST(
                actual_delivery_date - promised_delivery_date,
                0
            )
    )
    OR
    (
        actual_delivery_date IS NOT NULL
        AND is_late IS DISTINCT FROM
            (actual_delivery_date > promised_delivery_date)
    )
    OR
    (
        actual_delivery_date IS NOT NULL
        AND delivery_status IS DISTINCT FROM
            CASE
                WHEN actual_delivery_date > promised_delivery_date
                    THEN 'Late'
                ELSE 'On Time'
            END
    )
    OR
    (
        actual_delivery_date IS NULL
        AND delivery_status IS DISTINCT FROM 'Pending'
    )
ORDER BY po_id;


--orphaned material references check
SELECT
    poi.po_item_id,
    poi.po_item_code,
    poi.po_id,
    poi.material_id,
    poi.material_code
FROM purchase_order_items poi
LEFT JOIN materials m
    ON poi.material_id = m.material_id
WHERE
    poi.material_id IS NOT NULL
    AND m.material_id IS NULL

    
--goods receipts against purchase order items check
SELECT
    gr.grn_id,
    gr.grn_code,
    gr.po_item_id,
    gr.po_item_code,
    gr.receipt_date,
    gr.received_qty
FROM goods_receipts gr
LEFT JOIN purchase_order_items poi
    ON gr.po_item_id = poi.po_item_id
WHERE
    gr.po_item_id IS NOT NULL
    AND poi.po_item_id IS NULL
ORDER BY gr.grn_id;


--goods receipt quantities against purchase order items checks
SELECT
    poi.po_item_id,
    poi.po_item_code,
    poi.ordered_qty,
    poi.received_qty AS item_received_qty,
    COALESCE(SUM(gr.received_qty), 0) AS total_goods_receipt_qty,
    COALESCE(SUM(gr.received_qty), 0) - poi.ordered_qty
        AS quantity_over_ordered
FROM purchase_order_items poi
LEFT JOIN goods_receipts gr
    ON poi.po_item_id = gr.po_item_id
GROUP BY
    poi.po_item_id,
    poi.po_item_code,
    poi.ordered_qty,
    poi.received_qty
HAVING
    COALESCE(SUM(gr.received_qty), 0) > poi.ordered_qty
ORDER BY poi.po_item_id;


--project material issues against valid work packages check
SELECT
    i.issue_id,
    i.issue_code,
    i.work_package_id,
    i.work_package_code,
    i.material_id,
    i.material_code,
    i.issued_qty,
    i.issue_date
FROM project_material_issues i
LEFT JOIN work_packages wp
    ON i.work_package_id = wp.work_package_id
WHERE
    i.work_package_id IS NOT NULL
    AND wp.work_package_id IS NULL
ORDER BY i.issue_id;


--project material plan references check
SELECT
    mp.plan_id,
    mp.plan_code,
    mp.project_id,
    mp.project_code,
    mp.material_id,
    mp.material_code,
    CASE
        WHEN mp.project_id IS NOT NULL
             AND p.project_id IS NULL
            THEN 'Invalid project_id'
        WHEN mp.material_id IS NOT NULL
             AND m.material_id IS NULL
            THEN 'Invalid material_id'
    END AS issue
FROM project_material_plan mp
LEFT JOIN projects p
    ON mp.project_id = p.project_id
LEFT JOIN materials m
    ON mp.material_id = m.material_id
WHERE
    (mp.project_id IS NOT NULL AND p.project_id IS NULL)
    OR
    (mp.material_id IS NOT NULL AND m.material_id IS NULL)
ORDER BY mp.plan_id;


--stock movement references check
SELECT
    sm.movement_id,
    sm.movement_code,
    sm.material_id,
    sm.material_code,
    sm.warehouse_id,
    sm.warehouse_code,
    CASE
        WHEN sm.material_id IS NOT NULL
             AND m.material_id IS NULL
            THEN 'Invalid material_id'
        WHEN sm.warehouse_id IS NOT NULL
             AND w.warehouse_id IS NULL
            THEN 'Invalid warehouse_id'
    END AS issue
FROM stock_movements sm
LEFT JOIN materials m
    ON sm.material_id = m.material_id
LEFT JOIN warehouses w
    ON sm.warehouse_id = w.warehouse_id
WHERE
    (sm.material_id IS NOT NULL AND m.material_id IS NULL)
    OR
    (sm.warehouse_id IS NOT NULL AND w.warehouse_id IS NULL)
ORDER BY sm.movement_id;


--warehouse-to-site references check
SELECT
    w.warehouse_id,
    w.warehouse_code,
    w.warehouse_name,
    w.site_id,
    w.site_code
FROM warehouses w
LEFT JOIN sites s
    ON w.site_id = s.site_id
WHERE
    w.site_id IS NOT NULL
    AND s.site_id IS NULL
ORDER BY w.warehouse_id;


--site-to-project references check
SELECT
    s.site_id,
    s.site_code,
    s.site_name,
    s.project_id,
    s.project_code
FROM sites s
LEFT JOIN projects p
    ON s.project_id = p.project_id
WHERE
    s.project_id IS NOT NULL
    AND p.project_id IS NULL
ORDER BY s.site_id;


--work package dates check
SELECT
    work_package_id,
    work_package_code,
    work_package_name,
    planned_start_date,
    planned_end_date
FROM work_packages
WHERE
    planned_start_date IS NOT NULL
    AND planned_end_date IS NOT NULL
    AND planned_end_date < planned_start_date
ORDER BY work_package_id;


--project dates check
SELECT
    project_id,
    project_code,
    project_name,
    start_date,
    planned_end_date,
    status
FROM projects
WHERE
    start_date IS NOT NULL
    AND planned_end_date IS NOT NULL
    AND planned_end_date < start_date
ORDER BY project_id;


--missing or invalid material costs check
SELECT
    material_id,
    material_code,
    material_name,
    standard_cost,
    CASE
        WHEN standard_cost IS NULL THEN 'Missing standard cost'
        WHEN standard_cost < 0 THEN 'Negative standard cost'
    END AS issue
FROM materials
WHERE
    standard_cost IS NULL
    OR standard_cost < 0
ORDER BY material_id;


--material reorder levels check
SELECT
    material_id,
    material_code,
    material_name,
    reorder_level,
    CASE
        WHEN reorder_level IS NULL THEN 'Missing reorder level'
        WHEN reorder_level < 0 THEN 'Negative reorder level'
    END AS issue
FROM materials
WHERE
    reorder_level IS NULL
    OR reorder_level < 0
ORDER BY material_id;


--supplier reliability scores check
SELECT
    supplier_id,
    supplier_code,
    supplier_name,
    reliability_score,
    CASE
        WHEN reliability_score IS NULL THEN 'Missing reliability score'
        WHEN reliability_score < 0 OR reliability_score > 100
            THEN 'Reliability score outside 0–100'
    END AS issue
FROM suppliers
WHERE
    reliability_score IS NULL
    OR reliability_score < 0
    OR reliability_score > 100
ORDER BY supplier_id;
