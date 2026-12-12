Smart Pharmacy Medicine Stock Management System

1. Project Identity
  Project Title: Smart Pharmacy Medicine Stock Management System
  Author: Ihirwe Benie
  Student ID: 28806
  Group: C
  Database / PDB Name: C_28806_Ihirwe_healthcare_DB, Schema: healthcare, Admin User: benie_admin
  GitHub Repository: https://github.com/benie1234/ihirwe_28806_healthcare


2. Problem Statement and Objectives

# Problem Statement
Pharmacies and healthcare dispensaries often experience stockouts of essential medicines, risk dispensing expired batches, and rely on manual or fragmented stock updates that introduce errors in reorder thresholds and batch quantities. Without automated expiry checks, strict DML controls, and audit logging, staff cannot easily prevent shortages or trace restricted inventory changes.

# Main Objective
Design, implement, secure, and demonstrate a normalized relational database and interactive stock management system (`C_28806_Ihirwe_healthcare_DB`) that tracks medicines, batch quantities, expiry dates, suppliers, and reorder levels while enforcing business rules, auditability, and role-based security.

# Specific Objectives
1. Model core pharmacy entities in Third Normal Form (3NF) and document the structure with an ERD and data dictionary.
2. Map pharmacy stock intake, dispensing, expiry quarantine, and reorder workflows using business process swimlane diagrams.
3. Implement reusable procedures, functions, package-style modules, cursors, and window-function analytics for inventory decisions.
4. Enforce weekday (Monday–Friday) and upcoming-month holiday DML restrictions via triggers while recording `ALLOWED` and `DENIED` audit trail entries.
5. Apply least-privilege database roles and parameterized queries to prevent unauthorized access and SQL injection.
6. Deliver a live interactive innovation tool connected to the database, an end-to-end data pipeline diagram, and a 10-slide final presentation.

