Name:         Ihirwe Benie
Student ID:   28806
Group:       C
Project Name: C_28806_Ihirwe_healthcare_DB
Script:       04_archive_log.sql
       setting,
       unit,
       source,
       sourcefile
FROM pg_settings
WHERE name IN ('wal_level', 'archive_mode', 'archive_command', 'archive_library', 'archive_timeout')
ORDER BY name;
