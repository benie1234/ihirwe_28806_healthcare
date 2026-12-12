 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: Smart Pharmacy Medicine Stock Management System (C_28806_Ihirwe_healthcare_DB)
 * Object:       fn_calc_reorder_deficit

CREATE OR REPLACE FUNCTION healthcare.fn_calc_reorder_deficit (
    p_medicine_id INTEGER
)
RETURNS INTEGER
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_stock_qty     INTEGER;
    v_reorder_level INTEGER;
    v_deficit       INTEGER;
BEGIN
    IF p_medicine_id IS NULL THEN
        RAISE EXCEPTION 'Medicine ID cannot be null.'
            USING ERRCODE = '22004';
    END IF;

    SELECT COALESCE(stock_qty, 0), COALESCE(reorder_level, 0)
    INTO STRICT v_stock_qty, v_reorder_level
    FROM healthcare.medicines
    WHERE medicine_id = p_medicine_id;

    v_deficit := GREATEST(v_reorder_level - v_stock_qty, 0);
    RETURN v_deficit;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE EXCEPTION 'No medicine found with ID % when calculating reorder deficit.', p_medicine_id
            USING ERRCODE = 'P0002';
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Failed to calculate reorder deficit for medicine % (%).', p_medicine_id, SQLERRM;
END;
$$;
