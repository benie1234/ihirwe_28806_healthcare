 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: Smart Pharmacy Medicine Stock Management System (C_28806_Ihirwe_healthcare_DB)
 * Object:       01_phase6_tables_and_function (HOLIDAYS, AUDIT_LOG, fn_is_restricted_day)

SET search_path TO healthcare, public;

CREATE TABLE IF NOT EXISTS healthcare.holidays (
    holiday_id   SERIAL PRIMARY KEY,
    holiday_date DATE NOT NULL UNIQUE,
    holiday_name VARCHAR(120) NOT NULL
);

CREATE TABLE IF NOT EXISTS healthcare.audit_log (
    audit_id      BIGSERIAL PRIMARY KEY,
    db_user       VARCHAR(100) NOT NULL DEFAULT CURRENT_USER,
    event_ts      TIMESTAMPTZ  NOT NULL DEFAULT CLOCK_TIMESTAMP(),
    table_name    VARCHAR(100) NOT NULL,
    operation     VARCHAR(10)  NOT NULL CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE')),
    result_status VARCHAR(10)  NOT NULL CHECK (result_status IN ('ALLOWED', 'DENIED')),
    reason_msg    TEXT         NOT NULL
);

-- Upcoming month window:
-- [start_of_next_month, start_of_month_after_next)
-- Automatically handles month-end and December -> January year rollover.
CREATE OR REPLACE FUNCTION healthcare.fn_is_restricted_day(
    p_check_date DATE DEFAULT CURRENT_DATE
)
RETURNS TABLE (
    is_restricted BOOLEAN,
    restriction_reason TEXT
)
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_eff_date         DATE := COALESCE(p_check_date, CURRENT_DATE);
    v_next_month_start DATE := (DATE_TRUNC('month', v_eff_date)::DATE + INTERVAL '1 month')::DATE;
    v_after_next_start DATE := (DATE_TRUNC('month', v_eff_date)::DATE + INTERVAL '2 months')::DATE;
    v_dow              INT  := EXTRACT(ISODOW FROM v_eff_date)::INT; -- 1=Mon .. 7=Sun
    v_holiday_name     TEXT;
BEGIN
    -- 1. Check weekday (Monday = 1 through Friday = 5)
    IF v_dow BETWEEN 1 AND 5 THEN
        is_restricted := TRUE;
        restriction_reason := format(
            'DENIED: %s (%s) is a weekday (Monday-Friday). DML is allowed only on weekends.',
            TO_CHAR(v_eff_date, 'YYYY-MM-DD'),
            TO_CHAR(v_eff_date, 'FMDay')
        );
        RETURN NEXT;
        RETURN;
    END IF;

    -- 2. Check if date falls within the upcoming calendar month and is in HOLIDAYS
    SELECT h.holiday_name
    INTO v_holiday_name
    FROM healthcare.holidays h
    WHERE h.holiday_date = v_eff_date
      AND h.holiday_date >= v_next_month_start
      AND h.holiday_date < v_after_next_start
    LIMIT 1;

    IF v_holiday_name IS NOT NULL THEN
        is_restricted := TRUE;
        restriction_reason := format(
            'DENIED: %s is a public holiday (%s) in the upcoming month (%s).',
            TO_CHAR(v_eff_date, 'YYYY-MM-DD'),
            v_holiday_name,
            TO_CHAR(v_next_month_start, 'YYYY-MM')
        );
        RETURN NEXT;
        RETURN;
    END IF;

    is_restricted := FALSE;
    restriction_reason := format('ALLOWED: %s is permitted.', TO_CHAR(v_eff_date, 'YYYY-MM-DD'));
    RETURN NEXT;
END;
$$;
