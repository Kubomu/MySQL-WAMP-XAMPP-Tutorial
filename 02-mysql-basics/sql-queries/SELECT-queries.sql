-- ========================================
-- SELECT QUERIES TUTORIAL
-- Complete guide to querying data in MySQL
-- ========================================

-- ========================================
-- 1. BASIC SELECT STATEMENTS
-- ========================================

-- Select all columns from a table
SELECT * FROM users;

-- Select specific columns
SELECT username, email FROM users;

-- Select with alias (renaming columns)
SELECT
    username AS user_name,
    email AS email_address
FROM users;

-- ========================================
-- 2. WHERE CLAUSE - FILTERING DATA
-- ========================================

-- Basic WHERE clause
SELECT * FROM users WHERE age > 18;

-- Multiple conditions with AND
SELECT * FROM users
WHERE age >= 18 AND country = 'USA';

-- Multiple conditions with OR
SELECT * FROM users
WHERE country = 'USA' OR country = 'Canada';

-- Combining AND/OR with parentheses
SELECT * FROM users
WHERE (country = 'USA' OR country = 'Canada')
  AND age >= 18;

-- NOT operator
SELECT * FROM users WHERE NOT country = 'USA';

-- ========================================
-- 3. COMPARISON OPERATORS
-- ========================================

-- Equal to
SELECT * FROM products WHERE price = 29.99;

-- Not equal to
SELECT * FROM products WHERE price != 29.99;
SELECT * FROM products WHERE price <> 29.99;  -- Alternative syntax

-- Greater than / Less than
SELECT * FROM products WHERE price > 50;
SELECT * FROM products WHERE price < 100;

-- Greater than or equal / Less than or equal
SELECT * FROM products WHERE price >= 50;
SELECT * FROM products WHERE price <= 100;

-- BETWEEN operator
SELECT * FROM products
WHERE price BETWEEN 10 AND 50;

-- IN operator (match any value in list)
SELECT * FROM users
WHERE country IN ('USA', 'Canada', 'UK');

-- NOT IN operator
SELECT * FROM users
WHERE country NOT IN ('USA', 'Canada');

-- ========================================
-- 4. PATTERN MATCHING WITH LIKE
-- ========================================

-- Starts with 'John'
SELECT * FROM users WHERE username LIKE 'John%';

-- Ends with 'son'
SELECT * FROM users WHERE username LIKE '%son';

-- Contains 'admin'
SELECT * FROM users WHERE username LIKE '%admin%';

-- Single character wildcard (_)
SELECT * FROM users WHERE phone LIKE '555-____-1234';

-- Case-insensitive search
SELECT * FROM users WHERE email LIKE '%@gmail.com';

-- ========================================
-- 5. NULL VALUES
-- ========================================

-- Find NULL values
SELECT * FROM users WHERE middle_name IS NULL;

-- Find non-NULL values
SELECT * FROM users WHERE middle_name IS NOT NULL;

-- COALESCE - return first non-NULL value
SELECT
    username,
    COALESCE(middle_name, 'N/A') AS middle_name
FROM users;

-- ========================================
-- 6. SORTING RESULTS (ORDER BY)
-- ========================================

-- Sort ascending (default)
SELECT * FROM products ORDER BY price;
SELECT * FROM products ORDER BY price ASC;

-- Sort descending
SELECT * FROM products ORDER BY price DESC;

-- Sort by multiple columns
SELECT * FROM products
ORDER BY category_id ASC, price DESC;

-- Sort with LIMIT
SELECT * FROM products
ORDER BY price DESC
LIMIT 10;  -- Top 10 most expensive

-- ========================================
-- 7. LIMITING RESULTS
-- ========================================

-- Get first 10 rows
SELECT * FROM users LIMIT 10;

-- Pagination: skip first 10, get next 10
SELECT * FROM users LIMIT 10 OFFSET 10;

-- Alternative syntax
SELECT * FROM users LIMIT 10, 10;  -- offset, limit

-- ========================================
-- 8. AGGREGATE FUNCTIONS
-- ========================================

-- Count rows
SELECT COUNT(*) FROM users;
SELECT COUNT(*) AS total_users FROM users;

