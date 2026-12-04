
  Name:         Ihirwe Benie
  Student ID:   28806
  Group:       C
  Project Name: C_28806_Ihirwe_healthcare_DB
  Script:       02_constraints.sql 
 ============================================================================ 

-- Primary Keys
ALTER TABLE manufacturers
    ADD CONSTRAINT pk_manufacturers PRIMARY KEY (manufacturer_id);

ALTER TABLE dosage_forms
    ADD CONSTRAINT pk_dosage_forms PRIMARY KEY (dosage_form_id);

ALTER TABLE ingredients
    ADD CONSTRAINT pk_ingredients PRIMARY KEY (ingredient_id);

ALTER TABLE medicines
    ADD CONSTRAINT pk_medicines PRIMARY KEY (brand_id);

ALTER TABLE medicine_ingredients
    ADD CONSTRAINT pk_medicine_ingredients PRIMARY KEY (brand_id, ingredient_id);

ALTER TABLE medicine_packages
    ADD CONSTRAINT pk_medicine_packages PRIMARY KEY (package_id);

-- Unique Constraints
ALTER TABLE manufacturers
    ADD CONSTRAINT uq_manufacturers_manufacturer_name UNIQUE (manufacturer_name);

ALTER TABLE dosage_forms
    ADD CONSTRAINT uq_dosage_forms_dosage_form_name UNIQUE (dosage_form_name);

ALTER TABLE ingredients
    ADD CONSTRAINT uq_ingredients_ingredient_name UNIQUE (ingredient_name);

ALTER TABLE medicines
    ADD CONSTRAINT uq_medicines_brand_spec UNIQUE (brand_name, strength, dosage_form_id, manufacturer_id);

ALTER TABLE medicine_packages
    ADD CONSTRAINT uq_medicine_packages_variant UNIQUE (brand_id, package_label, pack_size_desc);

-- Check Constraints
ALTER TABLE medicines
    ADD CONSTRAINT ck_medicines_stock_qty CHECK (stock_qty >= 0);

ALTER TABLE medicines
    ADD CONSTRAINT ck_medicines_reorder_level CHECK (reorder_level >= 0);

ALTER TABLE medicine_packages
    ADD CONSTRAINT ck_medicine_packages_unit_price CHECK (unit_price > 0);

ALTER TABLE medicine_packages
    ADD CONSTRAINT ck_medicine_packages_pack_price CHECK (pack_price > 0);

ALTER TABLE medicine_packages
    ADD CONSTRAINT ck_medicine_packages_price_order CHECK (pack_price >= unit_price);

ALTER TABLE medicine_packages
    ADD CONSTRAINT ck_medicine_packages_stock_qty CHECK (package_stock_qty >= 0);

-- Foreign Keys & Delete Rules
ALTER TABLE medicines
    ADD CONSTRAINT fk_medicines_manufacturer
    FOREIGN KEY (manufacturer_id) REFERENCES manufacturers (manufacturer_id)
    ON DELETE RESTRICT;

ALTER TABLE medicines
    ADD CONSTRAINT fk_medicines_dosage_form
    FOREIGN KEY (dosage_form_id) REFERENCES dosage_forms (dosage_form_id)
    ON DELETE RESTRICT;

ALTER TABLE medicine_ingredients
    ADD CONSTRAINT fk_medicine_ingredients_medicine
    FOREIGN KEY (brand_id) REFERENCES medicines (brand_id)
    ON DELETE CASCADE;

ALTER TABLE medicine_ingredients
    ADD CONSTRAINT fk_medicine_ingredients_ingredient
    FOREIGN KEY (ingredient_id) REFERENCES ingredients (ingredient_id)
    ON DELETE RESTRICT;

ALTER TABLE medicine_packages
    ADD CONSTRAINT fk_medicine_packages_medicine
    FOREIGN KEY (brand_id) REFERENCES medicines (brand_id)
    ON DELETE CASCADE;
