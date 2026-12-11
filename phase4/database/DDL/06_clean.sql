 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: C_28806_Ihirwe_healthcare_DB
 * Script:       06_clean.sql

-- 1. Create clean staging tables in healthcare_data
CREATE TABLE IF NOT EXISTS cln_manufacturers (
    manufacturer_name VARCHAR(120) NOT NULL,
    is_active         BOOLEAN      NOT NULL
) TABLESPACE healthcare_data;

CREATE TABLE IF NOT EXISTS cln_dosage_forms (
    dosage_form_name VARCHAR(60) NOT NULL
) TABLESPACE healthcare_data;

CREATE TABLE IF NOT EXISTS cln_ingredients (
    ingredient_name VARCHAR(120) NOT NULL
) TABLESPACE healthcare_data;

CREATE TABLE IF NOT EXISTS cln_medicines (
    brand_name        VARCHAR(120) NOT NULL,
    medicine_type     VARCHAR(50)  NOT NULL,
    strength          VARCHAR(50)  NOT NULL,
    stock_qty         INTEGER      NOT NULL,
    reorder_level     INTEGER      NOT NULL,
    manufacturer_name VARCHAR(120) NOT NULL,
    dosage_form_name  VARCHAR(60)  NOT NULL
) TABLESPACE healthcare_data;

CREATE TABLE IF NOT EXISTS cln_medicine_ingredients (
    brand_name        VARCHAR(120) NOT NULL,
    strength          VARCHAR(50)  NOT NULL,
    manufacturer_name VARCHAR(120) NOT NULL,
    dosage_form_name  VARCHAR(60)  NOT NULL,
    ingredient_name   VARCHAR(120) NOT NULL,
    strength_per_unit VARCHAR(50)
) TABLESPACE healthcare_data;

CREATE TABLE IF NOT EXISTS cln_medicine_packages (
    brand_name        VARCHAR(120)   NOT NULL,
    strength          VARCHAR(50)    NOT NULL,
    manufacturer_name VARCHAR(120)   NOT NULL,
    dosage_form_name  VARCHAR(60)    NOT NULL,
    package_label     VARCHAR(80)    NOT NULL,
    pack_size_desc    VARCHAR(80)    NOT NULL,
    unit_price        NUMERIC(10, 2) NOT NULL,
    pack_price        NUMERIC(10, 2) NOT NULL,
    package_stock_qty INTEGER        NOT NULL,
    expiry_date       DATE
) TABLESPACE healthcare_data;

TRUNCATE TABLE
    cln_medicine_packages,
    cln_medicine_ingredients,
    cln_medicines,
    cln_ingredients,
    cln_dosage_forms,
    cln_manufacturers;

-- 2. Clean & deduplicate manufacturers (Title Case names, normalized boolean)
INSERT INTO cln_manufacturers (manufacturer_name, is_active)
SELECT DISTINCT ON (LOWER(REGEXP_REPLACE(TRIM(raw_manufacturer_name), '\s+', ' ', 'g')))
       INITCAP(REGEXP_REPLACE(TRIM(raw_manufacturer_name), '\s+', ' ', 'g')) AS manufacturer_name,
       CASE LOWER(TRIM(COALESCE(raw_is_active, 'true')))
           WHEN 'true'  THEN TRUE
           WHEN 't'     THEN TRUE
           WHEN '1'     THEN TRUE
           WHEN 'yes'   THEN TRUE
           WHEN 'y'     THEN TRUE
           WHEN 'false' THEN FALSE
           WHEN 'f'     THEN FALSE
           WHEN '0'     THEN FALSE
           WHEN 'no'    THEN FALSE
           WHEN 'n'     THEN FALSE
           ELSE TRUE
       END AS is_active
FROM stg_manufacturers
WHERE raw_manufacturer_name IS NOT NULL
  AND BTRIM(raw_manufacturer_name) <> ''
ORDER BY LOWER(REGEXP_REPLACE(TRIM(raw_manufacturer_name), '\s+', ' ', 'g')),
         raw_is_active DESC;

-- 3. Clean & deduplicate dosage forms
INSERT INTO cln_dosage_forms (dosage_form_name)
SELECT DISTINCT
       INITCAP(REGEXP_REPLACE(TRIM(raw_dosage_form_name), '\s+', ' ', 'g')) AS dosage_form_name
FROM stg_dosage_forms
WHERE raw_dosage_form_name IS NOT NULL
  AND BTRIM(raw_dosage_form_name) <> '';

-- 4. Clean & deduplicate active ingredients
INSERT INTO cln_ingredients (ingredient_name)
SELECT DISTINCT
       INITCAP(REGEXP_REPLACE(TRIM(raw_ingredient_name), '\s+', ' ', 'g')) AS ingredient_name
FROM stg_ingredients
WHERE raw_ingredient_name IS NOT NULL
  AND BTRIM(raw_ingredient_name) <> '';

