
  Student Name : Ihirwe Benie
  Student ID   : 28806
  Group        :  C
  Project Name : healthcare
  Script       : 05_verify.sql



ALTER SESSION SET CONTAINER = CDB$ROOT;
ARCHIVE LOG LIST;
SELECT name, log_mode FROM v$database;


SELECT con_id, name, open_mode
FROM v$pdbs
WHERE name = UPPER('<C>_28806_benie_pharma_db');

SELECT con_id, pdb_name, instance_name, state
FROM dba_pdb_saved_states
WHERE pdb_name = UPPER('<C>_28806_benie_pharma_db');


ALTER SESSION SET CONTAINER = <C>_28806_benie_pharma_db;
SHOW CON_NAME;

SELECT username, account_status, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'BENIE_ADMIN';

SELECT tablespace_name, contents, status
FROM dba_tablespaces
WHERE tablespace_name IN ('PHARMA_DATA', 'PHARMA_IDX', 'PHARMA_TEMP');

SELECT tablespace_name, bytes, max_bytes, autoextensible
FROM dba_data_files
WHERE tablespace_name IN ('PHARMA_DATA', 'PHARMA_IDX');

SELECT tablespace_name, bytes, max_bytes, autoextensible
FROM dba_temp_files
WHERE tablespace_name = 'PHARMA_TEMP';

SELECT tablespace_name, quota
FROM dba_ts_quotas
WHERE username = 'BENIE_ADMIN';