-- Count non-NULL values
SELECT COUNT(middle_name) FROM users;

-- Count distinct values
SELECT COUNT(DISTINCT country) FROM users;

-- Sum
SELECT SUM(price) AS total_value FROM products;

-- Average
SELECT AVG(price) AS average_price FROM products;

-- Minimum and Maximum
SELECT MIN(price) AS lowest_price FROM products;
SELECT MAX(price) AS highest_price FROM products;

-- Multiple aggregates
SELECT
    COUNT(*) AS total_products,
    AVG(price) AS avg_price,
    MIN(price) AS min_price,
    MAX(price) AS max_price,
    SUM(price) AS total_value
FROM products;

-- ========================================
-- 9. GROUP BY
-- ========================================

-- Group by single column
SELECT country, COUNT(*) AS user_count
FROM users
GROUP BY country;

-- Group by multiple columns
SELECT country, city, COUNT(*) AS user_count
FROM users
GROUP BY country, city;

-- Group with aggregate functions
SELECT
    category_id,
    COUNT(*) AS product_count,
    AVG(price) AS avg_price,
    SUM(stock) AS total_stock
FROM products
GROUP BY category_id;

-- ========================================
-- 10. HAVING CLAUSE (Filter grouped results)
-- ========================================

-- WHERE filters rows, HAVING filters groups
SELECT country, COUNT(*) AS user_count
FROM users
GROUP BY country
HAVING COUNT(*) > 100;

-- Multiple HAVING conditions
SELECT
    category_id,
    COUNT(*) AS product_count,
    AVG(price) AS avg_price
FROM products
GROUP BY category_id
HAVING COUNT(*) > 5 AND AVG(price) > 50;

-- ========================================
-- 11. DISTINCT
-- ========================================

-- Get unique values
SELECT DISTINCT country FROM users;

-- Distinct combination
SELECT DISTINCT country, city FROM users;

-- Count distinct
SELECT COUNT(DISTINCT country) AS country_count FROM users;

-- ========================================
-- 12. SUBQUERIES
-- ========================================

-- Subquery in WHERE clause
SELECT * FROM products
WHERE price > (SELECT AVG(price) FROM products);

-- Subquery with IN
SELECT * FROM users
WHERE user_id IN (
    SELECT user_id FROM orders
    WHERE order_date > '2024-01-01'
);

-- Subquery in SELECT (scalar subquery)
SELECT
    username,
    (SELECT COUNT(*) FROM orders WHERE orders.user_id = users.user_id) AS order_count
FROM users;

-- ========================================
-- 13. CASE STATEMENTS
-- ========================================

-- Simple CASE
SELECT
    product_name,
    price,
    CASE
        WHEN price < 10 THEN 'Cheap'
        WHEN price BETWEEN 10 AND 50 THEN 'Moderate'
        WHEN price > 50 THEN 'Expensive'
        ELSE 'Unknown'
    END AS price_category
FROM products;

-- CASE with multiple conditions
SELECT
    username,
    age,
    CASE
        WHEN age < 18 THEN 'Minor'
        WHEN age BETWEEN 18 AND 65 THEN 'Adult'
        ELSE 'Senior'
    END AS age_group
FROM users;

-- ========================================
-- 14. STRING FUNCTIONS
-- ========================================

-- Concatenation
SELECT CONCAT(first_name, ' ', last_name) AS full_name FROM users;

-- String length
SELECT username, LENGTH(username) AS name_length FROM users;

-- Convert to uppercase/lowercase
SELECT UPPER(username) AS username_upper FROM users;
SELECT LOWER(email) AS email_lower FROM users;

-- Substring
SELECT SUBSTRING(email, 1, 5) AS email_prefix FROM users;

-- Trim whitespace
SELECT TRIM(username) FROM users;

-- Replace
SELECT REPLACE(phone, '-', '') AS phone_clean FROM users;

-- ========================================
-- 15. DATE AND TIME FUNCTIONS
-- ========================================

-- Current date and time
SELECT NOW() AS current_datetime;
SELECT CURDATE() AS current_date;
SELECT CURTIME() AS current_time;

-- Extract parts of date
SELECT
    created_at,
    YEAR(created_at) AS year,
    MONTH(created_at) AS month,
    DAY(created_at) AS day,
    HOUR(created_at) AS hour
