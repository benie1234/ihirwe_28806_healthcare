Name:         Ihirwe Benie
Student ID:   28806
Group:        C
Project Name: C_28806_Ihirwe_healthcare_DB
Script:       01_create_pdb.sql (PostgreSQL 18 Database / PDB Equivalent Setup)

SELECT datname AS database_name,
       pg_catalog.pg_encoding_to_char(encoding) AS encoding,
       datallowconn AS is_open_for_connections,
       CASE WHEN datconnlimit = -1 THEN 'UNLIMITED' ELSE datconnlimit::text END AS connection_limit
FROM pg_database
WHERE datname = 'C_28806_Ihirwe_healthcare_DB';
