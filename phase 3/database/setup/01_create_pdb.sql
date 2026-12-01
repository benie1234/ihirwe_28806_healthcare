
  Student Name : Ihirwe Benie
  Student ID   : 28806
  Group        :  C
  Project Name : healthcare
  Script       : 01_create_pdb.sql



ALTER SESSION SET CONTAINER = CDB$ROOT;


CREATE PLUGGABLE DATABASE <group>_28806_benie_pharma_db
  ADMIN USER benie_admin IDENTIFIED BY benie
  ROLES = (DBA)
  FILE_NAME_CONVERT = ('pdbseed', '<group>_28806_benie_pharma_db');


ALTER PLUGGABLE DATABASE <group>_28806_benie_pharma_db OPEN;


ALTER PLUGGABLE DATABASE <group>_28806_benie_pharma_db SAVE STATE;
