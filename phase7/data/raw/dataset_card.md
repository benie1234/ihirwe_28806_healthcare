Dataset Card — Pharmacy Medicine Dataset (`medicine.csv`)

 1. Dataset Overview
 2. Source Link: https://www.kaggle.com/datasets/ahmedshahriarsakib/assorted-medicine-dataset-of-bangladesh
License: [Insert license from source, e.g., Open / Educational Use — verify on source page]
Format:CSV (`medicine.csv`)
Size: 384,523 bytes (~375.5 KiB / 384.5 KB); 17,417 total rows (1,154 populated records; ≥ 500 required) across 10 columns
Date Collected: [Insert date collected, e.g., November 2026]
What One Record Represents: Each populated record represents a medicine brand listing, detailing its brand ID, brand name, medicine type (`allopathic` or `herbal`), slug, dosage form, generic active ingredient(s), strength, manufacturer, and packaging/price information.
Anonymization & Raw File Integrity: Stored untouched at `data/raw/medicine.csv` (never edited). The dataset contains pharmaceutical catalog attributes rather than personal data (no personal names, phone numbers, or national/patient ID numbers).

 2. Data Quality Assessment 
Completely Blank Rows: 16,263 rows have all 10 columns empty/null.
Duplicate Rows: 16,262 duplicate rows across all 17,417 rows (driven by empty rows); 0 duplicate rows among the 1,154 populated rows.
Missing Values (among the 1,154 populated rows):
generic: 1 missing
strength: 117 missing
Package Size: 343 missing
  
 `brand id`, `brand name`, `type`, `slug`, `dosage form`, `manufacturer`, `package container`: 0 missing
Structural & Formatting Issues (to be addressed in Phase IV):
  - `brand id` appears as a floating-point number (e.g., `4077.0`) rather than an integer.
  - `package container` and `Package Size` combine container labels, pack sizes, and currency values (`৳`) inside text strings.
  - High variety in `dosage form` (61 unique values) and `generic` (450 unique values, including multi-ingredient combinations with `+` and bracketed notes).

Repeated values → Separate tables:

manufacturer (129 unique values such as ACME Laboratories Ltd.) repeats across many rows and becomes its own Manufacturers table.

dosage form (61 unique values such as Syrup, Tablet, Injection) repeats across medicines and becomes its own Dosage Forms table.

Lists / multi-item entries → Child tables:

generic often contains multiple active ingredients combined with + (such as Betacarotene + Vitamin C + Vitamin E or Dextromethorphan + Pseudoephedrine + Triprolidine), representing a list/combination of ingredients rather than a single atomic value.

package container and Package Size group unit/vial prices and pack sizes/prices (such as a single unit price alongside a 5's pack or 30's pack) inside text strings, making each packaging/pricing option a child record of the medicine.

Many-to-many relationship → Junction table:

Each Medicine can include many active Ingredients, and each Ingredient can appear in many Medicines. Resolving this M:N relationship creates a Medicine–Ingredients junction table.

3. Proposed Entities (6 Related Tables)
Here is a 6-table relational breakdown for your pharmacy catalog design:

MANUFACTURERS — Stores each pharmaceutical manufacturer once (manufacturer name, contact/details) so it is not repeated on every medicine row.

DOSAGE_FORMS — Stores each standardized dosage form once (such as Tablet, Capsule, Syrup, Injection).

1. UNF (Unnormalized Form) — Real Rows from medicine.csv
In UNF, rows contain blank records, multi-value strings



