
 Name:         Ihirwe Benie
 Student ID:   28806
 Group:        C
 Project Name: C_28806_Ihirwe_healthcare_DB
 Script:       01_create_tables.sql 
 ============================================================================ */

1. MANUFACTURERS (Parent)
CREATE TABLE IF NOT EXISTS manufacturers (
    manufacturer_id   BIGINT GENERATED ALWAYS AS IDENTITY,
    manufacturer_name VARCHAR(120) NOT NULL,
    is_active         BOOLEAN      NOT NULL DEFAULT TRUE
) TABLESPACE healthcare_data;

2. DOSAGE_FORMS (Parent)
CREATE TABLE IF NOT EXISTS dosage_forms (
    dosage_form_id   BIGINT GENERATED ALWAYS AS IDENTITY,
    dosage_form_name VARCHAR(60)  NOT NULL
) TABLESPACE healthcare_data;

3. INGREDIENTS (Parent)
CREATE TABLE IF NOT EXISTS ingredients (
    ingredient_id   BIGINT GENERATED ALWAYS AS IDENTITY,
    ingredient_name VARCHAR(120) NOT NULL
) TABLESPACE healthcare_data;

 4. MEDICINES (Child of MANUFACTURERS and DOSAGE_FORMS; Parent to junction & packages)
CREATE TABLE IF NOT EXISTS medicines (
    brand_id         BIGINT GENERATED ALWAYS AS IDENTITY,
    brand_name       VARCHAR(120) NOT NULL,
    medicine_type    VARCHAR(50)  NOT NULL,
    strength         VARCHAR(50)  NOT NULL,
    stock_qty        INTEGER      NOT NULL DEFAULT 0,
    reorder_level    INTEGER      NOT NULL DEFAULT 10,
    manufacturer_id  BIGINT       NOT NULL,
    dosage_form_id   BIGINT       NOT NULL
) TABLESPACE healthcare_data;

 5. MEDICINE_INGREDIENTS (Junction table resolving M:N between MEDICINES and INGREDIENTS)
CREATE TABLE IF NOT EXISTS medicine_ingredients (
    brand_id           BIGINT      NOT NULL,
    ingredient_id      BIGINT      NOT NULL,
    strength_per_unit  VARCHAR(50)
) TABLESPACE healthcare_data;

6. MEDICINE_PACKAGES (Child of MEDICINES)
CREATE TABLE IF NOT EXISTS medicine_packages (
    package_id        BIGINT GENERATED ALWAYS AS IDENTITY,
    brand_id          BIGINT         NOT NULL,
    package_label     VARCHAR(80)    NOT NULL,
    pack_size_desc    VARCHAR(80)    NOT NULL,
    unit_price        NUMERIC(10, 2) NOT NULL,
    pack_price        NUMERIC(10, 2) NOT NULL,
    package_stock_qty INTEGER        NOT NULL DEFAULT 0,
    expiry_date       DATE
) TABLESPACE healthcare_data;
