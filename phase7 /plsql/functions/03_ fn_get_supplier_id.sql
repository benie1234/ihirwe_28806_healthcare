 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: Smart Pharmacy Medicine Stock Management System (C_28806_Ihirwe_healthcare_DB)
 * Object:       fn_get_supplier_id

CREATE OR REPLACE FUNCTION healthcare.fn_get_supplier_id (
    p_supplier_name TEXT
)
RETURNS INTEGER
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_supplier_id INTEGER;
BEGIN
    IF p_supplier_name IS NULL OR BTRIM(p_supplier_name) = '' THEN
        RAISE EXCEPTION 'Supplier name cannot be null or blank.'
            USING ERRCODE = '22004';
    END IF;

    SELECT supplier_id
    INTO STRICT v_supplier_id
    FROM healthcare.suppliers
    WHERE LOWER(BTRIM(supplier_name)) = LOWER(BTRIM(p_supplier_name));

    RETURN v_supplier_id;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE EXCEPTION 'Supplier "%" was not found.', BTRIM(p_supplier_name)
            USING ERRCODE = 'P0002';
    WHEN TOO_MANY_ROWS THEN
        RAISE EXCEPTION 'Multiple suppliers matched "%"; specify a unique supplier name.', BTRIM(p_supplier_name)
            USING ERRCODE = 'P0003';
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Supplier lookup failed for "%" (%).', BTRIM(p_supplier_name), SQLERRM;
END;
$$;
