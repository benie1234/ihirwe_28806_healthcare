 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: C_28806_Ihirwe_healthcare_DB
 * Script:       04_views.sql 

CREATE OR REPLACE VIEW vw_medicine_catalog_stock AS
SELECT m.brand_id,
       m.brand_name,
       m.medicine_type,
       m.strength,
       df.dosage_form_name,
       mf.manufacturer_name,
       mf.is_active AS manufacturer_active,
       m.stock_qty AS medicine_stock_qty,
       m.reorder_level,
       CASE
           WHEN m.stock_qty <= m.reorder_level THEN 'LOW_STOCK'
           ELSE 'OK'
       END AS stock_status,
       mp.package_id,
       mp.package_label,
       mp.pack_size_desc,
       mp.unit_price,
       mp.pack_price,
       mp.package_stock_qty,
       mp.expiry_date
FROM medicines m
JOIN manufacturers mf
    ON m.manufacturer_id = mf.manufacturer_id
JOIN dosage_forms df
    ON m.dosage_form_id = df.dosage_form_id
LEFT JOIN medicine_packages mp
    ON m.brand_id = mp.brand_id;

CREATE OR REPLACE VIEW vw_stock_by_medicine_type AS
SELECT m.medicine_type,
       COUNT(*) AS medicine_count,
       SUM(m.stock_qty) AS total_unit_stock,
       ROUND(AVG(m.stock_qty)::numeric, 2) AS avg_unit_stock,
       COUNT(*) FILTER (WHERE m.stock_qty <= m.reorder_level) AS low_stock_count
FROM medicines m
GROUP BY m.medicine_type;

CREATE OR REPLACE VIEW vw_valid_medicine_packages AS
SELECT package_id,
       brand_id,
       package_label,
       pack_size_desc,
       unit_price,
       pack_price,
       package_stock_qty,
       expiry_date
FROM medicine_packages
WHERE unit_price > 0
  AND pack_price > 0
  AND pack_price >= unit_price
WITH CHECK OPTION;
