-- ========================================
-- INSERT, UPDATE, DELETE TUTORIAL
-- Complete guide to modifying data in MySQL
-- ========================================

-- ========================================
-- 1. INSERT - Adding New Records
-- ========================================

-- Basic INSERT - Single row
INSERT INTO users (username, email, age)
VALUES ('john_doe', 'john@example.com', 25);

-- INSERT without specifying columns (must provide all values in order)
INSERT INTO users
VALUES (NULL, 'jane_doe', 'jane@example.com', 28, 'USA', NOW(), NOW());

-- INSERT multiple rows
INSERT INTO users (username, email, age) VALUES
    ('alice', 'alice@example.com', 30),
    ('bob', 'bob@example.com', 35),
    ('charlie', 'charlie@example.com', 28);

-- INSERT with DEFAULT values
INSERT INTO users (username, email)
VALUES ('user123', 'user123@example.com');
-- Other columns will use their DEFAULT values

-- INSERT ... SELECT (copy data from another table)
INSERT INTO users_backup
SELECT * FROM users WHERE created_at < '2024-01-01';

-- INSERT specific columns from SELECT
INSERT INTO active_users (user_id, username, email)
SELECT user_id, username, email
FROM users
WHERE is_active = TRUE;

-- INSERT IGNORE (skip duplicates without error)
INSERT IGNORE INTO users (username, email) VALUES
    ('john_doe', 'john@example.com'),  -- Will be skipped if username exists
    ('new_user', 'new@example.com');

-- ========================================
-- 2. INSERT with AUTO_INCREMENT
-- ========================================

-- AUTO_INCREMENT automatically generates ID
INSERT INTO products (product_name, price)
VALUES ('Laptop', 999.99);

-- Get the last inserted ID
SELECT LAST_INSERT_ID();

-- Example in a script context
INSERT INTO orders (user_id, total_amount) VALUES (1, 150.00);
SET @order_id = LAST_INSERT_ID();

INSERT INTO order_items (order_id, product_id, quantity) VALUES
    (@order_id, 1, 2),
    (@order_id, 3, 1);

-- ========================================
-- 3. UPDATE - Modifying Existing Records
-- ========================================

-- Basic UPDATE - Single column
UPDATE users
SET age = 26
WHERE user_id = 1;

-- Update multiple columns
UPDATE users
SET
    age = 26,
    country = 'USA',
    updated_at = NOW()
WHERE user_id = 1;

-- Update with calculation
UPDATE products
SET price = price * 1.10  -- Increase price by 10%
WHERE category_id = 5;

-- Update with CASE statement
UPDATE products
SET price = CASE
    WHEN category_id = 1 THEN price * 1.05
    WHEN category_id = 2 THEN price * 1.10
    WHEN category_id = 3 THEN price * 1.15
    ELSE price
END;

-- Update based on another table (with subquery)
UPDATE users
SET status = 'premium'
WHERE user_id IN (
    SELECT user_id
    FROM orders
    GROUP BY user_id
    HAVING SUM(total_amount) > 1000
);

-- ========================================
-- 4. UPDATE with JOIN (MySQL specific)
-- ========================================

-- Update based on data from another table
UPDATE products p
JOIN categories c ON p.category_id = c.category_id
SET p.category_name = c.category_name;

-- Update with conditions across tables
UPDATE orders o
JOIN users u ON o.user_id = u.user_id
SET o.discount_percent = 10
WHERE u.status = 'premium';

-- ========================================
-- 5. DELETE - Removing Records
-- ========================================

-- Basic DELETE - Single row
DELETE FROM users WHERE user_id = 1;

-- Delete multiple rows
DELETE FROM users WHERE country = 'USA';

-- Delete with multiple conditions
DELETE FROM users
WHERE country = 'USA' AND age < 18;

-- Delete with subquery
DELETE FROM users
WHERE user_id IN (
    SELECT user_id FROM inactive_users
);

-- Delete all rows (but keep table structure)
DELETE FROM temp_table;

-- ========================================
-- 6. TRUNCATE - Fast Delete All
-- ========================================

-- Delete all rows quickly (resets AUTO_INCREMENT)
TRUNCATE TABLE temp_table;

