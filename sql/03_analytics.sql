-- ============================================================
-- Day 4: Project Materials & Supplier Performance Analytics
-- ============================================================

-- ------------------------------------------------------------
-- 1. Supplier spend and PO count
-- ------------------------------------------------------------
SELECT
    s.supplier_code,
    s.supplier_name,
    COUNT(DISTINCT po.po_number) AS po_count,
    SUM(poi.ordered_qty * poi.unit_price) AS total_spend
FROM suppliers s
JOIN purchase_orders po
    ON po.supplier_code = s.supplier_code
JOIN purchase_order_items poi
    ON poi.po_number = po.po_number
GROUP BY s.supplier_code, s.supplier_name
ORDER BY total_spend DESC;

-- ------------------------------------------------------------
-- 2. Supplier on-time delivery and average lead time
-- ------------------------------------------------------------
SELECT
    s.supplier_code,
    s.supplier_name,
    COUNT(po.po_number) AS delivered_pos,
    COUNT(*) FILTER (
        WHERE po.actual_delivery_date <= po.promised_delivery_date
    ) AS on_time_pos,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE po.actual_delivery_date <= po.promised_delivery_date
        ) / NULLIF(COUNT(po.po_number), 0),
        2
    ) AS on_time_pct,
    ROUND(AVG(po.actual_delivery_date - po.po_date), 1) AS avg_lead_days
FROM suppliers s
JOIN purchase_orders po
    ON po.supplier_code = s.supplier_code
WHERE po.actual_delivery_date IS NOT NULL
GROUP BY s.supplier_code, s.supplier_name
ORDER BY on_time_pct DESC;

-- ------------------------------------------------------------
-- 3. PO cycle time ranking
-- ------------------------------------------------------------
SELECT
    po.po_number,
    s.supplier_name,
    po.po_date,
    po.promised_delivery_date,
    po.actual_delivery_date,
    po.actual_delivery_date - po.po_date AS cycle_days,
    po.actual_delivery_date - po.promised_delivery_date AS days_late
FROM purchase_orders po
JOIN suppliers s
    ON s.supplier_code = po.supplier_code
WHERE po.actual_delivery_date IS NOT NULL
ORDER BY cycle_days DESC;

-- ------------------------------------------------------------
-- 4. Late purchase orders
-- ------------------------------------------------------------
SELECT
    po.po_number,
    s.supplier_name,
    po.po_date,
    po.promised_delivery_date,
    po.actual_delivery_date,
    po.actual_delivery_date - po.promised_delivery_date AS days_late
FROM purchase_orders po
JOIN suppliers s
    ON s.supplier_code = po.supplier_code
WHERE po.actual_delivery_date > po.promised_delivery_date
ORDER BY days_late DESC;

-- ------------------------------------------------------------
-- 5. Open purchase orders
-- ------------------------------------------------------------
SELECT
    po.po_number,
    s.supplier_name,
    po.po_date,
    po.promised_delivery_date,
    po.po_status
FROM purchase_orders po
JOIN suppliers s
    ON s.supplier_code = po.supplier_code
WHERE po.actual_delivery_date IS NULL
ORDER BY po.promised_delivery_date;

-- ------------------------------------------------------------
-- 6. Material spend, share, and cumulative share
-- ------------------------------------------------------------
WITH material_spend AS (
    SELECT
        m.material_code,
        m.material_name,
        SUM(poi.ordered_qty * poi.unit_price) AS total_spend
    FROM materials m
    JOIN purchase_order_items poi
        ON poi.material_code = m.material_code
    GROUP BY m.material_code, m.material_name
)
SELECT
    material_code,
    material_name,
    total_spend,
    ROUND(100.0 * total_spend / SUM(total_spend) OVER (), 2)
        AS spend_share_pct,
    ROUND(
        100.0 * SUM(total_spend) OVER (
            ORDER BY total_spend DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) / SUM(total_spend) OVER (),
        2
    ) AS cumulative_spend_pct
FROM material_spend
ORDER BY total_spend DESC;

-- ------------------------------------------------------------
-- 7. Spend by material category
-- ------------------------------------------------------------
SELECT
    m.material_category,
    SUM(poi.ordered_qty * poi.unit_price) AS total_spend
