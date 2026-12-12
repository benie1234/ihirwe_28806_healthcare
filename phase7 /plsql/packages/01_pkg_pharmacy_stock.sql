 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: Smart Pharmacy Medicine Stock Management System (C_28806_Ihirwe_healthcare_DB)
 * Object:       pkg_pharmacy_stock 


CREATE OR REPLACE FUNCTION healthcare_internal._pkg_pharmacy_stock_recalc_med_stock (
    p_medicine_id INTEGER
)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_total_qty INTEGER;
BEGIN
    IF p_medicine_id IS NULL THEN
        RAISE EXCEPTION 'Internal error: medicine_id cannot be null during stock recalculation.'
            USING ERRCODE = '22004';
    END IF;

    SELECT COALESCE(SUM(batch_qty), 0)
    INTO v_total_qty
    FROM healthcare.medicine_batches
    WHERE medicine_id = p_medicine_id;

    UPDATE healthcare.medicines
    SET stock_qty = v_total_qty
    WHERE medicine_id = p_medicine_id;

    RETURN v_total_qty;

EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Failed to recalculate stock for medicine % (%).', p_medicine_id, SQLERRM;
END;
$$;

/* ----------------------------------------------------------------------------
 * Public package function 1: calculates reorder deficit for a medicine
 * ---------------------------------------------------------------------------- */
CREATE OR REPLACE FUNCTION healthcare.pkg_pharmacy_stock_reorder_deficit (
    p_medicine_id INTEGER
)
RETURNS INTEGER
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_stock_qty     INTEGER;
    v_reorder_level INTEGER;
BEGIN
    IF p_medicine_id IS NULL THEN
        RAISE EXCEPTION 'Medicine ID cannot be null.'
            USING ERRCODE = '22004';
    END IF;

    SELECT COALESCE(stock_qty, 0), COALESCE(reorder_level, 0)
    INTO STRICT v_stock_qty, v_reorder_level
    FROM healthcare.medicines
    WHERE medicine_id = p_medicine_id;

    RETURN GREATEST(v_reorder_level - v_stock_qty, 0);

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE EXCEPTION 'No medicine found with ID % in pkg_pharmacy_stock_reorder_deficit.', p_medicine_id
            USING ERRCODE = 'P0002';
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Reorder deficit lookup failed for medicine % (%).', p_medicine_id, SQLERRM;
END;
$$;

/* ----------------------------------------------------------------------------
 * Public package procedure 1: receives stock into a batch and syncs med total
 * ---------------------------------------------------------------------------- */
CREATE OR REPLACE PROCEDURE healthcare.pkg_pharmacy_stock_receive (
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
        RAISE EXCEPTION 'Batch ID cannot be null.'
            USING ERRCODE = '22004';
    END IF;

    IF p_added_qty IS NULL OR p_added_qty <= 0 THEN
        RAISE EXCEPTION 'Added quantity must be greater than 0.'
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

    v_total_med_stock := healthcare_internal._pkg_pharmacy_stock_recalc_med_stock(v_medicine_id);

    p_status_msg := format(
        'SUCCESS [pkg_pharmacy_stock]: Batch %s updated (+%s units -> %s), medicine %s total stock = %s.',
        p_batch_id, p_added_qty, p_new_batch_qty, v_medicine_id, v_total_med_stock
    );

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_status_msg := format('ERROR [pkg_pharmacy_stock]: Batch ID %s not found.', p_batch_id);
        RAISE EXCEPTION '%', p_status_msg USING ERRCODE = 'P0002';
    WHEN OTHERS THEN
        p_status_msg := format('ERROR [pkg_pharmacy_stock]: %s', SQLERRM);
        RAISE;
END;
$$;

/* ----------------------------------------------------------------------------
 * Public package procedure 2: dispenses stock from a non-expired batch
 * ---------------------------------------------------------------------------- */
CREATE OR REPLACE PROCEDURE healthcare.pkg_pharmacy_stock_dispense (
    IN    p_batch_id      INTEGER,
    IN    p_dispense_qty  INTEGER,
    INOUT p_remaining_qty INTEGER,
    OUT   p_total_amount  NUMERIC,
    OUT   p_status_msg    TEXT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_medicine_id     INTEGER;
    v_current_qty     INTEGER;
    v_unit_price      NUMERIC;
    v_expiry_date     DATE;
    v_total_med_stock INTEGER;
BEGIN
    IF p_batch_id IS NULL THEN
        RAISE EXCEPTION 'Batch ID cannot be null.'
            USING ERRCODE = '22004';
    END IF;

    IF p_dispense_qty IS NULL OR p_dispense_qty <= 0 THEN
        RAISE EXCEPTION 'Dispense quantity must be greater than 0.'
            USING ERRCODE = '22023';
    END IF;

    SELECT medicine_id, COALESCE(batch_qty, 0), unit_price, expiry_date
    INTO STRICT v_medicine_id, v_current_qty, v_unit_price, v_expiry_date
    FROM healthcare.medicine_batches
    WHERE batch_id = p_batch_id
    FOR UPDATE;

    IF v_expiry_date IS NOT NULL AND v_expiry_date < CURRENT_DATE THEN
        RAISE EXCEPTION 'Batch % expired on % and cannot be dispensed.',
            p_batch_id, TO_CHAR(v_expiry_date, 'YYYY-MM-DD')
            USING ERRCODE = 'P0001';
    END IF;

    IF v_current_qty < p_dispense_qty THEN
        RAISE EXCEPTION 'Insufficient stock in batch % (available: %, requested: %).',
            p_batch_id, v_current_qty, p_dispense_qty
            USING ERRCODE = 'P0001';
    END IF;

    UPDATE healthcare.medicine_batches
    SET batch_qty = batch_qty - p_dispense_qty
    WHERE batch_id = p_batch_id
    RETURNING batch_qty INTO p_remaining_qty;

    v_total_med_stock := healthcare_internal._pkg_pharmacy_stock_recalc_med_stock(v_medicine_id);

    p_total_amount := COALESCE(v_unit_price, 0) * p_dispense_qty;
    p_status_msg   := format(
        'SUCCESS [pkg_pharmacy_stock]: Dispensed %s from batch %s (remaining: %s, med stock: %s).',
        p_dispense_qty, p_batch_id, p_remaining_qty, v_total_med_stock
    );

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_total_amount := 0;
        p_status_msg   := format('ERROR [pkg_pharmacy_stock]: Batch ID %s not found.', p_batch_id);
        RAISE EXCEPTION '%', p_status_msg USING ERRCODE = 'P0002';
    WHEN OTHERS THEN
        p_total_amount := 0;
        p_status_msg   := format('ERROR [pkg_pharmacy_stock]: %s', SQLERRM);
        RAISE;
END;
$$;
