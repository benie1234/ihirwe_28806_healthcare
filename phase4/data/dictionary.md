# Data Dictionary — Smart Pharmacy Medicine Stock Management System

- **Author:** Ihirwe Benie
- **Student ID:** 28806
- **Group:** <Your Group>
- **Project Name:** Smart Pharmacy Medicine Stock Management System
- **Database:** `C_28806_Ihirwe_healthcare_DB` (PostgreSQL 18 adaptation of Oracle coursework schema)
- **Tables Covered:** `manufacturers`, `dosage_forms`, `ingredients`, `medicines`, `medicine_ingredients`, `medicine_packages`

---

## 1. Table Justifications, 3NF Analysis, and Key Choices

### `manufacturers`
- **Purpose:** Stores pharmaceutical manufacturers that produce medicines stocked by the pharmacy.
- **3NF Normalization:** `manufacturer_id` is the primary key; `manufacturer_name` and `is_active` describe only the manufacturer itself, with no repeating groups or non-key transitive dependencies.
- **Keys & Uniqueness:** Surrogate `BIGINT` identity key (`pk_manufacturers`) avoids relying on company name edits; `uq_manufacturers_manufacturer_name` prevents duplicate manufacturer records.

### `dosage_forms`
- **Purpose:** Stores standardized pharmaceutical forms (such as tablets, capsules, syrups, or injections).
- **3NF Normalization:** `dosage_form_id` is the primary key; `dosage_form_name` depends solely on `dosage_form_id` with no partial or transitive dependencies.
- **Keys & Uniqueness:** Surrogate `BIGINT` identity key (`pk_dosage_forms`) keeps foreign keys compact and stable; `uq_dosage_forms_dosage_form_name` prevents duplicate form names.

### `ingredients`
- **Purpose:** Stores active pharmaceutical ingredients used in medicine formulations.
- **3NF Normalization:** `ingredient_id` is the primary key; `ingredient_name` is a single atomic attribute dependent only on `ingredient_id`.
- **Keys & Uniqueness:** Surrogate `BIGINT` identity key (`pk_ingredients`) supports clean joins and renaming without breaking references; `uq_ingredients_ingredient_name` prevents duplicate ingredients.

### `medicines`
- **Purpose:** Stores specific medicine brand formulations and overall unit stock/reorder thresholds.
- **3NF Normalization:** `brand_id` is the primary key; manufacturer and dosage form details live in their own tables via foreign keys (`manufacturer_id`, `dosage_form_id`), eliminating transitive dependencies on manufacturer or dosage form attributes.
- **Keys & Uniqueness:** Surrogate `BIGINT` identity key (`pk_medicines`) uniquely identifies each medicine record; `uq_medicines_brand_spec` on `(brand_name, strength, dosage_form_id, manufacturer_id)` prevents duplicate identical formulations.

### `medicine_ingredients`
- **Purpose:** Junction (associative) table resolving the many-to-many relationship between `medicines` and `ingredients`.
- **3NF Normalization:** Every non-key attribute (`strength_per_unit`) describes the specific ingredient contribution within that medicine formulation (full key dependency on `(brand_id, ingredient_id)`), removing repeating ingredient columns from `medicines`.
- **Keys & Uniqueness:** Composite primary key (`pk_medicine_ingredients`) on `(brand_id, ingredient_id)` ensures an ingredient is mapped once per medicine formulation; each component also has its own foreign key.

### `medicine_packages`
- **Purpose:** Stores sellable/stockable packaging formats, pricing, package stock counts, and expiration dates for each medicine.
- **3NF Normalization:** `package_id` is the primary key; `brand_id` links to `medicines`, while `package_label`, `pack_size_desc`, `unit_price`, `pack_price`, `package_stock_qty`, and `expiry_date` describe that specific package variant without repeating medicine catalog attributes.
- **Keys & Uniqueness:** Surrogate `BIGINT` identity key (`pk_medicine_packages`) simplifies child references and updates; `uq_medicine_packages_variant` on `(brand_id, package_label, pack_size_desc)` prevents duplicate package definitions for the same medicine.

---

## 2. Column-Level Data Dictionary

### `manufacturers`

