 * Name:         Ihirwe Benie
 * Student ID:   28806
 * Group:        C
 * Project Name: Smart Pharmacy Medicine Stock Management System (C_28806_Ihirwe_healthcare_DB)
 * Object:       01_audit_log_queries

-- All recent audit entries
SELECT audit_id, db_user, event_ts, table_name, operation, result_status, reason_msg
FROM healthcare.audit_log
ORDER BY audit_id DESC;

-- Summary of ALLOWED vs DENIED attempts by user, table, and operation
SELECT db_user, table_name, operation, result_status, COUNT(*) AS attempt_count
FROM healthcare.audit_log
GROUP BY db_user, table_name, operation, result_status
ORDER BY db_user, table_name, operation, result_status;
