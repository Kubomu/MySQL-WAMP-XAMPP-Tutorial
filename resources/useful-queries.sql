-- ========================================
-- USEFUL MySQL QUERIES
-- Common queries and patterns for daily use
-- ========================================

-- ========================================
-- 1. DATABASE INFORMATION
-- ========================================

-- List all databases
SHOW DATABASES;

-- Get database size
SELECT
    table_schema AS 'Database',
    ROUND(SUM(data_length + index_length) / 1024 / 1024, 2) AS 'Size (MB)'
FROM information_schema.TABLES
GROUP BY table_schema;

-- Get specific database size
SELECT
    table_schema AS 'Database',
    ROUND(SUM(data_length + index_length) / 1024 / 1024, 2) AS 'Size (MB)'
FROM information_schema.TABLES
WHERE table_schema = 'your_database'
GROUP BY table_schema;

-- ========================================
-- 2. TABLE INFORMATION
-- ========================================

-- List all tables in database
SHOW TABLES;

-- Get table sizes
SELECT
    table_name AS 'Table',
    ROUND(((data_length + index_length) / 1024 / 1024), 2) AS 'Size (MB)',
    table_rows AS 'Rows'
FROM information_schema.TABLES
WHERE table_schema = 'your_database'
ORDER BY (data_length + index_length) DESC;

-- Get table structure
DESCRIBE table_name;
-- or
SHOW COLUMNS FROM table_name;

-- Show CREATE TABLE statement
SHOW CREATE TABLE table_name;

-- Get table indexes
SHOW INDEX FROM table_name;

-- Count rows in table
SELECT COUNT(*) FROM table_name;

-- ========================================
-- 3. USER AND PERMISSIONS
-- ========================================

-- List all users
SELECT User, Host FROM mysql.user;

-- Show current user
SELECT USER(), CURRENT_USER();

-- Show grants for user
SHOW GRANTS FOR 'username'@'localhost';

-- Show all user privileges
SELECT * FROM information_schema.USER_PRIVILEGES;

-- Find users without passwords (security risk!)
SELECT User, Host FROM mysql.user WHERE authentication_string = '';

-- ========================================
-- 4. SERVER STATUS AND VARIABLES
-- ========================================

-- Show server status
SHOW STATUS;

-- Show specific status variables
SHOW STATUS LIKE 'Threads_connected';
SHOW STATUS LIKE 'Uptime';
SHOW STATUS LIKE 'Questions';

-- Show server variables
SHOW VARIABLES;

-- Show specific variables
SHOW VARIABLES LIKE 'max_connections';
SHOW VARIABLES LIKE 'innodb_buffer_pool_size';
SHOW VARIABLES LIKE 'version';

-- Show current processes
SHOW FULL PROCESSLIST;

-- Show InnoDB status
SHOW ENGINE INNODB STATUS;

-- ========================================
-- 5. PERFORMANCE AND OPTIMIZATION
-- ========================================

-- Find slow queries (if slow query log enabled)
SELECT * FROM mysql.slow_log ORDER BY query_time DESC LIMIT 10;

-- Find tables without primary key
SELECT
    tables.table_schema,
    tables.table_name
FROM information_schema.tables
LEFT JOIN information_schema.table_constraints AS tc
    ON tables.table_schema = tc.table_schema
    AND tables.table_name = tc.table_name
    AND tc.constraint_type = 'PRIMARY KEY'
WHERE tables.table_schema NOT IN ('mysql', 'information_schema', 'performance_schema', 'sys')
  AND tc.constraint_name IS NULL
  AND tables.table_type = 'BASE TABLE';

-- Find unused indexes
SELECT * FROM sys.schema_unused_indexes;

-- Find duplicate indexes
SELECT * FROM sys.schema_redundant_indexes;

-- Analyze table
ANALYZE TABLE table_name;

-- Optimize table
OPTIMIZE TABLE table_name;

-- Check table
CHECK TABLE table_name;

-- ========================================
-- 6. DATA ANALYSIS
-- ========================================

-- Find duplicate records
SELECT email, COUNT(*) as count
FROM users
GROUP BY email
HAVING count > 1;

-- Find records not in another table
SELECT * FROM table1
WHERE id NOT IN (SELECT foreign_id FROM table2);

-- Find orphaned records
SELECT t1.*
FROM table1 t1
LEFT JOIN table2 t2 ON t1.foreign_id = t2.id
WHERE t2.id IS NULL;

-- Get value distribution
SELECT column_name, COUNT(*) as count
FROM table_name
GROUP BY column_name
ORDER BY count DESC;

-- Find NULL values
SELECT COUNT(*) as null_count
FROM table_name
WHERE column_name IS NULL;

-- ========================================
-- 7. DATE AND TIME QUERIES
-- ========================================

-- Records from today
SELECT * FROM table_name
WHERE DATE(created_at) = CURDATE();

-- Records from yesterday
SELECT * FROM table_name
WHERE DATE(created_at) = DATE_SUB(CURDATE(), INTERVAL 1 DAY);

