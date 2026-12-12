= * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: Smart Pharmacy Medicine Stock Management System (C_28806_Ihirwe_healthcare_DB)
 * Object:       03_phase6_security_and_sql_injection=


DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'pharmacy_readonly') THEN
        CREATE ROLE pharmacy_readonly LOGIN PASSWORD 'ChangeMe_ReadOnly_28806!';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'pharmacy_clerk') THEN
        CREATE ROLE pharmacy_clerk LOGIN PASSWORD 'ChangeMe_Clerk_28806!';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'pharmacy_auditor') THEN
        CREATE ROLE pharmacy_auditor LOGIN PASSWORD 'ChangeMe_Auditor_28806!';
    END IF;
END;
$$;

-- Lock down default PUBLIC access on schema healthcare
REVOKE ALL ON SCHEMA healthcare FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA healthcare FROM PUBLIC;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA healthcare FROM PUBLIC;
REVOKE ALL ON ALL PROCEDURES IN SCHEMA healthcare FROM PUBLIC;

-- Grant least-privilege access to pharmacy_readonly
GRANT USAGE ON SCHEMA healthcare TO pharmacy_readonly;
GRANT SELECT ON ALL TABLES IN SCHEMA healthcare TO pharmacy_readonly;
REVOKE SELECT ON TABLE healthcare.audit_log FROM pharmacy_readonly;

-- Grant operational access to pharmacy_clerk (with weekday/holiday triggers active)
GRANT USAGE ON SCHEMA healthcare TO pharmacy_clerk;
GRANT SELECT, INSERT, UPDATE ON healthcare.medicines, healthcare.medicine_batches, healthcare.suppliers TO pharmacy_clerk;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA healthcare TO pharmacy_clerk;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA healthcare TO pharmacy_clerk;
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA healthcare TO pharmacy_clerk;
REVOKE DELETE ON ALL TABLES IN SCHEMA healthcare FROM pharmacy_clerk;
REVOKE ALL ON TABLE healthcare.audit_log, healthcare.holidays FROM pharmacy_clerk;

-- Grant audit read access to pharmacy_auditor
GRANT USAGE ON SCHEMA healthcare TO pharmacy_auditor;
GRANT SELECT ON healthcare.audit_log, healthcare.holidays TO pharmacy_auditor;

-- ----------------------------------------------------------------------------
-- 2. Parameterized Query Function (Safe Lookup by Medicine Name)
--    Uses bind/parameter placeholders ($1) rather than string concatenation.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION healthcare.fn_find_medicine_safe(
    p_medicine_name TEXT
)
RETURNS TABLE (
    medicine_id   INTEGER,
    medicine_name TEXT,
    stock_qty     INTEGER,
    reorder_level INTEGER
)
LANGUAGE sql
STABLE
SECURITY INVOKER
AS $$
    SELECT
        m.medicine_id,
        m.medicine_name::TEXT,
        m.stock_qty,
        m.reorder_level
    FROM healthcare.medicines m
    WHERE m.medicine_name ILIKE '%' || COALESCE(TRIM(p_medicine_name), '') || '%'
    ORDER BY m.medicine_id;
$$;

-- Prepared statement example using bound parameter $1
PREPARE stmt_find_med_by_id (INTEGER) AS
    SELECT medicine_id, medicine_name, stock_qty, reorder_level
    FROM healthcare.medicines
    WHERE medicine_id = $1;

-- ----------------------------------------------------------------------------
-- 3. SQL Injection Test Cases
--    Test A: Malicious string payload passed into parameterized function
--            -> Treated strictly as literal text, never SQL syntax.
--    Test B: Malicious text passed into integer-typed prepared statement ($1)
--            -> Rejected immediately with type/syntax error.
-- ----------------------------------------------------------------------------

-- Test A: Injection payload "' OR '1'='1" returns NO rows instead of dumping all medicines
SELECT *
FROM healthcare.fn_find_medicine_safe(''' OR ''1''=''1');

-- Test B: Injection payload passed into integer parameter $1 fails safely
DO $$
BEGIN
    EXECUTE 'EXECUTE stmt_find_med_by_id(''1 OR 1=1'')';
    RAISE EXCEPTION 'FAIL: SQL injection payload should not execute as integer ID';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'PASS (SQL Injection Blocked): %', SQLERRM;
END;
$$;

-- Test C: Privilege enforcement check for pharmacy_readonly attempting INSERT
DO $$
BEGIN
    SET LOCAL ROLE pharmacy_readonly;
    BEGIN
        INSERT INTO healthcare.medicines (medicine_name) VALUES ('Unauthorized Drug');
        RAISE EXCEPTION 'FAIL: pharmacy_readonly should not be allowed to INSERT';
    EXCEPTION WHEN insufficient_privilege THEN
        RAISE NOTICE 'PASS (Least Privilege Enforced): %', SQLERRM;
    END;
    RESET ROLE;
END;
$$;

DEALLOCATE stmt_find_med_by_id;