-- TRUNCATE vs DELETE:
-- TRUNCATE is faster, resets AUTO_INCREMENT, cannot be rolled back (in most cases)
-- DELETE is slower, keeps AUTO_INCREMENT counter, can be rolled back

-- ========================================
-- 7. REPLACE - INSERT or UPDATE
-- ========================================

-- REPLACE acts like INSERT, but if duplicate key exists, it deletes the old row first
REPLACE INTO users (user_id, username, email)
VALUES (1, 'john_updated', 'john.new@example.com');

-- REPLACE multiple rows
REPLACE INTO settings (setting_key, setting_value) VALUES
    ('site_name', 'My Website'),
    ('site_email', 'admin@example.com'),
    ('posts_per_page', '10');

-- ========================================
-- 8. INSERT ... ON DUPLICATE KEY UPDATE
-- ========================================

-- Update if duplicate key, insert if not
INSERT INTO users (user_id, username, email, login_count)
VALUES (1, 'john_doe', 'john@example.com', 1)
ON DUPLICATE KEY UPDATE
    login_count = login_count + 1,
    updated_at = NOW();

-- Example with multiple columns
INSERT INTO product_views (product_id, view_count, last_viewed)
VALUES (123, 1, NOW())
ON DUPLICATE KEY UPDATE
    view_count = view_count + 1,
    last_viewed = NOW();

-- Using VALUES() function to reference the value that would have been inserted
INSERT INTO inventory (product_id, quantity)
VALUES (1, 10)
ON DUPLICATE KEY UPDATE
    quantity = quantity + VALUES(quantity);

-- ========================================
-- 9. SAFE UPDATE MODE
-- ========================================

-- MySQL Workbench and some tools enable safe update mode
-- This prevents UPDATE/DELETE without WHERE clause or with non-key WHERE

-- Disable safe update mode (use carefully!)
SET SQL_SAFE_UPDATES = 0;

-- Your update/delete queries here

-- Re-enable safe update mode
SET SQL_SAFE_UPDATES = 1;

-- ========================================
-- 10. TRANSACTIONS
-- ========================================

-- Start transaction
START TRANSACTION;
-- or
BEGIN;

-- Multiple operations
INSERT INTO accounts (user_id, balance) VALUES (1, 1000);
UPDATE accounts SET balance = balance - 100 WHERE user_id = 1;
UPDATE accounts SET balance = balance + 100 WHERE user_id = 2;

-- Commit changes (make permanent)
COMMIT;

-- Or rollback (undo all changes)
-- ROLLBACK;

-- Example with rollback on error
START TRANSACTION;

INSERT INTO orders (user_id, total_amount) VALUES (1, 500);
-- If this fails, roll back
UPDATE accounts SET balance = balance - 500 WHERE user_id = 1;

-- Check if balance is sufficient
SELECT balance FROM accounts WHERE user_id = 1;
-- If balance < 0, ROLLBACK; otherwise, COMMIT;

-- ========================================
-- 11. PRACTICAL EXAMPLES
-- ========================================

-- Example 1: User Registration
START TRANSACTION;

INSERT INTO users (username, email, password_hash, created_at)
VALUES ('newuser', 'newuser@example.com', 'hashed_password', NOW());

SET @user_id = LAST_INSERT_ID();

INSERT INTO user_profiles (user_id, display_name)
VALUES (@user_id, 'New User');

INSERT INTO user_settings (user_id, email_notifications, theme)
VALUES (@user_id, TRUE, 'light');

COMMIT;

-- Example 2: Order Processing
START TRANSACTION;

-- Create order
INSERT INTO orders (user_id, total_amount, status, created_at)
VALUES (1, 250.00, 'pending', NOW());

SET @order_id = LAST_INSERT_ID();

-- Add order items
INSERT INTO order_items (order_id, product_id, quantity, price) VALUES
    (@order_id, 1, 2, 50.00),
    (@order_id, 3, 1, 150.00);

-- Update product stock
UPDATE products SET stock = stock - 2 WHERE product_id = 1;
UPDATE products SET stock = stock - 1 WHERE product_id = 3;

-- Update user's total orders
UPDATE users
SET total_orders = total_orders + 1
WHERE user_id = 1;

COMMIT;

