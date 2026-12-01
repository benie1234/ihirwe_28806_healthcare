
  Student Name : Ihirwe Benie
  Student ID   : 28806
  Group        :  C
  Project Name : healthcare
  Script       : 04_archivelog.sql



ALTER SESSION SET CONTAINER = CDB$ROOT;


ARCHIVE LOG LIST;
SELECT log_mode FROM v$database;

 If NOARCHIVELOG, enable ARCHIVELOG mode (requires MOUNT state):
 SHUTDOWN IMMEDIATE;
-STARTUP MOUNT;
 ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;


ARCHIVE LOG LIST;
SELECT name, log_mode FROM v$database;
