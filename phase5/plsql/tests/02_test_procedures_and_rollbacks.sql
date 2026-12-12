 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: Smart Pharmacy Medicine Stock Management System (C_28806_Ihirwe_healthcare_DB)
 * Script:       02_test_procedures_and_rollbacks.sql



BEGIN;

SELECT batch_id, medicine_id, batch_qty, unit_price
FROM healthcare.medicine_batches
WHERE batch_id = 1;

CALL healthcare.prc_receive_stock(
    p_batch_id       => 1,
    p_added_qty      => 20,
    p_new_unit_price => NULL::NUMERIC,
    p_new_batch_qty  => NULL::INTEGER,
    p_status_msg     => NULL::TEXT
);

CALL healthcare.prc_dispense_medicine(
    p_batch_id      => 1,
    p_dispense_qty  => 5,
    p_remaining_qty => NULL::INTEGER,
    p_total_amount  => NULL::NUMERIC,
    p_status_msg    => NULL::TEXT
);

SELECT batch_id, medicine_id, batch_qty, unit_price
FROM healthcare.medicine_batches
WHERE batch_id = 1;

-- Roll back test mutations so live data stays clean
ROLLBACK;

-- ----------------------------------------------------------------------------
-- T02-B: Reorder level adjustment & rollback verification
-- ----------------------------------------------------------------------------
BEGIN;

CALL healthcare.prc_adjust_reorder_level(
    p_medicine_id       => 1,
    p_new_reorder_level => 50,
    p_old_reorder_level => NULL::INTEGER,
    p_deficit_after_adj => NULL::INTEGER,
    p_status_msg        => NULL::TEXT
);

SELECT medicine_id, reorder_level, stock_qty
FROM healthcare.medicines
WHERE medicine_id = 1;

ROLLBACK;

-- ----------------------------------------------------------------------------
-- T02-C: Quarantine expired/near-expiry batches & rollback verification
-- ----------------------------------------------------------------------------
BEGIN;

CALL healthcare.prc_quarantine_expired_batches(
    p_grace_days          => 0,
    p_quarantined_batches => 0,
    p_quarantined_units   => NULL::INTEGER,
    p_status_msg          => NULL::TEXT
);

ROLLBACK;

-- ----------------------------------------------------------------------------
-- T02-D: Invalid inputs & atomic rollback check (stock must remain unchanged)
-- ----------------------------------------------------------------------------
DO $$
DECLARE
    v_before_qty INTEGER;
    v_after_qty  INTEGER;
BEGIN
    SELECT batch_qty INTO v_before_qty
    FROM healthcare.medicine_batches
    WHERE batch_id = 1;

    BEGIN
        CALL healthcare.prc_dispense_medicine(
            p_batch_id      => 1,
            p_dispense_qty  => 999999999,
            p_remaining_qty => NULL::INTEGER,
            p_total_amount  => NULL::NUMERIC,
            p_status_msg    => NULL::TEXT
        );
        RAISE EXCEPTION 'FAIL T02-D: Expected insufficient stock error';
    EXCEPTION WHEN OTHERS THEN
        RAISE NOTICE 'Caught expected error: %', SQLERRM;
    END;

    SELECT batch_qty INTO v_after_qty
    FROM healthcare.medicine_batches
    WHERE batch_id = 1;

    IF v_before_qty = v_after_qty THEN
        RAISE NOTICE 'PASS T02-D: Batch 1 quantity unchanged (% = %) after failed dispense.', v_before_qty, v_after_qty;
    ELSE
        RAISE EXCEPTION 'FAIL T02-D: Stock changed from % to % after failed dispense!', v_before_qty, v_after_qty;
    END IF;
END;
$$;

-- ----------------------------------------------------------------------------
-- T02-E: Package routine smoke check (rolled back)
-- ----------------------------------------------------------------------------
BEGIN;

SELECT healthcare.pkg_pharmacy_stock_reorder_deficit(1) AS pkg_deficit;

CALL healthcare.pkg_pharmacy_stock_receive(
    p_batch_id       => 1,
    p_added_qty      => 10,
    p_new_unit_price => NULL::NUMERIC,
    p_new_batch_qty  => NULL::INTEGER,
    p_status_msg     => NULL::TEXT
);

ROLLBACK;
