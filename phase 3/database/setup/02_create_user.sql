
  Student Name : Ihirwe Benie
  Student ID   : 28806
  Group        :  C
  Project Name : healthcare
  Script       : 02_create_user.sql


ALTER SESSION SET CONTAINER = <group>_28806_benie_pharma_db;

CREATE USER benie_admin IDENTIFIED BY benie;

GRANT DBA TO benie_admin;

SHOW CON_NAME;
SELECT username, account_status FROM dba_users WHERE username = 'BENIE_ADMIN';
