
  Student Name : Ihirwe Benie
  Student ID   : 28806
  Group        : C 
  Project Name : healthcare
  Script       : 03_tablespaces.sql


ALTER SESSION SET CONTAINER = <group>_28806_benie_pharma_db;

CREATE TABLESPACE pharma_data
  DATAFILE 'pharma_data01.dbf'
  SIZE 100M
  AUTOEXTEND ON NEXT 10M MAXSIZE 1G;


CREATE TABLESPACE pharma_idx
  DATAFILE 'pharma_idx01.dbf'
  SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;


CREATE TEMPORARY TABLESPACE pharma_temp
  TEMPFILE 'pharma_temp01.dbf'
  SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;


ALTER USER benie_admin
  DEFAULT TABLESPACE pharma_data
  TEMPORARY TABLESPACE pharma_temp
  QUOTA UNLIMITED ON pharma_data
  QUOTA UNLIMITED ON pharma_idx;


SELECT tablespace_name, contents, status
FROM dba_tablespaces
WHERE tablespace_name IN ('PHARMA_DATA', 'PHARMA_IDX', 'PHARMA_TEMP');

SELECT username, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'BENIE_ADMIN';

SELECT tablespace_name, quota
FROM dba_ts_quotas
WHERE username = 'BENIE_ADMIN';