FROM orders;

-- Date formatting
SELECT DATE_FORMAT(created_at, '%Y-%m-%d') AS formatted_date FROM orders;
SELECT DATE_FORMAT(created_at, '%W, %M %d, %Y') AS formatted_date FROM orders;

-- Date arithmetic
SELECT DATE_ADD(NOW(), INTERVAL 7 DAY) AS one_week_later;
SELECT DATE_SUB(NOW(), INTERVAL 1 MONTH) AS one_month_ago;

-- Date difference
SELECT DATEDIFF(NOW(), created_at) AS days_since_created FROM orders;

-- ========================================
-- 16. MATH FUNCTIONS
-- ========================================

-- Rounding
SELECT ROUND(price, 2) FROM products;
SELECT CEIL(price) AS price_rounded_up FROM products;
SELECT FLOOR(price) AS price_rounded_down FROM products;

-- Absolute value
SELECT ABS(balance) FROM accounts;

-- Power and square root
SELECT POWER(2, 3) AS two_cubed;  -- 8
SELECT SQRT(16) AS square_root;   -- 4

-- Random number
SELECT RAND() AS random_value;
SELECT FLOOR(RAND() * 100) AS random_integer;

-- ========================================
-- 17. COMBINING RESULTS
-- ========================================

-- UNION (combine results, remove duplicates)
SELECT name FROM customers
UNION
SELECT name FROM suppliers;

-- UNION ALL (keep duplicates)
SELECT name FROM customers
UNION ALL
SELECT name FROM suppliers;

-- ========================================
-- 18. ADVANCED EXAMPLES
-- ========================================

-- Complex query with multiple clauses
SELECT
    category_id,
    COUNT(*) AS product_count,
    AVG(price) AS avg_price,
    MIN(price) AS min_price,
    MAX(price) AS max_price
FROM products
WHERE stock > 0
GROUP BY category_id
HAVING COUNT(*) > 5
ORDER BY avg_price DESC
LIMIT 10;

-- Query with multiple subqueries
SELECT
    p.product_name,
    p.price,
    (SELECT AVG(price) FROM products) AS avg_price,
    p.price - (SELECT AVG(price) FROM products) AS price_diff
FROM products p
WHERE p.price > (SELECT AVG(price) FROM products);

-- Complex filtering with dates
SELECT * FROM orders
WHERE order_date BETWEEN '2024-01-01' AND '2024-12-31'
  AND status IN ('completed', 'shipped')
  AND total_amount > 100
ORDER BY order_date DESC;

-- ========================================
-- 19. PERFORMANCE TIPS
-- ========================================

-- Use specific columns instead of SELECT *
-- Good:
SELECT user_id, username, email FROM users WHERE user_id = 1;

-- Avoid:
SELECT * FROM users WHERE user_id = 1;

-- Use LIMIT when you don't need all rows
SELECT * FROM products ORDER BY created_at DESC LIMIT 100;

-- Use indexes on frequently queried columns
-- (See table creation for index examples)

-- Use EXISTS instead of IN for large subqueries
SELECT * FROM users u
WHERE EXISTS (
    SELECT 1 FROM orders o
    WHERE o.user_id = u.user_id AND o.status = 'completed'
);

-- ========================================
-- 20. COMMON QUERY PATTERNS
-- ========================================

-- Find duplicates
SELECT email, COUNT(*) AS count
FROM users
GROUP BY email
HAVING COUNT(*) > 1;

-- Find records not in another table
SELECT * FROM users
WHERE user_id NOT IN (SELECT user_id FROM orders);

-- Top N per group
SELECT *
FROM (
    SELECT
        category_id,
        product_name,
        price,
        ROW_NUMBER() OVER (PARTITION BY category_id ORDER BY price DESC) AS rn
    FROM products
) AS ranked
WHERE rn <= 3;

-- Calculate running totals (requires MySQL 8.0+)
SELECT
    order_date,
    amount,
    SUM(amount) OVER (ORDER BY order_date) AS running_total
FROM orders;

-- ========================================
-- END OF SELECT QUERIES TUTORIAL
-- ========================================
