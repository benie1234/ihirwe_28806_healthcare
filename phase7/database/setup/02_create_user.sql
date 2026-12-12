Name:         Ihirwe Benie
Student ID:   28806
Group:        C
Project Name: C_28806_Ihirwe_healthcare_DB
Script:       02_create_user.sql 
SELECT rolname AS role_name,
       rolsuper AS is_superuser,
       rolinherit AS inherits_privileges,
       rolcreaterole AS can_create_roles,
       rolcreatedb AS can_create_db,
       rolcanlogin AS can_login,
       rolreplication AS can_replicate
FROM pg_roles
WHERE rolname = 'benie_admin';
