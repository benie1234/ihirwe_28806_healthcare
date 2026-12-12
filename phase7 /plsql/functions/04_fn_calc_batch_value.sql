 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: Smart Pharmacy Medicine Stock Management System (C_28806_Ihirwe_healthcare_DB)
 * Object:       fn_calc_batch_value

CREATE OR REPLACE FUNCTION healthcare.fn_calc_batch_value (
    p_batch_id         INTEGER,
    p_override_price   NUMERIC DEFAULT NULL
)
RETURNS NUMERIC
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_batch_qty  INTEGER;
    v_unit_price NUMERIC;
    v_price_used NUMERIC;
BEGIN
    IF p_batch_id IS NULL THEN
        RAISE EXCEPTION 'Batch ID cannot be null.'
            USING ERRCODE = '22004';
    END IF;

    SELECT COALESCE(batch_qty, 0), COALESCE(unit_price, 0)
    INTO STRICT v_batch_qty, v_unit_price
    FROM healthcare.medicine_batches
    WHERE batch_id = p_batch_id;

    v_price_used := COALESCE(p_override_price, v_unit_price);

    IF v_price_used < 0 THEN
        RAISE EXCEPTION 'Unit price cannot be negative (received: %).', v_price_used
            USING ERRCODE = '22023';
    END IF;

    RETURN ROUND(v_batch_qty * v_price_used, 2);

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE EXCEPTION 'No medicine batch found with ID % when calculating batch value.', p_batch_id
            USING ERRCODE = 'P0002';
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Failed to calculate batch value for batch % (%).', p_batch_id, SQLERRM;
END;
$$;
