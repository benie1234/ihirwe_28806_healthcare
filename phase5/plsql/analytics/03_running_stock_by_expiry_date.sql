 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: Smart Pharmacy Medicine Stock Management System (C_28806_Ihirwe_healthcare_DB)
 * Object:       03_running_stock_by_expiry_date 


SELECT
    b.medicine_id,
    m.medicine_name,
    b.batch_id,
    b.expiry_date,
    b.batch_qty,
    ROUND(b.batch_qty * b.unit_price, 2) AS batch_value,
    SUM(b.batch_qty) OVER (
        PARTITION BY b.medicine_id
        ORDER BY b.expiry_date NULLS LAST, b.batch_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_med_units_by_expiry,
    SUM(b.batch_qty) OVER (
        ORDER BY b.expiry_date NULLS LAST, b.batch_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total_units_by_expiry,
    ROUND(
        SUM(b.batch_qty * b.unit_price) OVER (
            ORDER BY b.expiry_date NULLS LAST, b.batch_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ),
        2
    ) AS running_total_value_by_expiry
FROM healthcare.medicine_batches b
JOIN healthcare.medicines m
    ON m.medicine_id = b.medicine_id
WHERE COALESCE(b.batch_qty, 0) > 0
ORDER BY
    b.expiry_date NULLS LAST,
    b.medicine_id,
    b.batch_id;
