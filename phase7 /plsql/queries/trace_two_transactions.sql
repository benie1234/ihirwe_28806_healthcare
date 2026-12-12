
 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: Smart Pharmacy Medicine Stock Management System (C_28806_Ihirwe_healthcare_DB)
 * Object:       trace_two_transactions (Execution Plan & Timing Comparison)

BEGIN;

EXPLAIN (ANALYZE, BUFFERS, TIMING, VERBOSE)
SELECT batch_id, medicine_id, batch_qty, unit_price, expiry_date
FROM healthcare.medicine_batches
WHERE batch_id = 1;

EXPLAIN (ANALYZE, BUFFERS, TIMING, VERBOSE)
UPDATE healthcare.medicine_batches
SET batch_qty = COALESCE(batch_qty, 0) + 5
WHERE batch_id = 1
RETURNING batch_id, batch_qty;

ROLLBACK;

-- ----------------------------------------------------------------------------
-- Transaction 2: Multi-Row Join + Aggregation + Window Ranking (Read-Only)
-- ----------------------------------------------------------------------------
EXPLAIN (ANALYZE, BUFFERS, TIMING, VERBOSE)
SELECT
    s.supplier_id,
    s.supplier_name,
    m.medicine_id,
    m.medicine_name,
    COUNT(b.batch_id) AS batch_rows,
    COALESCE(SUM(b.batch_qty), 0) AS total_units,
    ROUND(COALESCE(SUM(b.batch_qty * b.unit_price), 0), 2) AS total_value,
    RANK() OVER (
        ORDER BY COALESCE(SUM(b.batch_qty * b.unit_price), 0) DESC
    ) AS supplier_value_rank
FROM healthcare.suppliers s
LEFT JOIN healthcare.medicine_batches b
    ON b.supplier_id = s.supplier_id
LEFT JOIN healthcare.medicines m
    ON m.medicine_id = b.medicine_id
GROUP BY
    s.supplier_id,
    s.supplier_name,
    m.medicine_id,
    m.medicine_name
ORDER BY
    supplier_value_rank,
    s.supplier_name;
