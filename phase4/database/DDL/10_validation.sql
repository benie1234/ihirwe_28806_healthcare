
 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: C_28806_Ihirwe_healthcare_DB
 * Script:       10_validation.sql 

-- 1. Row counts across all 3NF tables
SELECT 'manufacturers' AS table_name, COUNT(*) AS row_count FROM manufacturers
UNION ALL
SELECT 'dosage_forms', COUNT(*) FROM dosage_forms
UNION ALL
SELECT 'ingredients', COUNT(*) FROM ingredients
UNION ALL
SELECT 'medicines', COUNT(*) FROM medicines
UNION ALL
SELECT 'medicine_ingredients', COUNT(*) FROM medicine_ingredients
UNION ALL
SELECT 'medicine_packages', COUNT(*) FROM medicine_packages
ORDER BY table_name;

-- 2. Null / blank / domain & stock/pricing checks (0 violations expected)
SELECT 'blank_manufacturer_name' AS check_name, COUNT(*) AS violations
FROM manufacturers
WHERE manufacturer_name IS NULL OR BTRIM(manufacturer_name) = ''

UNION ALL
SELECT 'blank_dosage_form_name', COUNT(*)
FROM dosage_forms
WHERE dosage_form_name IS NULL OR BTRIM(dosage_form_name) = ''

UNION ALL
SELECT 'blank_ingredient_name', COUNT(*)
FROM ingredients
WHERE ingredient_name IS NULL OR BTRIM(ingredient_name) = ''

UNION ALL
SELECT 'invalid_medicine_fields_or_stock', COUNT(*)
FROM medicines
WHERE brand_name IS NULL OR BTRIM(brand_name) = ''
   OR medicine_type IS NULL OR BTRIM(medicine_type) = ''
   OR strength IS NULL OR BTRIM(strength) = ''
   OR stock_qty < 0
   OR reorder_level < 0

UNION ALL
SELECT 'invalid_package_fields_or_pricing', COUNT(*)
FROM medicine_packages
WHERE package_label IS NULL OR BTRIM(package_label) = ''
   OR pack_size_desc IS NULL OR BTRIM(pack_size_desc) = ''
   OR unit_price <= 0
   OR pack_price < unit_price
   OR package_stock_qty < 0

UNION ALL
SELECT 'medicines_without_ingredients', COUNT(*)
FROM medicines m
LEFT JOIN medicine_ingredients mi ON mi.brand_id = m.brand_id
WHERE mi.brand_id IS NULL

UNION ALL
SELECT 'medicines_without_packages', COUNT(*)
FROM medicines m
LEFT JOIN medicine_packages mp ON mp.brand_id = m.brand_id
WHERE mp.package_id IS NULL;

-- 3. Case-insensitive duplicate checks on lookup tables (0 rows expected)
SELECT 'manufacturers' AS table_name, LOWER(BTRIM(manufacturer_name)) AS normalized_name, COUNT(*) AS duplicates
FROM manufacturers
GROUP BY LOWER(BTRIM(manufacturer_name))
HAVING COUNT(*) > 1
UNION ALL
SELECT 'dosage_forms', LOWER(BTRIM(dosage_form_name)), COUNT(*)
FROM dosage_forms
GROUP BY LOWER(BTRIM(dosage_form_name))
HAVING COUNT(*) > 1
UNION ALL
SELECT 'ingredients', LOWER(BTRIM(ingredient_name)), COUNT(*)
FROM ingredients
GROUP BY LOWER(BTRIM(ingredient_name))
HAVING COUNT(*) > 1;
'@

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($v10File, $v10Sql, $utf8NoBom)

& $psql -h localhost -p 5432 -U benie_admin -d "C_28806_Ihirwe_healthcare_DB" -v ON_ERROR_STOP=1 -f "database\dml\10_validation.sql"
