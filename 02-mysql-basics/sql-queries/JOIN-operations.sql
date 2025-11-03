-- ========================================
-- JOIN OPERATIONS TUTORIAL
-- Complete guide to combining tables in MySQL
-- ========================================

-- ========================================
-- SAMPLE DATA SETUP
-- ========================================

-- Create sample tables for demonstrations
CREATE TABLE IF NOT EXISTS customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    country VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    total_amount DECIMAL(10, 2)
);

CREATE TABLE IF NOT EXISTS products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category_id INT,
    price DECIMAL(10, 2)
);

CREATE TABLE IF NOT EXISTS categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(50)
);

-- Insert sample data
INSERT INTO customers VALUES
    (1, 'John Doe', 'USA'),
    (2, 'Jane Smith', 'Canada'),
    (3, 'Bob Johnson', 'UK'),
    (4, 'Alice Williams', 'USA'),
    (5, 'Charlie Brown', 'Australia');

INSERT INTO orders VALUES
    (101, 1, '2024-01-15', 250.00),
    (102, 1, '2024-02-20', 180.50),
    (103, 2, '2024-01-10', 420.00),
    (104, 3, '2024-03-05', 95.25),
    (105, 1, '2024-03-15', 310.75);

INSERT INTO categories VALUES
    (1, 'Electronics'),
    (2, 'Clothing'),
    (3, 'Books'),
    (4, 'Home & Garden');

INSERT INTO products VALUES
    (1, 'Laptop', 1, 999.99),
    (2, 'T-Shirt', 2, 19.99),
    (3, 'Novel', 3, 14.99),
    (4, 'Headphones', 1, 79.99),
    (5, 'Jeans', 2, 49.99),
    (6, 'Garden Tools', 4, 89.99);

-- ========================================
-- 1. INNER JOIN
-- Returns only matching rows from both tables
-- ========================================

-- Basic INNER JOIN
SELECT
    c.customer_name,
    o.order_id,
    o.order_date,
    o.total_amount
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id;

-- Alternative syntax (implicit join - not recommended)
SELECT
    c.customer_name,
    o.order_id
FROM customers c, orders o
WHERE c.customer_id = o.customer_id;

-- INNER JOIN with multiple conditions
SELECT
    c.customer_name,
    o.order_id,
    o.total_amount
FROM customers c
INNER JOIN orders o
    ON c.customer_id = o.customer_id
    AND o.total_amount > 200;

-- INNER JOIN with WHERE clause
SELECT
    c.customer_name,
    o.order_id,
    o.total_amount
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE c.country = 'USA'
ORDER BY o.total_amount DESC;

-- ========================================
-- 2. LEFT JOIN (LEFT OUTER JOIN)
-- Returns all rows from left table, matching rows from right
-- NULL for non-matching right table columns
-- ========================================

-- Basic LEFT JOIN
SELECT
    c.customer_name,
    o.order_id,
    o.total_amount
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id;

-- Find customers with no orders
SELECT
    c.customer_name,
    c.country
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- LEFT JOIN with aggregation
SELECT
    c.customer_name,
    COUNT(o.order_id) AS order_count,
    COALESCE(SUM(o.total_amount), 0) AS total_spent
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name;

-- ========================================
-- 3. RIGHT JOIN (RIGHT OUTER JOIN)
-- Returns all rows from right table, matching rows from left
-- NULL for non-matching left table columns
-- ========================================

-- Basic RIGHT JOIN
SELECT
    c.customer_name,
    o.order_id,
    o.total_amount
FROM orders o
RIGHT JOIN customers c ON c.customer_id = o.customer_id;

-- Note: RIGHT JOIN can usually be rewritten as LEFT JOIN
-- This is equivalent to the previous query:
SELECT
    c.customer_name,
    o.order_id,
    o.total_amount
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id;

-- ========================================
-- 4. FULL OUTER JOIN
-- MySQL doesn't support FULL OUTER JOIN directly
-- Use UNION of LEFT and RIGHT JOIN
-- ========================================

-- Simulate FULL OUTER JOIN
SELECT
    c.customer_name,
    o.order_id,
    o.total_amount
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id

UNION

SELECT
    c.customer_name,
    o.order_id,
    o.total_amount
FROM customers c
RIGHT JOIN orders o ON c.customer_id = o.customer_id;

-- ========================================
-- 5. CROSS JOIN
-- Returns Cartesian product (all combinations)
-- ========================================

