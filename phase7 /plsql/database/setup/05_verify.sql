
  Name:         Ihirwe Benie
  Student ID:   28806
  Group:       C
  Project Name: C_28806_Ihirwe_healthcare_DB
  Script:       05_verify.sql


1. Confirm database (PDB equivalent) exists and is open for connections
SELECT datname AS database_name,
       pg_catalog.pg_get_userbyid(datdba) AS database_owner,
       datallowconn AS is_open_for_connections,
       CASE WHEN datconnlimit = -1 THEN 'UNLIMITED' ELSE datconnlimit::text END AS connection_limit,
       pg_size_pretty(pg_database_size(datname)) AS current_db_size
FROM pg_database
WHERE datname = 'C_28806_Ihirwe_healthcare_DB';

 2. Confirm admin user's default and temporary tablespaces
SELECT r.rolname AS admin_user,
       r.rolsuper AS is_superuser,
       r.rolcanlogin AS can_login,
       COALESCE(
           NULLIF(pg_catalog.current_setting('temp_tablespaces', true), ''),
           'default (pg_default)'
       ) AS session_temp_tablespaces,
       COALESCE(
           (
               SELECT substring(cfg FROM 'temp_tablespaces=(.*)')
               FROM unnest(r.rolconfig) AS cfg
               WHERE cfg LIKE 'temp_tablespaces=%'
               LIMIT 1
           ),
           'default (pg_default)'
       ) AS role_configured_temp_tablespace,
       t.spcname AS default_database_tablespace
FROM pg_roles r
CROSS JOIN pg_database d
JOIN pg_tablespace t ON d.dattablespace = t.oid
WHERE r.rolname = 'benie_admin'
  AND d.datname = 'C_28806_Ihirwe_healthcare_DB';

3. Confirm each tablespace with size, autoextend behavior, and max size behavior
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

4. Confirm archive log mode and WAL archiving configuration
SELECT name,
       setting,
       unit,
       source,
       sourcefile
FROM pg_settings
WHERE name IN ('wal_level', 'archive_mode', 'archive_command', 'archive_library', 'archive_timeout')
ORDER BY name;
