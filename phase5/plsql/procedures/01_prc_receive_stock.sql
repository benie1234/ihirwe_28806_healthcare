
 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: C_28806_Ihirwe_healthcare_DB
 * Object:       prc_receive_stock
 
CREATE OR REPLACE PROCEDURE healthcare.prc_receive_stock (
    IN    p_batch_id       INTEGER,
    IN    p_added_qty      INTEGER,
    INOUT p_new_unit_price NUMERIC,
    OUT   p_new_batch_qty  INTEGER,
    OUT   p_status_msg     TEXT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_medicine_id     INTEGER;
    v_current_price   NUMERIC;
    v_total_med_stock INTEGER;
BEGIN
    IF p_batch_id IS NULL THEN
        RAISE EXCEPTION 'Batch ID is required and cannot be null.'
            USING ERRCODE = '22004';
    END IF;

    IF p_added_qty IS NULL OR p_added_qty <= 0 THEN
        RAISE EXCEPTION 'Added quantity must be a whole number greater than 0.'
            USING ERRCODE = '22023';
    END IF;

    SELECT medicine_id, unit_price
    INTO STRICT v_medicine_id, v_current_price
    FROM healthcare.medicine_batches
    WHERE batch_id = p_batch_id
    FOR UPDATE;

    IF p_new_unit_price IS NULL THEN
        p_new_unit_price := v_current_price;
    END IF;

    IF p_new_unit_price <= 0 THEN
        RAISE EXCEPTION 'Unit price must be greater than 0.'
            USING ERRCODE = '22023';
    END IF;

    UPDATE healthcare.medicine_batches
    SET batch_qty  = COALESCE(batch_qty, 0) + p_added_qty,
        unit_price = p_new_unit_price
    WHERE batch_id = p_batch_id
    RETURNING batch_qty INTO p_new_batch_qty;

    SELECT COALESCE(SUM(batch_qty), 0)
    INTO v_total_med_stock
    FROM healthcare.medicine_batches
    WHERE medicine_id = v_medicine_id;

    UPDATE healthcare.medicines
    SET stock_qty = v_total_med_stock
    WHERE medicine_id = v_medicine_id;

    p_status_msg := format(
        'SUCCESS: Received %s units into batch %s (new batch qty: %s, unit price: %s).',
        p_added_qty, p_batch_id, p_new_batch_qty, p_new_unit_price
    );

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_status_msg := format('ERROR: Batch ID %s was not found.', p_batch_id);
        RAISE EXCEPTION '%', p_status_msg USING ERRCODE = 'P0002';
    WHEN OTHERS THEN
        p_status_msg := format('ERROR: Could not receive stock (%s).', SQLERRM);
        RAISE;
END;
$$;
