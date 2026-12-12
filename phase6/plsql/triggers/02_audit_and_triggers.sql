 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: Smart Pharmacy Medicine Stock Management System (C_28806_Ihirwe_healthcare_DB)
 * Object:       02_phase6_audit_and_triggers (Audit Logger, Simple Triggers, Compound Trigger)

SET search_path TO healthcare, public;

CREATE EXTENSION IF NOT EXISTS dblink;

CREATE OR REPLACE PROCEDURE healthcare.prc_write_audit_log(
    p_table_name    VARCHAR,
    p_operation     VARCHAR,
    p_result_status VARCHAR,
    p_reason_msg    TEXT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_sql TEXT;
BEGIN
    v_sql := format(
        'INSERT INTO healthcare.audit_log (db_user, event_ts, table_name, operation, result_status, reason_msg) '
        'VALUES (%L, CLOCK_TIMESTAMP(), %L, %L, %L, %L)',
        CURRENT_USER,
        p_table_name,
        p_operation,
        p_result_status,
        p_reason_msg
    );

    -- Autonomous-style loopback commit so DENIED logs survive ROLLBACK
    BEGIN
        PERFORM dblink_exec(
            format('dbname=%s user=%s', current_database(), current_user),
            v_sql
        );
    EXCEPTION WHEN OTHERS THEN
        INSERT INTO healthcare.audit_log (db_user, event_ts, table_name, operation, result_status, reason_msg)
        VALUES (CURRENT_USER, CLOCK_TIMESTAMP(), p_table_name, p_operation, p_result_status, p_reason_msg);
    END;
END;
$$;

-- Simple Statement Trigger Function (blocks weekday/holiday DML before execution)
CREATE OR REPLACE FUNCTION healthcare.trg_fn_simple_guard()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_restricted BOOLEAN;
    v_reason     TEXT;
BEGIN
    SELECT r.is_restricted, r.restriction_reason
    INTO v_restricted, v_reason
    FROM healthcare.fn_is_restricted_day(CURRENT_DATE) r;

    IF v_restricted THEN
        CALL healthcare.prc_write_audit_log(TG_TABLE_NAME, TG_OP, 'DENIED', v_reason);
        RAISE EXCEPTION '%', v_reason USING ERRCODE = 'P0001';
    END IF;

    CALL healthcare.prc_write_audit_log(
        TG_TABLE_NAME,
        TG_OP,
        'ALLOWED',
        format('ALLOWED: %s on %s permitted on %s.', TG_OP, TG_TABLE_NAME, CURRENT_DATE)
    );
    RETURN NULL;
END;
$$;

-- Compound-Style Trigger Pair (Before Statement + Before Row + After Statement)
CREATE OR REPLACE FUNCTION healthcare.trg_fn_compound_before_stmt()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    PERFORM set_config('healthcare.row_count', '0', true);
    RETURN NULL;
END;
$$;

CREATE OR REPLACE FUNCTION healthcare.trg_fn_compound_before_row()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_cnt INT := COALESCE(NULLIF(current_setting('healthcare.row_count', true), '')::INT, 0) + 1;
BEGIN
    PERFORM set_config('healthcare.row_count', v_cnt::TEXT, true);
    RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
END;
$$;

CREATE OR REPLACE FUNCTION healthcare.trg_fn_compound_after_stmt()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_cnt INT := COALESCE(NULLIF(current_setting('healthcare.row_count', true), '')::INT, 0);
BEGIN
    CALL healthcare.prc_write_audit_log(
        TG_TABLE_NAME,
        TG_OP,
        'ALLOWED',
        format('COMPOUND SUMMARY: %s affected %s row(s) on %s.', TG_OP, v_cnt, TG_TABLE_NAME)
    );
    RETURN NULL;
END;
$$;

-- Attach triggers to protected tables (medicines and medicine_batches)
DROP TRIGGER IF EXISTS trg_medicines_simple_guard ON healthcare.medicines;
CREATE TRIGGER trg_medicines_simple_guard
    BEFORE INSERT OR UPDATE OR DELETE ON healthcare.medicines
    FOR EACH STATEMENT
    EXECUTE FUNCTION healthcare.trg_fn_simple_guard();

DROP TRIGGER IF EXISTS trg_medicines_cmp_bs ON healthcare.medicines;
CREATE TRIGGER trg_medicines_cmp_bs
    BEFORE INSERT OR UPDATE OR DELETE ON healthcare.medicines
    FOR EACH STATEMENT
    EXECUTE FUNCTION healthcare.trg_fn_compound_before_stmt();

DROP TRIGGER IF EXISTS trg_medicines_cmp_br ON healthcare.medicines;
CREATE TRIGGER trg_medicines_cmp_br
    BEFORE INSERT OR UPDATE OR DELETE ON healthcare.medicines
    FOR EACH ROW
    EXECUTE FUNCTION healthcare.trg_fn_compound_before_row();

DROP TRIGGER IF EXISTS trg_medicines_cmp_as ON healthcare.medicines;
CREATE TRIGGER trg_medicines_cmp_as
    AFTER INSERT OR UPDATE OR DELETE ON healthcare.medicines
    FOR EACH STATEMENT
    EXECUTE FUNCTION healthcare.trg_fn_compound_after_stmt();
