INSERT INTO suppliers
(supplier_code, supplier_name, country, payment_terms, reliability_score)
VALUES
('SUP-001', 'NigerDelta Steel Supply Ltd', 'Nigeria', 'Net 30', 82.50),
('SUP-002', 'Gulf Pipeline Materials Ltd', 'Nigeria', 'Net 45', 68.20),
('SUP-003', 'Lagos Industrial Valves Ltd', 'Nigeria', 'Net 30', 91.40),
('SUP-004', 'Port Harcourt Fasteners Ltd', 'Nigeria', 'Net 15', 74.80),
('SUP-005', 'Akwa Ibom Construction Supplies', 'Nigeria', 'Net 30', 79.60);

INSERT INTO materials
(material_code, material_name, material_category, unit_of_measure, reorder_level, standard_cost)
VALUES
('MAT-001', 'Carbon Steel Pipe 6 inch', 'Piping', 'Metre', 50, 45000),
('MAT-002', 'Carbon Steel Pipe 10 inch', 'Piping', 'Metre', 30, 78000),
('MAT-003', 'Pipe Elbow 6 inch', 'Piping Fittings', 'Piece', 40, 12500),
('MAT-004', 'Pipe Flange 10 inch', 'Piping Fittings', 'Piece', 25, 32000),
('MAT-005', 'Gate Valve 6 inch', 'Valves', 'Piece', 10, 145000),
('MAT-006', 'Welding Electrode E7018', 'Consumables', 'Packet', 100, 8500),
('MAT-007', 'Structural Steel Beam', 'Structural', 'Metre', 40, 92000),
('MAT-008', 'Hydraulic Oil ISO VG 46', 'Lubricants', 'Litre', 200, 3200),
('MAT-009', 'Diesel Fuel', 'Fuel', 'Litre', 5000, 1150),
('MAT-010', 'Bearing 6205', 'Spares', 'Piece', 30, 14500);

INSERT INTO projects
(project_code, project_name, project_type, start_date, planned_end_date, status)
VALUES
('PRJ-001', 'ASASA Well Revitalization Project', 'Oil and Gas', '2026-01-15', '2026-12-31', 'Active'),
('PRJ-002', 'ETIM Platform Crane Installation', 'Oil and Gas', '2026-03-01', '2026-11-30', 'Active'),
('PRJ-003', 'Field Maintenance Services', 'Maintenance', '2026-01-01', '2026-12-31', 'Active'),
('PRJ-004', 'Uyo Road Construction Package', 'Construction', '2026-02-01', '2026-12-15', 'Active'),
('PRJ-005', 'Equipment Overhaul Programme', 'Maintenance', '2026-04-01', '2026-12-31', 'Active');

INSERT INTO sites
(site_code, site_name, location, project_id)
VALUES
('SITE-001', 'ASASA Well Site', 'Niger Delta', 1),
('SITE-002', 'ETIM Platform', 'Offshore', 2),
('SITE-003', 'Field Maintenance Base', 'Port Harcourt', 3),
('SITE-004', 'Uyo Road Project Site', 'Uyo', 4),
('SITE-005', 'Central Equipment Workshop', 'Uyo', 5);

INSERT INTO warehouses
(warehouse_code, warehouse_name, site_id)
VALUES
('WH-001', 'ASASA Site Store', 1),
('WH-002', 'ETIM Platform Store', 2),
('WH-003', 'Maintenance Base Store', 3),
('WH-004', 'Uyo Road Store', 4),
('WH-005', 'Central Workshop Store', 5);

INSERT INTO work_packages
(project_id, work_package_code, work_package_name, planned_start_date, planned_end_date)
VALUES
(1, 'WP-001', 'Piping Spool Installation', '2026-05-01', '2026-10-31'),
(2, 'WP-002', 'Crane Foundation and Installation', '2026-06-01', '2026-11-15'),
(3, 'WP-003', 'Preventive Maintenance Campaign', '2026-01-15', '2026-12-31'),
(4, 'WP-004', 'Road Base and Asphalt Works', '2026-03-15', '2026-11-30'),
(5, 'WP-005', 'Excavator and Crane Overhaul', '2026-05-15', '2026-12-15');