FROM materials m
JOIN purchase_order_items poi
    on poi.material_code = m.material_code
GROUP BY m.material_category
ORDER BY total_spend DESC;

select * from materials;
select * from purchase_order_items;

-- ------------------------------------------------------------
-- 8. Receipt accuracy by PO item
-- ------------------------------------------------------------
WITH receipt_totals AS (
    SELECT
        po_item_code,
        SUM(received_qty) AS received_qty
    FROM goods_receipts
    GROUP BY po_item_code
)
SELECT
    poi.po_number,
    poi.po_item_code,
    m.material_name,
    poi.ordered_qty,
    COALESCE(rt.received_qty, 0) AS received_qty,
    COALESCE(rt.received_qty, 0) - poi.ordered_qty AS variance_qty,
    ROUND(
        100.0 * COALESCE(rt.received_qty, 0) / NULLIF(poi.ordered_qty, 0),
        2
    ) AS receipt_accuracy_pct
FROM purchase_order_items poi
JOIN materials m
    ON m.material_code = poi.material_code
LEFT JOIN receipt_totals rt
    ON rt.po_item_code = poi.po_item_code
ORDER BY variance_qty DESC;

-- ------------------------------------------------------------
-- 9. Over-receipts and under-receipts
-- ------------------------------------------------------------
WITH receipt_totals AS (
    SELECT
        po_item_code,
        SUM(received_qty) AS received_qty
    FROM goods_receipts
    GROUP BY po_item_code
)
SELECT
    poi.po_number,
    poi.po_item_code,
    m.material_name,
    poi.ordered_qty,
    COALESCE(rt.received_qty, 0) AS received_qty,
    COALESCE(rt.received_qty, 0) - poi.ordered_qty AS variance_qty,
    CASE
        WHEN COALESCE(rt.received_qty, 0) > poi.ordered_qty THEN 'Over-receipt'
        WHEN COALESCE(rt.received_qty, 0) < poi.ordered_qty THEN 'Under-receipt'
        ELSE 'Matched'
    END AS receipt_status
FROM purchase_order_items poi
JOIN materials m
    ON m.material_code = poi.material_code
LEFT JOIN receipt_totals rt
    ON rt.po_item_code = poi.po_item_code
ORDER BY variance_qty DESC;

-- ------------------------------------------------------------
-- 10. Overall receipt accuracy
-- ------------------------------------------------------------
SELECT
    SUM(gr.received_qty) AS total_received_qty,
    (SELECT SUM(ordered_qty) FROM purchase_order_items) AS total_ordered_qty,
    ROUND(
        100.0 * SUM(gr.received_qty)
        / NULLIF((SELECT SUM(ordered_qty) FROM purchase_order_items), 0),
        2
    ) AS overall_receipt_accuracy_pct
FROM goods_receipts gr;

-- ------------------------------------------------------------
-- 11. Project material planned versus issued
-- ------------------------------------------------------------
WITH planned AS (
    SELECT
        project_code,
        material_code,
        SUM(planned_qty) AS planned_qty
    FROM project_material_plan
    GROUP BY project_code, material_code
),
issued AS (
    SELECT
        pr.project_code,
        pmi.material_code,
        SUM(pmi.issued_qty) AS issue_qty
    FROM project_material_issues pmi
    JOIN work_packages wp
        ON wp.work_package_code = pmi.work_package_code
    JOIN projects pr
        ON pr.project_id = wp.project_id
    GROUP BY pr.project_code, pmi.material_code
),
combined AS (
    SELECT
        COALESCE(p.project_code, i.project_code) AS project_code,
        COALESCE(p.material_code, i.material_code) AS material_code,
        COALESCE(p.planned_qty, 0) AS planned_qty,
        COALESCE(i.issue_qty, 0) AS issue_qty
    FROM planned p
    FULL OUTER JOIN issued i
        ON i.project_code = p.project_code
        AND i.material_code = p.material_code
)
SELECT
    c.project_code,
    pr.project_name,
    c.material_code,
    m.material_name,
    c.planned_qty,
    c.issue_qty,
    c.issue_qty - c.planned_qty AS variance_qty,
    ROUND(
        100.0 * (c.issue_qty - c.planned_qty) / NULLIF(c.planned_qty, 0),
        2
    ) AS variance_pct