-- 5. Clean & deduplicate medicines (standardize medicine_type & validate non-negative stock/reorder)
INSERT INTO cln_medicines (
    brand_name,
    medicine_type,
    strength,
    stock_qty,
    reorder_level,
    manufacturer_name,
    dosage_form_name
)
SELECT DISTINCT ON (
           LOWER(REGEXP_REPLACE(TRIM(raw_brand_name), '\s+', ' ', 'g')),
           LOWER(REGEXP_REPLACE(TRIM(raw_strength), '\s+', '', 'g')),
           LOWER(REGEXP_REPLACE(TRIM(raw_manufacturer_name), '\s+', ' ', 'g')),
           LOWER(REGEXP_REPLACE(TRIM(raw_dosage_form_name), '\s+', ' ', 'g'))
       )
       INITCAP(REGEXP_REPLACE(TRIM(raw_brand_name), '\s+', ' ', 'g')) AS brand_name,
       CASE UPPER(TRIM(COALESCE(raw_medicine_type, 'OTC')))
           WHEN 'OTC'          THEN 'OTC'
           WHEN 'PRESCRIPTION' THEN 'Prescription'
           WHEN 'RX'           THEN 'Prescription'
           WHEN 'GENERIC'      THEN 'Generic'
           ELSE INITCAP(REGEXP_REPLACE(TRIM(raw_medicine_type), '\s+', ' ', 'g'))
       END AS medicine_type,
       REGEXP_REPLACE(TRIM(raw_strength), '\s+', '', 'g') AS strength,
       GREATEST(COALESCE(NULLIF(REGEXP_REPLACE(TRIM(raw_stock_qty), '[^0-9-]', '', 'g'), '')::INTEGER, 0), 0) AS stock_qty,
       GREATEST(COALESCE(NULLIF(REGEXP_REPLACE(TRIM(raw_reorder_level), '[^0-9-]', '', 'g'), '')::INTEGER, 10), 0) AS reorder_level,
       INITCAP(REGEXP_REPLACE(TRIM(raw_manufacturer_name), '\s+', ' ', 'g')) AS manufacturer_name,
       INITCAP(REGEXP_REPLACE(TRIM(raw_dosage_form_name), '\s+', ' ', 'g')) AS dosage_form_name
FROM stg_medicines
WHERE raw_brand_name IS NOT NULL AND BTRIM(raw_brand_name) <> ''
  AND raw_strength IS NOT NULL AND BTRIM(raw_strength) <> ''
  AND raw_manufacturer_name IS NOT NULL AND BTRIM(raw_manufacturer_name) <> ''
  AND raw_dosage_form_name IS NOT NULL AND BTRIM(raw_dosage_form_name) <> ''
ORDER BY LOWER(REGEXP_REPLACE(TRIM(raw_brand_name), '\s+', ' ', 'g')),
         LOWER(REGEXP_REPLACE(TRIM(raw_strength), '\s+', '', 'g')),
         LOWER(REGEXP_REPLACE(TRIM(raw_manufacturer_name), '\s+', ' ', 'g')),
         LOWER(REGEXP_REPLACE(TRIM(raw_dosage_form_name), '\s+', ' ', 'g')),
         raw_stock_qty DESC;

-- 6. Clean & deduplicate medicine-ingredient links
INSERT INTO cln_medicine_ingredients (
    brand_name,
    strength,
    manufacturer_name,
    dosage_form_name,
    ingredient_name,
    strength_per_unit
)
SELECT DISTINCT
       INITCAP(REGEXP_REPLACE(TRIM(raw_brand_name), '\s+', ' ', 'g')) AS brand_name,
       REGEXP_REPLACE(TRIM(raw_strength), '\s+', '', 'g') AS strength,
       INITCAP(REGEXP_REPLACE(TRIM(raw_manufacturer_name), '\s+', ' ', 'g')) AS manufacturer_name,
       INITCAP(REGEXP_REPLACE(TRIM(raw_dosage_form_name), '\s+', ' ', 'g')) AS dosage_form_name,
       INITCAP(REGEXP_REPLACE(TRIM(raw_ingredient_name), '\s+', ' ', 'g')) AS ingredient_name,
       NULLIF(REGEXP_REPLACE(TRIM(COALESCE(raw_strength_per_unit, '')), '\s+', '', 'g'), '') AS strength_per_unit
FROM stg_medicine_ingredients
WHERE raw_brand_name IS NOT NULL AND BTRIM(raw_brand_name) <> ''
  AND raw_strength IS NOT NULL AND BTRIM(raw_strength) <> ''
  AND raw_manufacturer_name IS NOT NULL AND BTRIM(raw_manufacturer_name) <> ''
  AND raw_dosage_form_name IS NOT NULL AND BTRIM(raw_dosage_form_name) <> ''
  AND raw_ingredient_name IS NOT NULL AND BTRIM(raw_ingredient_name) <> '';

