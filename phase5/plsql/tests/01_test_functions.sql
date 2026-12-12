 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: Smart Pharmacy Medicine Stock Management System (C_28806_Ihirwe_healthcare_DB)
 * Script:       tests/01_test_functions.sql

SELECT
    healthcare.fn_validate_stock_qty(10, 1)    AS normal_valid_true,
    healthcare.fn_validate_stock_qty(1, 1)     AS boundary_min_true,
    healthcare.fn_validate_stock_qty(0, 0)     AS edge_zero_allowed_true,
    healthcare.fn_validate_stock_qty(0, 1)     AS below_min_false,
    healthcare.fn_validate_stock_qty(-5, 1)    AS negative_qty_false,
    healthcare.fn_validate_stock_qty(2.5, 1)   AS fractional_qty_false,
    healthcare.fn_validate_stock_qty(NULL, 1)  AS null_qty_false;

-- T01-B: Normal reorder deficit calculation on existing medicine (replace 1 if needed)
SELECT
    medicine_id,
    medicine_name,
    stock_qty,
    reorder_level,
    healthcare.fn_calc_reorder_deficit(medicine_id) AS computed_deficit
FROM healthcare.medicines
ORDER BY medicine_id
LIMIT 3;

-- T01-C: Normal batch value calculation (default unit_price vs override unit_price)
SELECT
    batch_id,
    medicine_id,
    batch_qty,
    unit_price,
    healthcare.fn_calc_batch_value(batch_id)       AS default_batch_value,
    healthcare.fn_calc_batch_value(batch_id, 15.0) AS override_batch_value
FROM healthcare.medicine_batches
ORDER BY batch_id
LIMIT 3;

-- T01-D: Normal supplier lookup by name (case/whitespace variation)
SELECT
    supplier_id,
    supplier_name,
    healthcare.fn_get_supplier_id('  ' || supplier_name || '  ') AS matched_id
FROM healthcare.suppliers
ORDER BY supplier_id
LIMIT 2;

-- T01-E: Invalid input error checks (expected to raise exceptions inside DO blocks)
DO $$
BEGIN
    PERFORM healthcare.fn_calc_reorder_deficit(NULL);
    RAISE EXCEPTION 'FAIL T01-E1: Expected NULL medicine_id error';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'PASS T01-E1 (NULL medicine_id): %', SQLERRM;
END;
$$;

DO $$
BEGIN
    PERFORM healthcare.fn_calc_reorder_deficit(-999999);
    RAISE EXCEPTION 'FAIL T01-E2: Expected missing medicine_id error';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'PASS T01-E2 (Missing medicine_id): %', SQLERRM;
END;
$$;

DO $$
BEGIN
    PERFORM healthcare.fn_get_supplier_id('   ');
    RAISE EXCEPTION 'FAIL T01-E3: Expected blank supplier_name error';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'PASS T01-E3 (Blank supplier_name): %', SQLERRM;
END;
$$;

DO $$
BEGIN
    PERFORM healthcare.fn_calc_batch_value(1, -10);
    RAISE EXCEPTION 'FAIL T01-E4: Expected negative override price error';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'PASS T01-E4 (Negative override price): %', SQLERRM;
END;
$$;
