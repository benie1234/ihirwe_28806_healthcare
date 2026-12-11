
 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: C_28806_Ihirwe_healthcare_DB
 * Script:       09_cascade_tests.sql

BEGIN;

-- 1. Create a temporary test medicine with linked medicine_ingredients and medicine_packages rows
WITH ins_med AS (
    INSERT INTO medicines (
        brand_name,
        medicine_type,
        strength,
        stock_qty,
        reorder_level,
        manufacturer_id,
        dosage_form_id
    )
    SELECT '__TEST_CASCADE_BRAND__',
           'Generic',
           '500mg',
           50,
           10,
           mf.manufacturer_id,
           df.dosage_form_id
    FROM manufacturers mf
    CROSS JOIN dosage_forms df
    LIMIT 1
    RETURNING brand_id
),
ins_ing AS (
    INSERT INTO ingredients (ingredient_name)
    VALUES ('__TEST_CASCADE_INGREDIENT__')
    ON CONFLICT (ingredient_name) DO UPDATE
    SET ingredient_name = EXCLUDED.ingredient_name
    RETURNING ingredient_id
),
ins_mi AS (
    INSERT INTO medicine_ingredients (brand_id, ingredient_id, strength_per_unit)
    SELECT m.brand_id, i.ingredient_id, '500mg'
    FROM ins_med m
    CROSS JOIN ins_ing i
    RETURNING brand_id
)
INSERT INTO medicine_packages (
    brand_id,
    package_label,
    pack_size_desc,
    unit_price,
    pack_price,
    package_stock_qty,
    expiry_date
)
SELECT brand_id,
       '__TEST_BOX__',
       '10 tablets',
       1.00,
       8.00,
       5,
       CURRENT_DATE + INTERVAL '180 days'
FROM ins_med;

-- 2. Counts BEFORE deleting the test medicine
SELECT 'BEFORE_DELETE' AS stage,
       (SELECT COUNT(*) FROM medicines WHERE brand_name = '__TEST_CASCADE_BRAND__') AS test_medicines,
       (SELECT COUNT(*) FROM medicine_ingredients mi
        JOIN medicines m ON m.brand_id = mi.brand_id
        WHERE m.brand_name = '__TEST_CASCADE_BRAND__') AS test_medicine_ingredients,
       (SELECT COUNT(*) FROM medicine_packages mp
        JOIN medicines m ON m.brand_id = mp.brand_id
        WHERE m.brand_name = '__TEST_CASCADE_BRAND__') AS test_medicine_packages;

-- 3. Delete parent medicine -> child rows in medicine_ingredients and medicine_packages cascade automatically
DELETE FROM medicines
WHERE brand_name = '__TEST_CASCADE_BRAND__';

-- 4. Counts AFTER deleting the test medicine (expect 0, 0, 0)
SELECT 'AFTER_DELETE' AS stage,
       (SELECT COUNT(*) FROM medicines WHERE brand_name = '__TEST_CASCADE_BRAND__') AS test_medicines,
       (SELECT COUNT(*) FROM medicine_ingredients mi
        JOIN medicines m ON m.brand_id = mi.brand_id
        WHERE m.brand_name = '__TEST_CASCADE_BRAND__') AS test_medicine_ingredients,
       (SELECT COUNT(*) FROM medicine_packages mp
        JOIN medicines m ON m.brand_id = mp.brand_id
        WHERE m.brand_name = '__TEST_CASCADE_BRAND__') AS test_medicine_packages;

-- Roll back test rows so production/loaded data remains clean
ROLLBACK;

-- 5. Confirm zero leftover test rows after ROLLBACK
SELECT 'AFTER_ROLLBACK' AS stage,
       (SELECT COUNT(*) FROM medicines WHERE brand_name = '__TEST_CASCADE_BRAND__') AS test_medicines,
       (SELECT COUNT(*) FROM ingredients WHERE ingredient_name = '__TEST_CASCADE_INGREDIENT__') AS test_ingredients;
'@

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($t09File, $t09Sql, $utf8NoBom)

& $psql -h localhost -p 5432 -U benie_admin -d "C_28806_Ihirwe_healthcare_DB" -v ON_ERROR_STOP=1 -f "database\dml\09_cascade_tests.sql"