# Data Source
- Source Link: https://www.kaggle.com/datasets/ahmedshahriarsakib/assorted-medicine-dataset-of-bangladesh
- Licence:** Academic / Capstone Coursework Dataset (Educational Use)
- Size: 10000 records (stored in data/raw/
- Dataset Documentation: See phase2/data/data/dataset_card.md for schema fields, data quality checks, and cleaning rules.

# Business Process (Phase I)
- Modeling Tool Used: draw.io
  Published Diagram Link: https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&highlight=0000ff&edit=_blank&layers=1&nav=1&dark=auto#R%3Cmxfile%3E%3Cdiagram%20name%3D%22Page-1%22%20id%3D%22P83WyuZRyXwUhh1xdG04%22%3E7VxJc6M4FP41PnYKEBD7mKW3qu6a1OQwPUcFFKMORrQQsT2%2FfiQ2g7CDIAiTTucS9ACB3%2FveLrEAN5vdZwrj4DvxUbiwDH%2B3ALcLy7KMpcX%2FCco%2Bp7hLMyesKfZzUo1wj%2F9DBdEoqCn2UdK4kBESMhw3iR6JIuSxBg1SSrbNyx5J2HxqDNeoRbj3YNim%2FoN9FuTUpWMc6F8QXgflk02jOLOB5cUFIQmgT7Y1Evi4ADeUEJYfbXY3KBTMK%2FmS3%2FfpxNnqxSiKmMoN39f3sRv%2FtJL07q9P1vPXm%2BTB%2BXBkloKUsH3JA0rSyEdiGmMBrrcBZug%2Bhp44u%2BVS57SAbUI%2BMvlhfvczDNPi7u%2FIx5yfnJhGmO3FG0XP%2FGmE7jM2RZyFG%2FF0%2FhqUeChJiikQZWhXe6fiZ31GZINYdnNQ47xbsHlbk1LJ%2BgqN%2BXDfhBgsILKuJj5wkR8UjOzB1Mt8XuS3oNXmMkmph16Yy2pJQ0x7XwwJZQFZkwiGHw%2FU66a8Dtd8IyQupPQTMbYvtA2mjDRl6KNHmIbsG3xA4TX0ntbZjDckJJRfkavMdSjO3kHfx9E6e5Rl2JX8GaRrxF74XaCFk%2BMipiiEDD83GTm6xCwVNeDzcKuDulWAa3qMvkYJt1wFBSZxbpwe8U4Ipq0lV%2F4GR5lxE%2B%2BB6COhm7H0wG3ifqUL96CfMTG7OVlcfIco5q%2BI6Ckbc8%2BI98RJIXpGYSLcQYAEYRz%2BXTbNyAenwc7KrIzOT3dEOwLacI78K%2BEg%2BcgLYZJg7yjvCyvyGpOAdpj9KGYVx%2F8Wc4rj2119sC8HEeffj%2Fogu%2BfCKYeH27JReZ%2Bi8VkqGp86LkqPf9Qg1cDiNMFiXIDT6MieyIUA97ULYoIjljRd%2BZ2gHSZdSo5M1ugcDcVNL8xjyh5RnijnZGuiDM0Vn4YDfKlkMAKyeUiTIWa3JWYYCU6jXYwpRzaPSmnKgfppkKFYHgk4mrJfSdx1dRkK01BhZAf7un3ULeeWMK4x9p6EhvNfEgkuBvxfmBMy97WG9EEYBM5fnMQkEcHfAAZfdlrilWSJl9oYbPYwxecwsRMYtAEG7ITVAU29sGxDElA%2BY7%2B7%2Bxs%2FeSIZPZqNn3n%2BoHMLE4ZKrfVIGIrrRw46j9tCoE9VwR9VPamqbSUwVxer%2Bt9lU0zyjEMji5a8dSuXPXlo8QwxlzgO8xoHFMyAZVLHs5ehYUZVUDodZ1RyLwONl3DwOuVyVNjKfx5r8u8YexNGyRMqdSYikdCZRxyGEgmGeB0JteRPFBngtWCgqChdFSc22PeP1D1aEtqjYZUl0GncTLPDJ40nAPcNCyAiuvgveRfL0Mb%2F1Wu9S8FUPYl2mTabWtLmMmKZie%2BqpFxI3ZYLuqrOynY64KPZWZW%2BcpRCT%2Bn55lPpyeF3stajCL6SATMBny2BrzWFKvgcyXeYcjlRN%2FjUWkAjRkp%2FI0J94Uh01V3ApcRSbYUXSymHm6k71hcPATm11uaPLWfO%2FnhWFms0dylPNLm7HLMvsnyT3nImkBrNCcoZ7OSQWo4IqbNWl0pMHXDU3W2bAFNVN8y2jRea%2BIPqybYcQfWqJ4%2BG4VOvMRmGV0qeb8R6crWiyWyFLwsLrFYG%2FzsFr95Rh9OOOiRwgWWzHVR2h8Zf56DUbptp1KetCAPkdqe2IhhQirq1LDTJchcccZtHorFgLGUvttzd17a%2BBPRplczb6x1dL1JVwV5X9irhNpegS8LH4AbouctewO4Bv%2FOi6sJyfn9gOXIkJPfs3gyw%2FhQFVGUu9%2BUHy7wTPLpl3qcocCaZdzdY7N8THJZUkAVTG4RLFSy8u4DdlZbPaSuTgz7llTN7%2Bvfg6OXFOeCtOnqlkoeWRPAugHQDPSG0vJslfnSCkiTfyjROZlitKznBb6AtNSxzinH2HqzOqdpVQdR16iVR88JYjtGXtmfelx6aHcpGwp5Yt20lFzFmX%2Foqjinh46GN6SPr1TtKO0DbVizbGlF%2F7bPFzW%2B%2BQ%2BZIe%2B9s2WIrq%2BOqYyLd6vjqYs27yak7RTVU5q11LLpl%2FuqcepKl9N0ueor9fsNtQkusqvhw5e17U%2BNDaf%2Be1h0sC7EYBJiZE%2FiVYlrtZnlMQ5GU1843Dsdx79J2NFda9mTKedV47l0p8XlvBQ1H7pxp2wfh9NkP2BlenXMN0qwso6xArU8VKFtGubQ18VoM53yfQvgCI7%2B%2BOXcLM6MYkDQR%2FxvfW0n2CUMbfpDGPhQ7Accxi1XHupTGZNtjnD5RapdeOnP4ZgLPdpyyTlGULWzwdvIfWaNbVQRljZZTZ%2FlddGu00s63UVdXyQuqAJh4QZXrdvBcQW%2F58PCJq1wYhw%2BFgY%2F%2FAw%3D%3D%3C%2Fdiagram%3E%3C%2Fmxfile%3E#%7B%22pageId%22%3A%22P83WyuZRyXwUhh1xdG04%22%7D
- Local Artifacts: Stored in phase1, illustrating stock receiving, FEFO/expiry validation, dispensing, and reorder replenishment across pharmacy roles.


# Database Design (Phase II)
- Normalization: Normalized from Unnormalized Form (UNF) through 1NF, 2NF, and 3NF in (phase2/data/dataset_card.md)
- Entity-Relationship Diagram (ERD):

![Entity-Relationship Diagram]( phase2/data/data/ERD.jfif)


# How to Run (Step-by-Step Execution Order)
Run every script in order inside your database session (`C_28806_Ihirwe_healthcare_DB`) with `search_path` set to `healthcare, public`:

1. Provision Database / PDB & Schemas (`dataset/setup/`):
   - dataset/setup/01_create_pdb.sql  — Create database/PDB (`C_28806_Ihirwe_healthcare_DB`), tablespaces, and `benie_admin`.
   - dataset/setup/02_create_user.sql — used to support PDB
   - dataset/setup/03_tablespace.sql — this file is for creating filesystem directory storing the table space, and sorting the results alphabetically by tablespace name
   - dataset/setup/04_archieve_log.sql 
   - dataset/setup/05_verify.sql — Verify table row counts and constraints.
2. *Compile Procedures (`plsql/procedures/`):
   - `plsql/procedures/01_prc_receive_stock.sql` — Add received units to a batch and sync total medicine stock.
   - `plsql/procedures/02_prc_dispense_medicine.sql` — Dispense units from non-expired batches and validate available stock.
   - `plsql/procedures/03_prc_adjust_reorder_level.sql` — Update a medicine's reorder threshold and compute post-adjustment deficit.
   - `plsql/procedures/04_prc_quarantine_expired_batches.sql` — Scan expiring/expired batches with an explicit cursor and zero out quarantined stock.
3. **Compile Functions (`plsql/functions/`):**
   - `plsql/functions/01_fn_calc_reorder_deficit.sql` — Compute `GREATEST(reorder_level - stock_qty, 0)`.
   - `plsql/functions/02_fn_validate_stock_qty.sql` — Validate positive whole-number stock quantities.
   - `plsql/functions/03_fn_get_supplier_id.sql` — Resolve `supplier_id` from supplier name (case-insensitive trim match).
   - `plsql/functions/04_fn_calc_batch_value.sql` — Compute total batch value (`batch_qty * unit_price`).
4. **Compile Package Module (`plsql/packages/`):**
   - `plsql/packages/01_pkg_pharmacy_stock.sql` — Group stock receive, dispense, and reorder deficit subprograms with an internal recalculation helper.
5. **Run Analytics & Transaction Traces (`plsql/analytics/` & `trace/`):**
   - `plsql/analytics/01_supplier_stock_value_ranking.sql` through `04_reorder_urgency_ranking.sql` — Window-function reports (`RANK`, `DENSE_RANK`, `LAG`, `LEAD`, running `SUM`).
   - `plsql/analytics/05_trace_two_transactions.sql` — Compare single-row lookup/update vs. multi-row join/aggregation/window plans (saved in `trace/`).
6. **Deploy Triggers, Audit Logging & Security (`plsql/triggers/`):**
   - `plsql/triggers/01_phase6_tables_and_function.sql` — Create `holidays`, `audit_log`, and `fn_is_restricted_day`.
   - `plsql/triggers/02_phase6_audit_and_triggers.sql` — Create out-of-band audit logger (`prc_write_audit_log`), simple statement guard, and compound-style trigger pair.
   - `plsql/triggers/03_phase6_security_and_sql_injection.sql` — Configure least-privilege roles and parameterized lookup routines.
7. **Run Tests & Audit Queries (`tests/` & `queries/`):**
   - `tests/01_test_functions.sql` — Test normal, boundary, and invalid function inputs.
   - `tests/02_test_procedures_and_rollbacks.sql` — Test procedures and rollback safety.
   - `queries/01_audit_log_queries.sql` — Inspect `ALLOWED` and `DENIED` audit log records.


# PL/SQL, Triggers, Auditing and Security Summary
- Procedures & Functions:** Automate stock intake, FEFO/expiry-checked dispensing, reorder threshold adjustments, cursor-based expired batch quarantine, reorder deficit calculation, quantity validation, supplier lookup, and batch valuation.
- Package Grouping:** `01_pkg_pharmacy_stock.sql` encapsulates related stock operations alongside a private helper (`_pkg_pharmacy_stock_recalc_med_stock`) so medicine totals remain synchronized.
- Triggers & Audit Log:** `fn_is_restricted_day` blocks `INSERT`, `UPDATE`, and `DELETE` on weekdays (Monday–Friday) and public holidays in the upcoming month. Simple statement guards and compound-style statement/row triggers enforce the rule and log every attempt (`ALLOWED` or `DENIED`) in `healthcare.audit_log` via an out-of-band connection so denied attempts persist even after transaction rollback.
- Security Measures:** Enforces least-privilege roles (`pharmacy_readonly`, `pharmacy_clerk`, `pharmacy_auditor`) via `GRANT`/`REVOKE` and prevents SQL injection using parameterized queries (`$1` / `%s` bind parameters) instead of string concatenation.


# Innovation (Phase VII)
- What It Does: Connects live to `C_28806_Ihirwe_healthcare_DB` (`healthcare` schema) to provide an interactive dashboard and operational console showing tracked medicines, reorder deficits, expiring batches, and `ALLOWED`/`DENIED` audit log entries while keeping all business rules and triggers enforced inside the database.
- Tool Used: Python 3 with Streamlit and `psycopg2` / `pandas`.
- Documentation & Source Code: See innovation/README.md, innovation/app.py, and live screenshots in innovation/screenshots/.

# Data Pipeline, Challenges and Future Work (Task 3)

# End-to-End Data Pipeline
docs/pipeline/data_pipeline.png

1. **Data Source (Phases 0, II):** Raw pharmacy inventory, batch, and supplier files stored in `data/raw/` and documented in `data/dataset_card.md`.
2. **Quality Check & Design (Phase II):** Data quality profiling, UNF -> 3NF normalization, ERD (`docs/design/erd.png`), and data dictionary (`docs/design/data_dictionary.md`).
3. **Database Provisioning (Phase III):** Database/PDB (`C_28806_Ihirwe_healthcare_DB`), `benie_admin` user, and `healthcare` schema/tablespaces.
4. **Cleaning & Loading (Phase IV):** Data type casting, null/quantity cleansing, and normalized loading into `healthcare` tables.
5. **Business Logic & Analytics (Phase V):** Procedures, functions, `pkg_pharmacy_stock` routines, cursor batch quarantine, and window-function analytics.
6. **Rules, Security & Auditing (Phase VI):** Weekday and upcoming-month holiday triggers, least-privilege roles, SQL injection protection, and `audit_log`.
7. **Innovation Layer (Phase VII):** Live Streamlit application (`innovation/app.py`) reading views/tables and invoking approved database routines.
8. **Final Results (Phase VII):** Actionable reorder alerts, expiry risk rankings, compliance audit trails, and live 10-slide presentation defense.

# Challenges Faced and How They Were Solved
- Schema and Column Alignment Across Phases: Early scripts referenced slightly different column names across tables. Resolved by inspecting table metadata directly (`\d healthcare.medicine_batches`) and standardizing column names across all scripts.
- Isolating Mutating Tests from Live Data: Testing stock updates, reorder adjustments, and batch quarantines risked altering real inventory rows. Resolved by wrapping test runs in `BEGIN ... ROLLBACK;` blocks and verifying pre/post state equality on error paths.
- Persisting Denied Audit Logs Across Rollbacks: When a trigger raises an exception to block restricted DML, the enclosing transaction rolls back. Resolved by writing audit records through an out-of-band connection (`dblink_exec`) with a fallback path so `DENIED` records remain saved in `healthcare.audit_log`.
- Managing Credentials Safely: Avoided committing database passwords to GitHub by loading connection parameters via environment variables (`DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`) with `<your_password>` placeholders in documentation.

# Future Work
- Add automated scheduled jobs (`pg_cron` / `DBMS_SCHEDULER`) to send daily low-stock and near-expiry alerts to pharmacy managers.
- Extend role-based and row-level security policies to support multi-branch pharmacy dispensaries.
- Add automated regression test suites and benchmark index tuning under larger batch datasets.

# References (APA Format)
- Maniraguha, E. (2026). *Capstone database systems & PL/SQL engineering coursework materials*  Adventist University of Central Africa (AUCA).
- Oracle Corporation. (2024). *Oracle Database SQL language reference and PL/SQL language reference*. Oracle Help Center. https://docs.oracle.com/en/database/oracle/oracle-database/
- PostgreSQL Global Development Group. (2025). *PostgreSQL 18 documentation: SQL commands, PL/pgSQL procedural language, and triggers*. https://www.postgresql.org/docs/18/
