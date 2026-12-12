
 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: Smart Pharmacy Medicine Stock Management System (C_28806_Ihirwe_healthcare_DB)
 * Object:       fn_validate_stock_qty

CREATE OR REPLACE FUNCTION healthcare.fn_validate_stock_qty (
    p_qty     NUMERIC,
    p_min_qty NUMERIC DEFAULT 1
)
RETURNS BOOLEAN
LANGUAGE plpgsql
IMMUTABLE
AS $$
BEGIN
    IF p_qty IS NULL OR p_min_qty IS NULL THEN
        RETURN FALSE;
    END IF;

    IF p_min_qty < 0 THEN
        RAISE EXCEPTION 'Minimum allowed quantity cannot be negative (received: %).', p_min_qty
            USING ERRCODE = '22023';
    END IF;

    IF p_qty < p_min_qty OR TRUNC(p_qty) <> p_qty THEN
        RETURN FALSE;
    END IF;

    RETURN TRUE;

EXCEPTION
    WHEN NUMERIC_VALUE_OUT_OF_RANGE OR INVALID_TEXT_REPRESENTATION THEN
        RAISE EXCEPTION 'Invalid numeric value supplied to fn_validate_stock_qty.'
            USING ERRCODE = '22023';
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Stock quantity validation error (%).', SQLERRM;
END;
$$;