-- 7. Clean & deduplicate medicine packages (enforce unit_price > 0, pack_price >= unit_price, non-negative stock, safe date cast)
INSERT INTO cln_medicine_packages (
    brand_name,
    strength,
    manufacturer_name,
    dosage_form_name,
    package_label,
    pack_size_desc,
    unit_price,
    pack_price,
    package_stock_qty,
    expiry_date
)
SELECT DISTINCT ON (
           LOWER(REGEXP_REPLACE(TRIM(raw_brand_name), '\s+', ' ', 'g')),
           LOWER(REGEXP_REPLACE(TRIM(raw_strength), '\s+', '', 'g')),
           LOWER(REGEXP_REPLACE(TRIM(raw_manufacturer_name), '\s+', ' ', 'g')),
           LOWER(REGEXP_REPLACE(TRIM(raw_dosage_form_name), '\s+', ' ', 'g')),
           LOWER(REGEXP_REPLACE(TRIM(raw_package_label), '\s+', ' ', 'g')),
           LOWER(REGEXP_REPLACE(TRIM(raw_pack_size_desc), '\s+', ' ', 'g'))
       )
       INITCAP(REGEXP_REPLACE(TRIM(raw_brand_name), '\s+', ' ', 'g')) AS brand_name,
       REGEXP_REPLACE(TRIM(raw_strength), '\s+', '', 'g') AS strength,
       INITCAP(REGEXP_REPLACE(TRIM(raw_manufacturer_name), '\s+', ' ', 'g')) AS manufacturer_name,
       INITCAP(REGEXP_REPLACE(TRIM(raw_dosage_form_name), '\s+', ' ', 'g')) AS dosage_form_name,
       INITCAP(REGEXP_REPLACE(TRIM(raw_package_label), '\s+', ' ', 'g')) AS package_label,
       REGEXP_REPLACE(TRIM(raw_pack_size_desc), '\s+', ' ', 'g') AS pack_size_desc,
       NULLIF(REGEXP_REPLACE(TRIM(raw_unit_price), '[^0-9.]', '', 'g'), '')::NUMERIC(10, 2) AS unit_price,
       GREATEST(
           NULLIF(REGEXP_REPLACE(TRIM(raw_pack_price), '[^0-9.]', '', 'g'), '')::NUMERIC(10, 2),
           NULLIF(REGEXP_REPLACE(TRIM(raw_unit_price), '[^0-9.]', '', 'g'), '')::NUMERIC(10, 2)
       ) AS pack_price,
       GREATEST(COALESCE(NULLIF(REGEXP_REPLACE(TRIM(raw_package_stock_qty), '[^0-9-]', '', 'g'), '')::INTEGER, 0), 0) AS package_stock_qty,
       CASE
           WHEN TRIM(COALESCE(raw_expiry_date, '')) ~ '^\d{4}-\d{2}-\d{2}$'
               THEN TRIM(raw_expiry_date)::DATE
           ELSE NULL
       END AS expiry_date
FROM stg_medicine_packages
WHERE raw_brand_name IS NOT NULL AND BTRIM(raw_brand_name) <> ''
  AND raw_strength IS NOT NULL AND BTRIM(raw_strength) <> ''
  AND raw_manufacturer_name IS NOT NULL AND BTRIM(raw_manufacturer_name) <> ''
  AND raw_dosage_form_name IS NOT NULL AND BTRIM(raw_dosage_form_name) <> ''
  AND raw_package_label IS NOT NULL AND BTRIM(raw_package_label) <> ''
  AND raw_pack_size_desc IS NOT NULL AND BTRIM(raw_pack_size_desc) <> ''
  AND NULLIF(REGEXP_REPLACE(TRIM(raw_unit_price), '[^0-9.]', '', 'g'), '')::NUMERIC(10, 2) > 0
  AND NULLIF(REGEXP_REPLACE(TRIM(raw_pack_price), '[^0-9.]', '', 'g'), '')::NUMERIC(10, 2) > 0
ORDER BY LOWER(REGEXP_REPLACE(TRIM(raw_brand_name), '\s+', ' ', 'g')),
         LOWER(REGEXP_REPLACE(TRIM(raw_strength), '\s+', '', 'g')),
         LOWER(REGEXP_REPLACE(TRIM(raw_manufacturer_name), '\s+', ' ', 'g')),
         LOWER(REGEXP_REPLACE(TRIM(raw_dosage_form_name), '\s+', ' ', 'g')),
         LOWER(REGEXP_REPLACE(TRIM(raw_package_label), '\s+', ' ', 'g')),
         LOWER(REGEXP_REPLACE(TRIM(raw_pack_size_desc), '\s+', ' ', 'g')),
         raw_expiry_date DESC NULLS LAST;

-- 8. Output cleaned row counts
SELECT 'cln_manufacturers' AS clean_table, COUNT(*) AS row_count FROM cln_manufacturers
UNION ALL SELECT 'cln_dosage_forms', COUNT(*) FROM cln_dosage_forms
UNION ALL SELECT 'cln_ingredients', COUNT(*) FROM cln_ingredients
UNION ALL SELECT 'cln_medicines', COUNT(*) FROM cln_medicines
UNION ALL SELECT 'cln_medicine_ingredients', COUNT(*) FROM cln_medicine_ingredients
UNION ALL SELECT 'cln_medicine_packages', COUNT(*) FROM cln_medicine_packages;