FROM combined c
JOIN projects pr
    ON pr.project_code = c.project_code
JOIN materials m
    ON m.material_code = c.material_code
ORDER BY ABS(c.issue_qty - c.planned_qty) DESC;



-- ------------------------------------------------------------
-- 12. Projects ranked by total absolute material variance
-- ------------------------------------------------------------
WITH planned AS (
    SELECT
        project_code,
        material_code,
        SUM(planned_qty) AS planned_qty
    FROM project_material_plan
    GROUP BY project_code, material_code
),
issued AS (
    SELECT
        pr.project_code,
        pmi.material_code,
        SUM(pmi.issued_qty) AS issue_qty
    FROM project_material_issues pmi
    JOIN work_packages wp
        ON wp.work_package_code = pmi.work_package_code
    JOIN projects pr
        ON pr.project_id = wp.project_id
    GROUP BY pr.project_code, pmi.material_code
),
combined AS (
    SELECT
        COALESCE(p.project_code, i.project_code) AS project_code,
        COALESCE(p.material_code, i.material_code) AS material_code,
        COALESCE(p.planned_qty, 0) AS planned_qty,
        COALESCE(i.issue_qty, 0) AS issue_qty
    FROM planned p
    FULL OUTER JOIN issued i
        ON i.project_code = p.project_code
        AND i.material_code = p.material_code
)
SELECT
    c.project_code,
    pr.project_name,
    SUM(ABS(c.issue_qty - c.planned_qty)) AS total_abs_variance_qty
FROM combined c
JOIN projects pr
    ON pr.project_code = c.project_code
GROUP BY c.project_code, pr.project_name
ORDER BY total_abs_variance_qty DESC;

-- ------------------------------------------------------------
-- 13. Stock movement summary by material
-- ------------------------------------------------------------
SELECT
    m.material_code,
    m.material_name,
    SUM(sm.quantity_in) AS total_qty_in,
    SUM(sm.quantity_out) AS total_qty_out,
    SUM(sm.quantity_in) - SUM(sm.quantity_out) AS closing_balance
FROM stock_movements sm
JOIN materials m
    ON m.material_code = sm.material_code
GROUP BY m.material_code, m.material_name
ORDER BY closing_balance DESC;

-- ------------------------------------------------------------
-- 14. Stock movement summary by warehouse
-- ------------------------------------------------------------
SELECT
    w.warehouse_code,
    w.warehouse_name,
    SUM(sm.quantity_in) AS total_qty_in,
    SUM(sm.quantity_out) AS total_qty_out,
    SUM(sm.quantity_in) - SUM(sm.quantity_out) AS closing_balance
FROM stock_movements sm
JOIN warehouses w
    ON w.warehouse_code = sm.warehouse_code
GROUP BY w.warehouse_code, w.warehouse_name
ORDER BY closing_balance DESC;

-- ------------------------------------------------------------
-- 15. Stock movements by movement type
-- ------------------------------------------------------------
SELECT
    movement_type,
    COUNT(*) AS movement_count,
    SUM(quantity_in) AS total_qty_in,
    SUM(quantity_out) AS total_qty_out
FROM stock_movements
GROUP BY movement_type
ORDER BY movement_type;

-- ------------------------------------------------------------
-- 16. Reconciliation checks
-- ------------------------------------------------------------
SELECT
    (SELECT SUM(ordered_qty * unit_price)
     FROM purchase_order_items) AS total_material_spend,
    (SELECT SUM(poi.ordered_qty * poi.unit_price)
     FROM purchase_order_items poi
     JOIN purchase_orders po ON po.po_number = poi.po_number) AS po_linked_spend,
    (SELECT COUNT(*) FROM purchase_orders) AS purchase_orders,
    (SELECT COUNT(*) FROM purchase_order_items) AS purchase_order_items,
    (SELECT COUNT(*) FROM goods_receipts) AS goods_receipts,
    (SELECT COUNT(*) FROM stock_movements) AS stock_movements;



