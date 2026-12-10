
 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: C_28806_Ihirwe_healthcare_DB
 * Script:       05_staging_load.sql 


CREATE TABLE IF NOT EXISTS stg_manufacturers (
    raw_manufacturer_name TEXT,
    raw_is_active         TEXT
) TABLESPACE healthcare_data;

CREATE TABLE IF NOT EXISTS stg_dosage_forms (
    raw_dosage_form_name TEXT
) TABLESPACE healthcare_data;

CREATE TABLE IF NOT EXISTS stg_ingredients (
    raw_ingredient_name TEXT
) TABLESPACE healthcare_data;

CREATE TABLE IF NOT EXISTS stg_medicines (
    raw_brand_name        TEXT,
    raw_medicine_type     TEXT,
    raw_strength          TEXT,
    raw_stock_qty         TEXT,
    raw_reorder_level     TEXT,
    raw_manufacturer_name TEXT,
    raw_dosage_form_name  TEXT
) TABLESPACE healthcare_data;

CREATE TABLE IF NOT EXISTS stg_medicine_ingredients (
    raw_brand_name        TEXT,
    raw_strength          TEXT,
    raw_manufacturer_name TEXT,
    raw_dosage_form_name  TEXT,
    raw_ingredient_name   TEXT,
    raw_strength_per_unit TEXT
) TABLESPACE healthcare_data;

CREATE TABLE IF NOT EXISTS stg_medicine_packages (
    raw_brand_name        TEXT,
    raw_strength          TEXT,
    raw_manufacturer_name TEXT,
    raw_dosage_form_name  TEXT,
    raw_package_label     TEXT,
    raw_pack_size_desc    TEXT,
    raw_unit_price        TEXT,
    raw_pack_price        TEXT,
    raw_package_stock_qty TEXT,
    raw_expiry_date       TEXT
) TABLESPACE healthcare_data;


TRUNCATE TABLE
    stg_medicine_packages,
    stg_medicine_ingredients,
    stg_medicines,
    stg_ingredients,
    stg_dosage_forms,
    stg_manufacturers;



INSERT INTO stg_manufacturers (raw_manufacturer_name, raw_is_active) VALUES
    ('  kigali pharma ltd ', 'true'),
    ('Kigali Pharma Ltd', 'TRUE'),
    ('Rwanda Meds & Co', 'yes'),
    ('East Africa Health', '1'),
    ('Apex BioLabs', 'false'),
    ('Sunrise Generics', 'true');

INSERT INTO stg_dosage_forms (raw_dosage_form_name) VALUES
    ('  tablet '),
    ('TABLET'),
    ('Capsule'),
    ('Syrup'),
    ('Injection'),
    ('Cream');

INSERT INTO stg_ingredients (raw_ingredient_name) VALUES
    ('  paracetamol '),
    ('Paracetamol'),
    ('Amoxicillin'),
    ('Ibuprofen'),
    ('Cetirizine'),
    ('Metformin'),
    ('Omeprazole');

INSERT INTO stg_medicines (
    raw_brand_name,
    raw_medicine_type,
    raw_strength,
    raw_stock_qty,
    raw_reorder_level,
    raw_manufacturer_name,
    raw_dosage_form_name
) VALUES
    ('  Panadol Extra ', 'otc', '500mg', '120', '25', 'Kigali Pharma Ltd', 'Tablet'),
    ('Panadol Extra', 'OTC', '500mg', '120', '25', '  kigali pharma ltd ', '  tablet '),
    ('Amoxil Forte', 'prescription', '500mg', '18', '20', 'Rwanda Meds & Co', 'Capsule'),
    ('Brufen Relief', 'OTC', '400mg', '8', '15', 'East Africa Health', 'Tablet'),
    ('Zyrtec Allergy', 'otc', '10mg', '65', '15', 'Apex BioLabs', 'Tablet'),
    ('Glucophage Care', 'Prescription', '850mg', '40', '20', 'Sunrise Generics', 'Tablet'),
    ('Losec Guard', 'prescription', '20mg', '12', '15', 'Rwanda Meds & Co', 'Capsule'),
    ('CoughEase Kids', 'OTC', '100mg/5ml', '30', '10', 'Kigali Pharma Ltd', 'Syrup');

INSERT INTO stg_medicine_ingredients (
    raw_brand_name,
    raw_strength,
    raw_manufacturer_name,
    raw_dosage_form_name,
    raw_ingredient_name,
    raw_strength_per_unit
) VALUES
    ('Panadol Extra', '500mg', 'Kigali Pharma Ltd', 'Tablet', 'Paracetamol', '500mg'),
    ('  Panadol Extra ', '500mg', 'Kigali Pharma Ltd', 'Tablet', '  paracetamol ', '500mg'),
    ('Amoxil Forte', '500mg', 'Rwanda Meds & Co', 'Capsule', 'Amoxicillin', '500mg'),
    ('Brufen Relief', '400mg', 'East Africa Health', 'Tablet', 'Ibuprofen', '400mg'),
    ('Zyrtec Allergy', '10mg', 'Apex BioLabs', 'Tablet', 'Cetirizine', '10mg'),
    ('Glucophage Care', '850mg', 'Sunrise Generics', 'Tablet', 'Metformin', '850mg'),
    ('Losec Guard', '20mg', 'Rwanda Meds & Co', 'Capsule', 'Omeprazole', '20mg'),
    ('CoughEase Kids', '100mg/5ml', 'Kigali Pharma Ltd', 'Syrup', 'Cetirizine', '2mg/5ml');

INSERT INTO stg_medicine_packages (
    raw_brand_name,
    raw_strength,
    raw_manufacturer_name,
    raw_dosage_form_name,
    raw_package_label,
    raw_pack_size_desc,
    raw_unit_price,
    raw_pack_price,
    raw_package_stock_qty,
    raw_expiry_date
) VALUES
    ('Panadol Extra', '500mg', 'Kigali Pharma Ltd', 'Tablet', 'Blister Pack', '10 tablets', '0.25', '2.20', '12', '2027-06-30'),
    ('  Panadol Extra ', '500mg', 'Kigali Pharma Ltd', 'Tablet', 'Blister Pack', '10 tablets', '0.25', '2.20', '12', '2027-06-30'),
    ('Amoxil Forte', '500mg', 'Rwanda Meds & Co', 'Capsule', 'Box', '20 capsules', '0.60', '10.50', '1', '2027-03-15'),
    ('Brufen Relief', '400mg', 'East Africa Health', 'Tablet', 'Strip', '10 tablets', '0.35', '3.00', '1', '2026-12-31'),
    ('Zyrtec Allergy', '10mg', 'Apex BioLabs', 'Tablet', 'Blister Pack', '14 tablets', '0.50', '6.00', '5', '2027-09-01'),
    ('Glucophage Care', '850mg', 'Sunrise Generics', 'Tablet', 'Bottle', '30 tablets', '0.40', '10.00', '2', '2027-11-20'),
    ('Losec Guard', '20mg', 'Rwanda Meds & Co', 'Capsule', 'Strip', '14 capsules', '0.75', '9.50', '1', '2027-04-10'),
    ('CoughEase Kids', '100mg/5ml', 'Kigali Pharma Ltd', 'Syrup', 'Bottle', '100 ml bottle', '4.50', '4.50', '30', '2027-08-15');