-- Basic CROSS JOIN
SELECT
    c.customer_name,
    p.product_name
FROM customers c
CROSS JOIN products p;

-- CROSS JOIN with condition (similar to INNER JOIN)
SELECT
    c.customer_name,
    p.product_name
FROM customers c
CROSS JOIN products p
WHERE p.price < 100;

-- ========================================
-- 6. SELF JOIN
-- Joining a table to itself
-- ========================================

-- Example: Employee hierarchy
CREATE TABLE IF NOT EXISTS employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100),
    manager_id INT
);

INSERT INTO employees VALUES
    (1, 'CEO', NULL),
    (2, 'Manager 1', 1),
    (3, 'Manager 2', 1),
    (4, 'Employee 1', 2),
    (5, 'Employee 2', 2),
    (6, 'Employee 3', 3);

-- Self join to show employee and their manager
SELECT
    e.employee_name AS employee,
    m.employee_name AS manager
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.employee_id;

-- Find employees with the same manager
SELECT
    e1.employee_name AS employee1,
    e2.employee_name AS employee2,
    m.employee_name AS common_manager
FROM employees e1
JOIN employees e2 ON e1.manager_id = e2.manager_id
JOIN employees m ON e1.manager_id = m.employee_id
WHERE e1.employee_id < e2.employee_id;

-- ========================================
-- 7. MULTIPLE JOINS
-- Joining more than two tables
-- ========================================

-- Three table join
SELECT
    c.customer_name,
    o.order_id,
    o.order_date,
    p.product_name,
    p.price
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN products p ON o.order_id = p.product_id;

-- Four table join with categories
SELECT
    c.customer_name,
    p.product_name,
    cat.category_name,
    p.price
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN products p ON o.order_id = p.product_id
JOIN categories cat ON p.category_id = cat.category_id;

-- Mixed join types
SELECT
    c.customer_name,
    COUNT(o.order_id) AS order_count,
    cat.category_name
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
LEFT JOIN products p ON o.order_id = p.product_id
LEFT JOIN categories cat ON p.category_id = cat.category_id
GROUP BY c.customer_id, c.customer_name, cat.category_name;

-- ========================================
-- 8. JOIN with Subqueries
-- ========================================

-- Join with derived table
SELECT
    c.customer_name,
    summary.total_orders,
    summary.total_spent
FROM customers c
JOIN (
    SELECT
        customer_id,
        COUNT(*) AS total_orders,
        SUM(total_amount) AS total_spent
    FROM orders
    GROUP BY customer_id
) AS summary ON c.customer_id = summary.customer_id;

-- Join with subquery in WHERE
SELECT
    c.customer_name,
    o.total_amount
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.total_amount > (
    SELECT AVG(total_amount) FROM orders
);

-- ========================================
-- 9. JOIN with Aggregation
-- ========================================

-- Count related records
SELECT
    c.customer_name,
    COUNT(o.order_id) AS order_count
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name;

-- Sum and average
SELECT
    c.customer_name,
    COUNT(o.order_id) AS order_count,
    SUM(o.total_amount) AS total_spent,
    AVG(o.total_amount) AS avg_order_value
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING total_spent > 300;

-- Multiple aggregations
SELECT
    cat.category_name,
    COUNT(p.product_id) AS product_count,
    AVG(p.price) AS avg_price,
    MIN(p.price) AS min_price,
    MAX(p.price) AS max_price
FROM categories cat
LEFT JOIN products p ON cat.category_id = p.category_id
GROUP BY cat.category_id, cat.category_name;

-- ========================================
-- 10. USING Clause (simplified ON)
-- When join columns have the same name
-- ========================================

-- Instead of ON
SELECT *
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id;

-- Can use USING (if column names match)
SELECT *
FROM customers
JOIN orders USING (customer_id);

-- Multiple columns
-- JOIN table USING (column1, column2);

-- ========================================
-- 11. NATURAL JOIN
-- Automatically joins on columns with same name
-- Use with caution!
-- ========================================

-- Natural join (not recommended - implicit matching)
SELECT *
FROM customers
NATURAL JOIN orders;

-- Equivalent to:
SELECT *
FROM customers c
JOIN orders o USING (customer_id);

-- ========================================
-- 12. Practical Examples
-- ========================================