| Column | Data Type | Null? | Constraint | Why / Description |
| :--- | :--- | :--- | :--- | :--- |
| `manufacturer_id` | `BIGINT` | No | `pk_manufacturers` (Identity) | Unique system-generated identifier for each manufacturer. |
| `manufacturer_name` | `VARCHAR(120)` | No | `NOT NULL`, `uq_manufacturers_manufacturer_name` | Official name of the pharmaceutical manufacturer; must be unique and present. |
| `is_active` | `BOOLEAN` | No | `NOT NULL`, `DEFAULT TRUE` | Indicates whether the manufacturer is currently active (`TRUE` by default). |

### `dosage_forms`

| Column | Data Type | Null? | Constraint | Why / Description |
| :--- | :--- | :--- | :--- | :--- |
| `dosage_form_id` | `BIGINT` | No | `pk_dosage_forms` (Identity) | Unique system-generated identifier for each dosage form. |
| `dosage_form_name` | `VARCHAR(60)` | No | `NOT NULL`, `uq_dosage_forms_dosage_form_name` | Standardized dosage form label (e.g., Tablet, Syrup) without duplicates. |

### `ingredients`

| Column | Data Type | Null? | Constraint | Why / Description |
| :--- | :--- | :--- | :--- | :--- |
| `ingredient_id` | `BIGINT` | No | `pk_ingredients` (Identity) | Unique system-generated identifier for each active ingredient. |
| `ingredient_name` | `VARCHAR(120)` | No | `NOT NULL`, `uq_ingredients_ingredient_name` | Active ingredient name; enforced unique to avoid duplicate entries. |

### `medicines`

| Column | Data Type | Null? | Constraint | Why / Description |
| :--- | :--- | :--- | :--- | :--- |
| `brand_id` | `BIGINT` | No | `pk_medicines` (Identity) | Unique system-generated primary key for each medicine formulation. |
| `brand_name` | `VARCHAR(120)` | No | `NOT NULL`, part of `uq_medicines_brand_spec` | Commercial or brand name of the medicine. |
| `medicine_type` | `VARCHAR(50)` | No | `NOT NULL` | Classification of the medicine (e.g., OTC, Prescription, Generic). |
| `strength` | `VARCHAR(50)` | No | `NOT NULL`, part of `uq_medicines_brand_spec` | Potency/strength of the medicine (e.g., `500mg`, `250mg/5ml`). |
| `stock_qty` | `INTEGER` | No | `NOT NULL`, `DEFAULT 0`, `ck_medicines_stock_qty` (`>= 0`) | Current unit stock available; defaults to `0` and cannot be negative. |
| `reorder_level` | `INTEGER` | No | `NOT NULL`, `DEFAULT 10`, `ck_medicines_reorder_level` (`>= 0`) | Minimum unit threshold before restocking is needed; defaults to `10`. |
| `manufacturer_id` | `BIGINT` | No | `NOT NULL`, `fk_medicines_manufacturer`, part of `uq_medicines_brand_spec` | References `manufacturers(manufacturer_id)` to identify who makes the medicine. |
| `dosage_form_id` | `BIGINT` | No | `NOT NULL`, `fk_medicines_dosage_form`, part of `uq_medicines_brand_spec` | References `dosage_forms(dosage_form_id)` to record physical form. |

### `medicine_ingredients`

| Column | Data Type | Null? | Constraint | Why / Description |
| :--- | :--- | :--- | :--- | :--- |
| `brand_id` | `BIGINT` | No | `pk_medicine_ingredients`, `fk_medicine_ingredients_medicine` | References `medicines(brand_id)` as part of the composite primary key. |
| `ingredient_id` | `BIGINT` | No | `pk_medicine_ingredients`, `fk_medicine_ingredients_ingredient` | References `ingredients(ingredient_id)` as part of the composite primary key. |
| `strength_per_unit` | `VARCHAR(50)` | Yes | Optional attribute | Optional ingredient strength/amount per unit when specified for a formulation. |

### `medicine_packages`

