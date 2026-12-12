
 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: Smart Pharmacy Medicine Stock Management System (C_28806_Ihirwe_healthcare_DB)
 * Object:       prc_dispense_medicine

CREATE OR REPLACE PROCEDURE healthcare.prc_dispense_medicine (
    IN    p_batch_id      INTEGER,
    IN    p_dispense_qty  INTEGER,
    INOUT p_remaining_qty INTEGER,
    OUT   p_total_amount  NUMERIC,
    OUT   p_status_msg    TEXT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_medicine_id   INTEGER;
    v_current_qty   INTEGER;
    v_unit_price    NUMERIC;
    v_expiry_date   DATE;
    v_new_med_total INTEGER;
BEGIN
    IF p_batch_id IS NULL THEN
        RAISE EXCEPTION 'Batch ID is required and cannot be null.'
            USING ERRCODE = '22004';
    END IF;

    IF p_dispense_qty IS NULL OR p_dispense_qty <= 0 THEN
        RAISE EXCEPTION 'Dispense quantity must be a whole number greater than 0.'
            USING ERRCODE = '22023';
    END IF;

    SELECT medicine_id, batch_qty, unit_price, expiry_date
    INTO STRICT v_medicine_id, v_current_qty, v_unit_price, v_expiry_date
    FROM healthcare.medicine_batches
    WHERE batch_id = p_batch_id
    FOR UPDATE;

    IF v_expiry_date IS NOT NULL AND v_expiry_date < CURRENT_DATE THEN
        RAISE EXCEPTION 'Cannot dispense from expired batch % (expired on %).',
            p_batch_id, TO_CHAR(v_expiry_date, 'YYYY-MM-DD')
            USING ERRCODE = 'P0001';
    END IF;

    IF COALESCE(v_current_qty, 0) < p_dispense_qty THEN
        RAISE EXCEPTION 'Insufficient stock in batch % (available: %, requested: %).',
            p_batch_id, COALESCE(v_current_qty, 0), p_dispense_qty
            USING ERRCODE = 'P0001';
    END IF;

    UPDATE healthcare.medicine_batches
    SET batch_qty = batch_qty - p_dispense_qty
    WHERE batch_id = p_batch_id
    RETURNING batch_qty INTO p_remaining_qty;

    SELECT COALESCE(SUM(batch_qty), 0)
    INTO v_new_med_total
    FROM healthcare.medicine_batches
    WHERE medicine_id = v_medicine_id;

    UPDATE healthcare.medicines
    SET stock_qty = v_new_med_total
    WHERE medicine_id = v_medicine_id;

    p_total_amount := COALESCE(v_unit_price, 0) * p_dispense_qty;
    p_status_msg   := format(
        'SUCCESS: Dispensed %s units from batch %s (remaining batch qty: %s, total amount: %s).',
        p_dispense_qty, p_batch_id, p_remaining_qty, p_total_amount
    );

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_total_amount := 0;
        p_status_msg   := format('ERROR: No medicine batch found with ID %s.', p_batch_id);
        RAISE EXCEPTION '%', p_status_msg USING ERRCODE = 'P0002';
    WHEN OTHERS THEN
        p_total_amount := 0;
        p_status_msg   := format('ERROR: Dispense failed (%s).', SQLERRM);
        RAISE;
END;
$$;
