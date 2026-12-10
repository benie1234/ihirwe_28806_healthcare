* Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: C_28806_Ihirwe_healthcare_DB
 * Script:       03_indexes.sql

CREATE INDEX IF NOT EXISTS idx_medicines_manufacturer_id
    ON medicines (manufacturer_id)
    TABLESPACE healthcare_idx;
CREATE INDEX IF NOT EXISTS idx_medicines_dosage_form_id
    ON medicines (dosage_form_id)
    TABLESPACE healthcare_idx;
CREATE INDEX IF NOT EXISTS idx_medicine_ingredients_ingredient_id
    ON medicine_ingredients (ingredient_id)
    TABLESPACE healthcare_idx;
CREATE INDEX IF NOT EXISTS idx_medicine_packages_brand_id
    ON medicine_packages (brand_id)
    TABLESPACE healthcare_idx;
CREATE INDEX IF NOT EXISTS idx_medicines_brand_name
    ON medicines (brand_name)
    TABLESPACE healthcare_idx;
CREATE INDEX IF NOT EXISTS idx_medicine_packages_expiry_date
    ON medicine_packages (expiry_date)
    TABLESPACE healthcare_idx;
CREATE INDEX IF NOT EXISTS idx_medicines_type_stock_qty
    ON medicines (medicine_type, stock_qty)
    TABLESPACE healthcare_idx;
CREATE INDEX IF NOT EXISTS idx_medicines_low_stock
    ON medicines (brand_name, stock_qty)
    TABLESPACE healthcare_idx
    WHERE stock_qty <= reorder_level;
