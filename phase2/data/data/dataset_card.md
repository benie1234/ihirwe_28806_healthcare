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

MEDICINES — Stores each medicine brand listing (brand_id, brand name, medicine type like allopathic or herbal, slug, strength), referencing MANUFACTURERS and DOSAGE_FORMS.

INGREDIENTS — Stores each individual active generic ingredient/compound so multi-ingredient formulas can be modeled cleanly.

MEDICINE_INGREDIENTS (Junction Table) — Resolves the many-to-many relationship between MEDICINES and INGREDIENTS by linking each medicine to its constituent ingredients.

PACKAGE_OPTIONS (Child Table) — Stores each individual container type, pack size, and price entry associated with a MEDICINES record instead of bundling multiple prices into one string.
4.UNF
brand id,brand name,type,slug,dosage form,generic,strength,manufacturer,package container,Package Size
4077.0,A-Cold,allopathic,a-coldsyrup4-mg5-ml,Syrup,Bromhexine Hydrochloride,4 mg/5 ml,ACME Laboratories Ltd.,100 ml bottle: ৳ 40.12,(blank)
6174.0,A-Clox,allopathic,a-cloxinjection500-mgvial,Injection,Cloxacillin Sodium,500 mg/vial,ACME Laboratories Ltd.,"500 mg vial: ৳ 28.43,(5's pack: ৳ 142.15),",(5's pack: ৳ 142.15)
14006.0,A-Care,allopathic,a-caretablet6-mg200-mg50-mg,Tablet,Betacarotene + Vitamin C + Vitamin E,6 mg+200 mg+50 mg,Asiatic Laboratories Ltd.,"Unit Price: ৳ 2.50,(20's pack: ৳ 50.00),",(20's pack: ৳ 50.00)
14399.0,A-Cal D,allopathic,a-cal-dtablet500-mg200-iu,Tablet,Calcium Carbonate [Elemental source] + Vitamin D3,500 mg+200 IU,ACME Laboratories Ltd.,"Unit Price: ৳ 6.50,(15's pack: ৳ 97.50),,Unit Price: ৳ 6.50,(30's pack: ৳ 195.00),","(15's pack: ৳ 97.50),(30's pack: ৳ 195.00)"
1NF
brand_id,package_option,pack_price,brand_name,type,slug,dosage_form,ingredient_name,strength,manufacturer
4077,100 ml bottle,40.12,A-Cold,allopathic,a-coldsyrup4-mg5-ml,Syrup,Bromhexine Hydrochloride,4 mg/5 ml,ACME Laboratories Ltd.
6174,500 mg vial,28.43,A-Clox,allopathic,a-cloxinjection500-mgvial,Injection,Cloxacillin Sodium,500 mg/vial,ACME Laboratories Ltd.
6174,5's pack,142.15,A-Clox,allopathic,a-cloxinjection500-mgvial,Injection,Cloxacillin Sodium,500 mg/vial,ACME Laboratories Ltd.
14006,Unit (Tablet),2.50,A-Care,allopathic,a-caretablet6-mg200-mg50-mg,Tablet,Betacarotene,6 mg+200 mg+50 mg,Asiatic Laboratories Ltd.
14006,20's pack,50.00,A-Care,allopathic,a-caretablet6-mg200-mg50-mg,Tablet,Vitamin C,6 mg+200 mg+50 mg,Asiatic Laboratories Ltd.
2NF
brand_id,brand_name,type,slug,dosage_form,strength,manufacturer
4077,A-Cold,allopathic,a-coldsyrup4-mg5-ml,Syrup,4 mg/5 ml,ACME Laboratories Ltd.
6174,A-Clox,allopathic,a-cloxinjection500-mgvial,Injection,500 mg/vial,ACME Laboratories Ltd.
14006,A-Care,allopathic,a-caretablet6-mg200-mg50-mg,Tablet,6 mg+200 mg+50 mg,Asiatic Laboratories Ltd.
14399,A-Cal D,allopathic,a-cal-dtablet500-mg200-iu,Tablet,500 mg+200 IU,ACME Laboratories Ltd.
3NF
manufacturer_id,manufacturer_name
1,ACME Laboratories Ltd.
2,Asiatic Laboratories Ltd.
dosage_form_id,dosage_form_name
1,Syrup
2,Injection
3,Tablet
MEDICINES (PK: brand_id, FK: dosage_form_id, manufacturer_id)
brand_id,brand_name,type,slug,dosage_form_id,strength,manufacturer_id
4077,A-Cold,allopathic,a-coldsyrup4-mg5-ml,1,4 mg/5 ml,1
6174,A-Clox,allopathic,a-cloxinjection500-mgvial,2,500 mg/vial,1
14006,A-Care,allopathic,a-caretablet6-mg200-mg50-mg,3,6 mg+200 mg+50 mg,2
14399,A-Cal D,allopathic,a-cal-dtablet500-mg200-iu,3,500 mg+200 IU,1


