 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: Smart Pharmacy Medicine Stock Management System (C_28806_Ihirwe_healthcare_DB)
 * Object:       01_supplier_stock_value_ranking (Window Function Analytics)



SELECT
    s.supplier_id,
    s.supplier_name,
    COUNT(DISTINCT b.batch_id) AS batch_count,
    COALESCE(SUM(b.batch_qty), 0) AS total_units,
    ROUND(COALESCE(SUM(b.batch_qty * b.unit_price), 0), 2) AS total_stock_value,
    ROUND(
        100.0 * COALESCE(SUM(b.batch_qty * b.unit_price), 0)
        / NULLIF(SUM(COALESCE(SUM(b.batch_qty * b.unit_price), 0)) OVER (), 0),
        2
    ) AS pct_of_total_value,
    RANK() OVER (
        ORDER BY COALESCE(SUM(b.batch_qty * b.unit_price), 0) DESC
    ) AS value_rank,
    DENSE_RANK() OVER (
        ORDER BY COALESCE(SUM(b.batch_qty * b.unit_price), 0) DESC
    ) AS dense_value_rank
FROM healthcare.suppliers s
LEFT JOIN healthcare.medicine_batches b
    ON b.supplier_id = s.supplier_id
GROUP BY
    s.supplier_id,
    s.supplier_name
ORDER BY
    value_rank,
    s.supplier_name;
