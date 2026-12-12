 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: Smart Pharmacy Medicine Stock Management System (C_28806_Ihirwe_healthcare_DB)
 * Object:       prc_quarantine_expired_batches

CREATE OR REPLACE PROCEDURE healthcare.prc_quarantine_expired_batches (
    IN    p_grace_days          INTEGER,
    INOUT p_quarantined_batches INTEGER,
    OUT   p_quarantined_units   INTEGER,
    OUT   p_status_msg          TEXT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_cutoff_date   DATE;
    v_batch_ids     INTEGER[] := ARRAY[]::INTEGER[];
    v_medicine_ids  INTEGER[] := ARRAY[]::INTEGER[];
    v_rec           RECORD;

    c_expiring_batches CURSOR (cp_cutoff DATE) FOR
        SELECT batch_id, medicine_id, COALESCE(batch_qty, 0) AS batch_qty
        FROM healthcare.medicine_batches
        WHERE expiry_date IS NOT NULL
          AND expiry_date <= cp_cutoff
          AND COALESCE(batch_qty, 0) > 0
        FOR UPDATE;
BEGIN
    p_quarantined_batches := COALESCE(p_quarantined_batches, 0);
    p_quarantined_units   := 0;

    IF p_grace_days IS NULL OR p_grace_days < 0 THEN
        RAISE EXCEPTION 'Grace days must be 0 or greater (received: %).',
            p_grace_days
            USING ERRCODE = '22023';
    END IF;

    v_cutoff_date := CURRENT_DATE + p_grace_days;

    OPEN c_expiring_batches(v_cutoff_date);
    LOOP
        FETCH c_expiring_batches INTO v_rec;
        EXIT WHEN NOT FOUND;

        v_batch_ids           := array_append(v_batch_ids, v_rec.batch_id);
        v_medicine_ids        := array_append(v_medicine_ids, v_rec.medicine_id);
        p_quarantined_batches := p_quarantined_batches + 1;
        p_quarantined_units   := p_quarantined_units + v_rec.batch_qty;
    END LOOP;
    CLOSE c_expiring_batches;

    IF cardinality(v_batch_ids) > 0 THEN
        UPDATE healthcare.medicine_batches
        SET batch_qty = 0
        WHERE batch_id = ANY(v_batch_ids);

        UPDATE healthcare.medicines m
        SET stock_qty = COALESCE((
            SELECT SUM(b.batch_qty)
            FROM healthcare.medicine_batches b
            WHERE b.medicine_id = m.medicine_id
        ), 0)
        WHERE m.medicine_id = ANY(v_medicine_ids);
    END IF;

    p_status_msg := format(
        'SUCCESS: Quarantined %s batch(es) totaling %s unit(s) expiring on or before %s.',
        p_quarantined_batches,
        p_quarantined_units,
        TO_CHAR(v_cutoff_date, 'YYYY-MM-DD')
    );

EXCEPTION
    WHEN OTHERS THEN
        IF c_expiring_batches%ISOPEN THEN
            CLOSE c_expiring_batches;
        END IF;
        p_status_msg := format('ERROR: Quarantine process failed (%s).', SQLERRM);
        RAISE;
END;
$$;