-- Example 3: Soft Delete Pattern
-- Instead of DELETE, mark as deleted
UPDATE users
SET
    is_deleted = TRUE,
    deleted_at = NOW()
WHERE user_id = 1;

-- Query active users only
SELECT * FROM users WHERE is_deleted = FALSE;

-- Example 4: Archiving Old Data
START TRANSACTION;

-- Copy to archive table
INSERT INTO orders_archive
SELECT * FROM orders
WHERE order_date < DATE_SUB(NOW(), INTERVAL 1 YEAR);

-- Delete from main table
DELETE FROM orders
WHERE order_date < DATE_SUB(NOW(), INTERVAL 1 YEAR);

COMMIT;

-- ========================================
-- 12. BATCH OPERATIONS
-- ========================================

-- Batch INSERT (more efficient than multiple single inserts)
INSERT INTO logs (user_id, action, timestamp) VALUES
    (1, 'login', NOW()),
    (2, 'logout', NOW()),
    (1, 'view_page', NOW()),
    (3, 'purchase', NOW()),
    (2, 'login', NOW());

-- Batch UPDATE with CASE
UPDATE products
SET stock = CASE product_id
    WHEN 1 THEN 100
    WHEN 2 THEN 150
    WHEN 3 THEN 200
    ELSE stock
END
WHERE product_id IN (1, 2, 3);

-- ========================================
-- 13. CONDITIONAL OPERATIONS
-- ========================================

-- Update only if certain condition is met
UPDATE products
SET stock = stock - 1
WHERE product_id = 1 AND stock > 0;

-- Check affected rows
SELECT ROW_COUNT();  -- Returns number of affected rows

-- Example: Decrement stock only if available
UPDATE products
SET stock = stock - @quantity
WHERE product_id = @product_id
  AND stock >= @quantity;

-- Check if update was successful
SELECT ROW_COUNT() AS rows_affected;

-- ========================================
-- 14. DELETE with JOIN
-- ========================================

-- Delete from one table based on another
DELETE u
FROM users u
JOIN inactive_accounts ia ON u.user_id = ia.user_id
WHERE ia.inactive_days > 365;

-- Delete orphaned records
DELETE oi
FROM order_items oi
LEFT JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

-- ========================================
-- 15. BEST PRACTICES
-- ========================================

-- Always use WHERE clause with UPDATE/DELETE
-- Good:
UPDATE users SET status = 'active' WHERE user_id = 1;

-- Dangerous (updates all rows):
-- UPDATE users SET status = 'active';

-- Use transactions for multiple related operations
START TRANSACTION;
-- Multiple operations
COMMIT;

-- Backup before bulk operations
CREATE TABLE users_backup AS SELECT * FROM users;

-- Test with SELECT before UPDATE/DELETE
SELECT * FROM users WHERE age < 18;  -- Test condition first
-- If results look correct:
DELETE FROM users WHERE age < 18;

-- Use LIMIT with DELETE for safety
DELETE FROM logs WHERE created_at < '2024-01-01' LIMIT 1000;

-- ========================================
-- 16. ERROR HANDLING
-- ========================================

-- Check for errors in procedures/scripts
START TRANSACTION;

-- Your operations
INSERT INTO orders (user_id, amount) VALUES (1, 100);

-- If everything OK
COMMIT;

-- If error occurred
-- ROLLBACK;

-- ========================================
-- 17. PERFORMANCE TIPS
-- ========================================

-- Use batch operations instead of loops
-- Good:
INSERT INTO logs (user_id, action) VALUES (1, 'login'), (2, 'logout'), (3, 'signup');

-- Less efficient:
-- INSERT INTO logs (user_id, action) VALUES (1, 'login');
-- INSERT INTO logs (user_id, action) VALUES (2, 'logout');
-- INSERT INTO logs (user_id, action) VALUES (3, 'signup');

-- Use indexes on WHERE clause columns
-- For: WHERE user_id = 1
-- Create: CREATE INDEX idx_user_id ON orders(user_id);

-- Disable indexes during bulk insert (if appropriate)
-- ALTER TABLE table_name DISABLE KEYS;
-- -- Bulk insert operations
-- ALTER TABLE table_name ENABLE KEYS;

-- ========================================
-- END OF INSERT, UPDATE, DELETE TUTORIAL
-- ========================================