| Column | Data Type | Null? | Constraint | Why / Description |
| :--- | :--- | :--- | :--- | :--- |
| `package_id` | `BIGINT` | No | `pk_medicine_packages` (Identity) | Unique system-generated primary key for each medicine package record. |
| `brand_id` | `BIGINT` | No | `NOT NULL`, `fk_medicine_packages_medicine`, part of `uq_medicine_packages_variant` | References `medicines(brand_id)` so each package belongs to a medicine. |
| `package_label` | `VARCHAR(80)` | No | `NOT NULL`, part of `uq_medicine_packages_variant` | Packaging type label (e.g., Blister Pack, Bottle, Box). |
| `pack_size_desc` | `VARCHAR(80)` | No | `NOT NULL`, part of `uq_medicine_packages_variant` | Human-readable pack quantity/volume description (e.g., `10 tablets`). |
| `unit_price` | `NUMERIC(10,2)` | No | `NOT NULL`, `ck_medicine_packages_unit_price` (`> 0`) | Price per single unit; must be strictly positive. |
| `pack_price` | `NUMERIC(10,2)` | No | `NOT NULL`, `ck_medicine_packages_pack_price` (`> 0`), `ck_medicine_packages_price_order` (`>= unit_price`) | Price for the full package; must be positive and at least `unit_price`. |
| `package_stock_qty` | `INTEGER` | No | `NOT NULL`, `DEFAULT 0`, `ck_medicine_packages_stock_qty` (`>= 0`) | Number of packages currently in stock; defaults to `0` and cannot be negative. |
| `expiry_date` | `DATE` | Yes | Optional date | Expiration date of the package batch when tracked for stock monitoring. |

---

## 3. Referential Actions & Foreign-Key Decision Table (Task 4)

### Rule Support & Behavior Summary

| Rule | Oracle Support | What Happens When the Parent Changes | When and Why to Apply It |
| :--- | :--- | :--- | :--- |
| `ON DELETE CASCADE` | Supported | Deleting a parent row automatically deletes matching child rows. | Use when child rows cannot meaningfully exist without the parent row (e.g., package variants or medicine-ingredient links of a deleted medicine). |
| `ON DELETE SET NULL` | Supported (FK column must be nullable) | Deleting a parent row sets the referencing nullable FK column in child rows to `NULL`. | Use when a child record should be preserved even if an optional/removable reference is deleted, provided the FK column allows `NULL`. |
| `NO ACTION` / `RESTRICT` | `NO ACTION` is default (`RESTRICT` is in PostgreSQL/MySQL) | Rejects deleting the parent row while dependent child rows still exist. | Use to protect master/reference records or prevent accidental deletion of items still referenced by active data. |
| `ON UPDATE CASCADE` | Not supported in Oracle (available in PostgreSQL, MySQL, SQL Server) | Updating a parent primary/unique key automatically updates matching FK values in child tables. | Avoid relying on cascading key updates; use immutable surrogate keys so primary key values never need to change. |

### Foreign-Key Decision Table

| Foreign Key Name | Child Table | Parent Table | Rule Chosen | Why This Rule |
| :--- | :--- | :--- | :--- | :--- |
| `fk_medicines_manufacturer` | `medicines` | `manufacturers` | `ON DELETE RESTRICT` (`NO ACTION` equivalent) | Prevents deleting a manufacturer while medicines still reference it. |
| `fk_medicines_dosage_form` | `medicines` | `dosage_forms` | `ON DELETE RESTRICT` (`NO ACTION` equivalent) | Prevents removing a dosage form still assigned to medicines. |
| `fk_medicine_ingredients_medicine` | `medicine_ingredients` | `medicines` | `ON DELETE CASCADE` | Ingredient mappings for a specific medicine formulation should be removed if that medicine entry is deleted. |
| `fk_medicine_ingredients_ingredient` | `medicine_ingredients` | `ingredients` | `ON DELETE RESTRICT` (`NO ACTION` equivalent) | Blocks deleting an active ingredient still linked to medicine formulations. |
| `fk_medicine_packages_medicine` | `medicine_packages` | `medicines` | `ON DELETE CASCADE` | Package records tied to a specific medicine entry belong to that parent medicine when deleted. |

**Handling Key Updates (Without `ON UPDATE CASCADE`):** Because `ON UPDATE CASCADE` is not supported in Oracle (and we keep primary keys stable), all primary keys use surrogate `BIGINT` identity values that are never updated in normal operations. If a business attribute or referenced key ever needs adjustment, it is updated directly on its own column or inside an explicit transaction without changing immutable primary keys.