-- Example 1: Customer order history with totals
SELECT
    c.customer_id,
    c.customer_name,
    c.country,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT YEAR(o.order_date)) AS years_active,
    SUM(o.total_amount) AS lifetime_value,
    MAX(o.order_date) AS last_order_date,
    DATEDIFF(CURDATE(), MAX(o.order_date)) AS days_since_last_order
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.country
ORDER BY lifetime_value DESC;

-- Example 2: Product sales report
SELECT
    cat.category_name,
    p.product_name,
    p.price,
    COUNT(o.order_id) AS times_ordered,
    SUM(o.total_amount) AS total_revenue
FROM categories cat
LEFT JOIN products p ON cat.category_id = p.category_id
LEFT JOIN orders o ON p.product_id = o.order_id
GROUP BY cat.category_name, p.product_id, p.product_name, p.price
ORDER BY total_revenue DESC;

-- Example 3: Find customers who ordered specific category
SELECT DISTINCT
    c.customer_name,
    cat.category_name
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN products p ON o.order_id = p.product_id
JOIN categories cat ON p.category_id = cat.category_id
WHERE cat.category_name = 'Electronics';

-- Example 4: Customers who haven't ordered in 90 days
SELECT
    c.customer_name,
    c.country,
    MAX(o.order_date) AS last_order_date,
    DATEDIFF(CURDATE(), MAX(o.order_date)) AS days_since_order
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.country
HAVING days_since_order > 90;

-- Example 5: Complex reporting query
SELECT
    c.country,
    COUNT(DISTINCT c.customer_id) AS customer_count,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_revenue,
    AVG(o.total_amount) AS avg_order_value,
    SUM(o.total_amount) / COUNT(DISTINCT c.customer_id) AS revenue_per_customer
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.country
ORDER BY total_revenue DESC;

-- ========================================
-- 13. JOIN Performance Tips
-- ========================================

-- 1. Use indexes on join columns
CREATE INDEX idx_customer_id ON orders(customer_id);
CREATE INDEX idx_category_id ON products(category_id);

-- 2. Join on indexed columns when possible
-- Good: JOIN orders o ON c.customer_id = o.customer_id (indexed)
-- Slow: JOIN orders o ON DATE(o.order_date) = DATE(c.created_at) (function on column)

-- 3. Filter early with WHERE
-- Good:
SELECT *
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE c.country = 'USA';  -- Filter reduces join size

-- 4. Use EXPLAIN to analyze queries
EXPLAIN SELECT *
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id;

-- 5. Consider derived tables for complex aggregations
SELECT
    c.customer_name,
    stats.order_count
FROM customers c
JOIN (
    SELECT customer_id, COUNT(*) AS order_count
    FROM orders
    GROUP BY customer_id
) stats ON c.customer_id = stats.customer_id;

-- ========================================
-- 14. Common JOIN Patterns
-- ========================================

-- Pattern: Find records in A but not in B
SELECT c.*
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- Pattern: Find records in both A and B
SELECT c.*
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id;

-- Pattern: Find records in A or B or both
-- (requires UNION)
SELECT customer_id FROM customers
UNION
SELECT customer_id FROM orders;

-- Pattern: Latest record per group
SELECT c.customer_name, o1.order_date, o1.total_amount
FROM customers c
JOIN orders o1 ON c.customer_id = o1.customer_id
LEFT JOIN orders o2 ON
    c.customer_id = o2.customer_id
    AND o1.order_date < o2.order_date
WHERE o2.order_id IS NULL;

-- ========================================
-- 15. Common Mistakes to Avoid
-- ========================================

-- Mistake 1: Missing WHERE with JOIN condition
-- Bad (Cartesian product):
-- SELECT * FROM customers, orders;

-- Good:
SELECT * FROM customers c
JOIN orders o ON c.customer_id = o.customer_id;

-- Mistake 2: Using columns without table prefix in multi-table queries
-- Bad (ambiguous):
-- SELECT customer_id FROM customers JOIN orders;

-- Good:
SELECT c.customer_id
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id;

-- Mistake 3: Wrong JOIN type
-- If you need all customers, use LEFT JOIN, not INNER JOIN
SELECT c.customer_name, COUNT(o.order_id)
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id  -- Not INNER JOIN
GROUP BY c.customer_id, c.customer_name;

-- ========================================
-- END OF JOIN OPERATIONS TUTORIAL
-- ========================================

-- Clean up sample tables (optional)
-- DROP TABLE IF EXISTS customers, orders, products, categories, employees;
