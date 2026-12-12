 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: Smart Pharmacy Medicine Stock Management System (C_28806_Ihirwe_healthcare_DB)
 * Object:       04_reorder_urgency_ranking (Window Function Analytics)



WITH stock_status AS (
    SELECT
        m.medicine_id,
        m.medicine_name,
        COALESCE(m.stock_qty, 0) AS current_stock_qty,
        COALESCE(m.reorder_level, 0) AS reorder_level,
        GREATEST(COALESCE(m.reorder_level, 0) - COALESCE(m.stock_qty, 0), 0) AS reorder_deficit
    FROM healthcare.medicines m
)
SELECT
    medicine_id,
    medicine_name,
    current_stock_qty,
    reorder_level,
    reorder_deficit,
    SUM(reorder_deficit) OVER () AS total_pharmacy_deficit,
    RANK() OVER (
        ORDER BY reorder_deficit DESC, current_stock_qty ASC
    ) AS urgency_rank,
    DENSE_RANK() OVER (
        ORDER BY reorder_deficit DESC
    ) AS dense_urgency_rank
FROM stock_status
WHERE reorder_deficit > 0
ORDER BY
    urgency_rank,
    medicine_name;
