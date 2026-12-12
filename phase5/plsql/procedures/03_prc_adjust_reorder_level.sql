 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: Smart Pharmacy Medicine Stock Management System (C_28806_Ihirwe_healthcare_DB)
 * Object:       prc_adjust_reorder_level

CREATE OR REPLACE PROCEDURE healthcare.prc_adjust_reorder_level (
    IN    p_medicine_id        INTEGER,
    INOUT p_new_reorder_level  INTEGER,
    OUT   p_old_reorder_level  INTEGER,
    OUT   p_deficit_after_adj  INTEGER,
    OUT   p_status_msg         TEXT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_current_stock INTEGER;
    v_med_name      TEXT;
BEGIN
    IF p_medicine_id IS NULL THEN
        RAISE EXCEPTION 'Medicine ID is required and cannot be null.'
            USING ERRCODE = '22004';
    END IF;

    IF p_new_reorder_level IS NULL OR p_new_reorder_level < 0 THEN
        RAISE EXCEPTION 'New reorder level must be 0 or greater (received: %).',
            p_new_reorder_level
            USING ERRCODE = '22023';
    END IF;

    SELECT medicine_name, reorder_level, COALESCE(stock_qty, 0)
    INTO STRICT v_med_name, p_old_reorder_level, v_current_stock
    FROM healthcare.medicines
    WHERE medicine_id = p_medicine_id
    FOR UPDATE;

    UPDATE healthcare.medicines
    SET reorder_level = p_new_reorder_level
    WHERE medicine_id = p_medicine_id
    RETURNING reorder_level INTO p_new_reorder_level;

    p_deficit_after_adj := GREATEST(p_new_reorder_level - v_current_stock, 0);
    p_status_msg := format(
        'SUCCESS: Medicine %s (%s) reorder level changed from %s to %s (current stock: %s, deficit: %s).',
        p_medicine_id,
        COALESCE(v_med_name, 'N/A'),
        COALESCE(p_old_reorder_level::TEXT, 'NULL'),
        p_new_reorder_level,
        v_current_stock,
        p_deficit_after_adj
    );

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_old_reorder_level := NULL;
        p_deficit_after_adj := NULL;
        p_status_msg        := format('ERROR: No medicine found with ID %s.', p_medicine_id);
        RAISE EXCEPTION '%', p_status_msg USING ERRCODE = 'P0002';
    WHEN OTHERS THEN
        p_status_msg := format('ERROR: Reorder level update failed (%s).', SQLERRM);
        RAISE;
END;
$$;
