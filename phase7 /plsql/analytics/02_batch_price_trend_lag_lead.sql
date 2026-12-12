 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: Smart Pharmacy Medicine Stock Management System (C_28806_Ihirwe_healthcare_DB)
 * Object:       02_batch_price_trend_lag_lead (Window Function Analytics)



SELECT
    b.medicine_id,
    m.medicine_name,
    b.batch_id,
    b.expiry_date,
    b.batch_qty,
    b.unit_price,
    LAG(b.unit_price) OVER (
        PARTITION BY b.medicine_id
        ORDER BY b.expiry_date NULLS LAST, b.batch_id
    ) AS prev_batch_price,
    LEAD(b.unit_price) OVER (
        PARTITION BY b.medicine_id
        ORDER BY b.expiry_date NULLS LAST, b.batch_id
    ) AS next_batch_price,
    ROUND(
        b.unit_price - LAG(b.unit_price) OVER (
            PARTITION BY b.medicine_id
            ORDER BY b.expiry_date NULLS LAST, b.batch_id
        ),
        2
    ) AS price_diff_from_prev
FROM healthcare.medicine_batches b
JOIN healthcare.medicines m
    ON m.medicine_id = b.medicine_id
ORDER BY
    b.medicine_id,
    b.expiry_date NULLS LAST,
    b.batch_id;
