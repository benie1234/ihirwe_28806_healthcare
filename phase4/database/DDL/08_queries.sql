
 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: C_28806_Ihirwe_healthcare_DB
 * Script:       08_queries.sql


-- 1. Low-stock & reorder alerts across medicines
SELECT m.brand_id,
       m.brand_name,
       m.strength,
       df.dosage_form_name,
       mf.manufacturer_name,
       m.stock_qty,
       m.reorder_level,
       (m.reorder_level - m.stock_qty) AS units_below_reorder
FROM medicines m
JOIN manufacturers mf ON mf.manufacturer_id = m.manufacturer_id
JOIN dosage_forms df ON df.dosage_form_id = m.dosage_form_id
WHERE m.stock_qty <= m.reorder_level
ORDER BY units_below_reorder DESC, m.brand_name;

-- 2. Package stock & upcoming expiry tracking (next 90 days or already expired)
SELECT mp.package_id,
       m.brand_name,
       m.strength,
       mp.package_label,
       mp.pack_size_desc,
       mp.package_stock_qty,
       mp.unit_price,
       mp.pack_price,
       mp.expiry_date,
       CASE
           WHEN mp.expiry_date IS NULL THEN 'NO_EXPIRY_DATE'
           WHEN mp.expiry_date < CURRENT_DATE THEN 'EXPIRED'
           WHEN mp.expiry_date <= CURRENT_DATE + INTERVAL '90 days' THEN 'EXPIRING_SOON'
           ELSE 'OK'
       END AS expiry_status
FROM medicine_packages mp
JOIN medicines m ON m.brand_id = mp.brand_id
ORDER BY mp.expiry_date NULLS LAST, m.brand_name;

-- 3. Active ingredients per medicine brand
SELECT m.brand_id,
       m.brand_name,
       m.strength,
       STRING_AGG(
           ing.ingredient_name || COALESCE(' (' || mi.strength_per_unit || ')', ''),
           ', ' ORDER BY ing.ingredient_name
       ) AS active_ingredients
FROM medicines m
LEFT JOIN medicine_ingredients mi ON mi.brand_id = m.brand_id
LEFT JOIN ingredients ing ON ing.ingredient_id = mi.ingredient_id
GROUP BY m.brand_id, m.brand_name, m.strength
ORDER BY m.brand_name;

-- 4. Inventory value summary by manufacturer using CTE and window ranking
WITH pkg_summary AS (
    SELECT mf.manufacturer_id,
           mf.manufacturer_name,
           COUNT(DISTINCT m.brand_id) AS medicine_count,
           COUNT(mp.package_id) AS package_count,
           COALESCE(SUM(mp.package_stock_qty * mp.pack_price), 0) AS total_pack_stock_value
    FROM manufacturers mf
    LEFT JOIN medicines m ON m.manufacturer_id = mf.manufacturer_id
    LEFT JOIN medicine_packages mp ON mp.brand_id = m.brand_id
    GROUP BY mf.manufacturer_id, mf.manufacturer_name
)
SELECT manufacturer_name,
       medicine_count,
       package_count,
       total_pack_stock_value,
       RANK() OVER (ORDER BY total_pack_stock_value DESC) AS value_rank
FROM pkg_summary
ORDER BY value_rank, manufacturer_name;
'@

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($q08File, $q08Sql, $utf8NoBom)

& $psql -h localhost -p 5432 -U benie_admin -d "C_28806_Ihirwe_healthcare_DB" -v ON_ERROR_STOP=1 -f "database\dml\08_queries.sql"
