Name:         Ihirwe Benie
Student ID:   28806
Group:        C
Project Name: C_28806_Ihirwe_healthcare_DB
Script:       03_tablespace.sql 
SELECT ts.spcname AS tablespace_name,
       pg_catalog.pg_get_userbyid(ts.spcowner) AS owner,
       pg_catalog.pg_tablespace_location(ts.oid) AS location,
       CASE
           WHEN ts.spcname = 'pg_global' THEN 'Restricted (superuser / pg_read_all_stats)'
           ELSE pg_size_pretty(pg_tablespace_size(ts.oid))
       END AS current_size,
       'Dynamic OS filesystem growth (no Oracle AUTOEXTEND)' AS autoextend_behavior,
       'Bounded by host disk capacity (no fixed MAXSIZE)' AS max_size_behavior
FROM pg_tablespace ts
ORDER BY ts.spcname;