-- Records from last 7 days
SELECT * FROM table_name
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY);

-- Records from current month
SELECT * FROM table_name
WHERE YEAR(created_at) = YEAR(NOW())
  AND MONTH(created_at) = MONTH(NOW());

-- Records by month
SELECT
    YEAR(created_at) AS year,
    MONTH(created_at) AS month,
    COUNT(*) AS count
FROM table_name
GROUP BY YEAR(created_at), MONTH(created_at)
ORDER BY year, month;

-- ========================================
-- 8. STRING OPERATIONS
-- ========================================

-- Find records containing text
SELECT * FROM table_name
WHERE column_name LIKE '%search_term%';

-- Case-insensitive search
SELECT * FROM table_name
WHERE LOWER(column_name) LIKE LOWER('%search_term%');

-- Find empty strings
SELECT * FROM table_name
WHERE column_name = '' OR column_name IS NULL;

-- Remove leading/trailing spaces
UPDATE table_name SET column_name = TRIM(column_name);

-- Replace text in column
UPDATE table_name
SET column_name = REPLACE(column_name, 'old_text', 'new_text');

-- ========================================
-- 9. BACKUP AND MAINTENANCE
-- ========================================

-- Export query results to CSV (use INTO OUTFILE)
-- Note: Requires FILE privilege
SELECT * FROM table_name
INTO OUTFILE '/tmp/output.csv'
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n';

-- Check fragmentation
SELECT
    table_name,
    ROUND(data_length / 1024 / 1024, 2) AS data_mb,
    ROUND(data_free / 1024 / 1024, 2) AS free_mb,
    ROUND(data_free / data_length * 100, 2) AS fragmentation_pct
FROM information_schema.TABLES
WHERE table_schema = 'your_database'
  AND data_free > 0
ORDER BY fragmentation_pct DESC;

-- Repair table (if corrupted)
REPAIR TABLE table_name;

-- ========================================
-- 10. USEFUL PATTERNS
-- ========================================

-- Generate sequence of numbers
SELECT @row := @row + 1 AS row_number
FROM table_name, (SELECT @row := 0) AS r
LIMIT 100;

-- Random sample
SELECT * FROM table_name
ORDER BY RAND()
LIMIT 10;

-- Row numbering (MySQL 8.0+)
SELECT
    ROW_NUMBER() OVER (ORDER BY created_at) AS row_num,
    column1,
    column2
FROM table_name;

-- Running total (MySQL 8.0+)
SELECT
    date,
    amount,
    SUM(amount) OVER (ORDER BY date) AS running_total
FROM transactions;

-- Pivot data (basic example)
SELECT
    date,
    SUM(CASE WHEN category = 'A' THEN amount ELSE 0 END) AS category_a,
    SUM(CASE WHEN category = 'B' THEN amount ELSE 0 END) AS category_b,
    SUM(CASE WHEN category = 'C' THEN amount ELSE 0 END) AS category_c
FROM sales
GROUP BY date;

-- ========================================
-- 11. SYSTEM INFORMATION
-- ========================================

-- MySQL version
SELECT VERSION();

-- Current database
SELECT DATABASE();

-- Current timestamp
SELECT NOW(), CURDATE(), CURTIME();

-- Server uptime
SHOW STATUS LIKE 'Uptime';

-- Total queries executed
SHOW STATUS LIKE 'Questions';

-- Connection count
SHOW STATUS LIKE 'Threads_connected';
SHOW STATUS LIKE 'Max_used_connections';

-- Buffer pool usage
SHOW STATUS LIKE 'Innodb_buffer_pool%';

-- ========================================
-- 12. EMERGENCY QUERIES
-- ========================================

-- Kill long-running query
-- First, find the process ID:
SHOW FULL PROCESSLIST;
-- Then kill it:
KILL QUERY process_id;
-- Or kill entire connection:
KILL CONNECTION process_id;

-- Flush various caches
FLUSH TABLES;
FLUSH PRIVILEGES;
FLUSH STATUS;

-- Reset root password (run mysql with --skip-grant-tables)
-- UPDATE mysql.user SET authentication_string = PASSWORD('newpassword')
-- WHERE User = 'root' AND Host = 'localhost';
-- FLUSH PRIVILEGES;

-- ========================================
-- 13. QUICK TESTS
-- ========================================

-- Test database connection
SELECT 1;

-- Test current permissions
SHOW GRANTS;

-- Test foreign key constraints
SELECT * FROM information_schema.KEY_COLUMN_USAGE
WHERE REFERENCED_TABLE_NAME IS NOT NULL;

-- ========================================
-- END OF USEFUL QUERIES
-- ========================================

-- Tips:
-- 1. Always test destructive queries on backup/test database first
-- 2. Use LIMIT when testing SELECT queries on large tables
-- 3. Add WHERE clauses to UPDATE/DELETE to avoid accidents
-- 4. Use transactions for critical operations
-- 5. Regular backups are essential!
