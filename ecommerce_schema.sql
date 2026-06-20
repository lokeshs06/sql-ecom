-- ==============================================================================
-- 1. COMPLETE MySQL SCRIPT FOR E-COMMERCE DATABASE
-- ==============================================================================

-- ==============================================================================
-- 2. DATABASE CREATION SCRIPT
-- ==============================================================================
CREATE DATABASE IF NOT EXISTS ecommerce;
USE ecommerce;

-- ==============================================================================
-- 3. TABLE CREATION SCRIPTS & 6. NORMALIZED SCHEMA WITH order_items
-- ==============================================================================

-- Table: customers
CREATE TABLE customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    address TEXT
);

-- Table: products
CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    description TEXT
);

-- Table: orders
CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
);

-- Table: order_items
-- Note: Created to normalize the relationship between orders and products.
CREATE TABLE order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- ==============================================================================
-- 4. SAMPLE DATA INSERTION SCRIPTS
-- ==============================================================================

-- Insert minimum 5 records into customers
INSERT INTO customers (name, email, address) VALUES
('Alice Smith', 'alice@example.com', '123 Apple St, New York, NY'),
('Bob Johnson', 'bob@example.com', '456 Banana Rd, Los Angeles, CA'),
('Charlie Brown', 'charlie@example.com', '789 Cherry Ave, Chicago, IL'),
('David Wilson', 'david@example.com', '101 Date Blvd, Houston, TX'),
('Eva Green', 'eva@example.com', '202 Elderberry Ln, Miami, FL');

-- Insert minimum 5 records into products
INSERT INTO products (name, price, description) VALUES
('Product A', 10.00, 'High quality Product A'),
('Product B', 20.00, 'Reliable Product B'),
('Product C', 30.00, 'Premium Product C'),
('Product D', 150.00, 'Exclusive Product D'),
('Product E', 200.00, 'Luxury Product E');

-- Insert minimum 5 records into orders
-- Using dates relative to current to ensure "last 30 days" query works.
INSERT INTO orders (customer_id, order_date, total_amount) VALUES
(1, CURRENT_DATE() - INTERVAL 5 DAY, 20.00),   -- Order 1: Alice buys 2x Product A
(2, CURRENT_DATE() - INTERVAL 15 DAY, 180.00), -- Order 2: Bob buys 1x A, 1x B, 1x D
(3, CURRENT_DATE() - INTERVAL 45 DAY, 30.00),  -- Order 3: Charlie buys 1x C (Older than 30 days)
(4, CURRENT_DATE() - INTERVAL 10 DAY, 200.00), -- Order 4: David buys 1x E
(5, CURRENT_DATE() - INTERVAL 2 DAY, 160.00);  -- Order 5: Eva buys 1x A, 1x D

-- Insert corresponding records into order_items
INSERT INTO order_items (order_id, product_id, quantity) VALUES
(1, 1, 2), -- Order 1 contains 2x Product A
(2, 1, 1), -- Order 2 contains 1x Product A
(2, 2, 1), -- Order 2 contains 1x Product B
(2, 4, 1), -- Order 2 contains 1x Product D
(3, 3, 1), -- Order 3 contains 1x Product C
(4, 5, 1), -- Order 4 contains 1x Product E
(5, 1, 1), -- Order 5 contains 1x Product A
(5, 4, 1); -- Order 5 contains 1x Product D

-- ==============================================================================
-- 5. ALL REQUIRED QUERIES
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- Query 1: Retrieve all customers who have placed an order in the last 30 days.
-- Explanation: We join customers and orders tables and filter using the order_date 
-- being greater than or equal to the current date minus 30 days.
-- ------------------------------------------------------------------------------
SELECT c.id AS `Customer ID`, 
       c.name AS `Customer Name`, 
       c.email AS `Email`, 
       o.order_date AS `Order Date`
FROM customers c
JOIN orders o ON c.id = o.customer_id
WHERE o.order_date >= CURRENT_DATE() - INTERVAL 30 DAY;

-- ------------------------------------------------------------------------------
-- Query 2: Get the total amount of all orders placed by each customer.
-- Explanation: We group by customer name and sum the total_amount of their orders.
-- ------------------------------------------------------------------------------
SELECT c.name AS `Customer Name`, 
       SUM(o.total_amount) AS `Total Orders Amount`
FROM customers c
JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name;

-- ------------------------------------------------------------------------------
-- Query 3: Update the price of Product C to 45.00.
-- Explanation: We use the UPDATE statement to modify the price column 
-- specifically for the row where the product name is 'Product C'.
-- ------------------------------------------------------------------------------
UPDATE products
SET price = 45.00
WHERE name = 'Product C';

-- ------------------------------------------------------------------------------
-- Query 4: Add a new column discount to the products table.
-- Explanation: We use ALTER TABLE to modify the table structure, adding a new 
-- column named 'discount' with a DECIMAL(5,2) data type and default 0.00.
-- ------------------------------------------------------------------------------
ALTER TABLE products
ADD COLUMN discount DECIMAL(5,2) DEFAULT 0.00;

-- ------------------------------------------------------------------------------
-- Query 5: Retrieve the top 3 products with the highest price.
-- Explanation: We order the products by price in descending order (highest first)
-- and use LIMIT 3 to only return the top three results.
-- ------------------------------------------------------------------------------
SELECT name AS `Product Name`, 
       price AS `Price`
FROM products
ORDER BY price DESC
LIMIT 3;

-- ------------------------------------------------------------------------------
-- Query 6: Get the names of customers who have ordered Product A.
-- Explanation: We join customers, orders, order_items, and products tables 
-- to connect a customer to the specific product they ordered, then filter by Product A.
-- ------------------------------------------------------------------------------
SELECT DISTINCT c.name AS `Customer Name`, 
                p.name AS `Product Name`
FROM customers c
JOIN orders o ON c.id = o.customer_id
JOIN order_items oi ON o.id = oi.order_id
JOIN products p ON oi.product_id = p.id
WHERE p.name = 'Product A';

-- ------------------------------------------------------------------------------
-- Query 7: Join the orders and customers tables to retrieve the customer's name 
-- and order date for each order.
-- Explanation: We perform an INNER JOIN between orders and customers on the 
-- customer_id foreign key to get the details of each order.
-- ------------------------------------------------------------------------------
SELECT c.name AS `Customer Name`, 
       o.order_date AS `Order Date`, 
       o.total_amount AS `Order Total`
FROM orders o
INNER JOIN customers c ON o.customer_id = c.id;

-- ------------------------------------------------------------------------------
-- Query 8: Retrieve the orders with a total amount greater than 150.00.
-- Explanation: We select from the orders table (joined with customers to get the name)
-- and use the WHERE clause to filter for total_amount > 150.00.
-- ------------------------------------------------------------------------------
SELECT o.id AS `Order ID`, 
       c.name AS `Customer Name`, 
       o.total_amount AS `Total Amount`
FROM orders o
JOIN customers c ON o.customer_id = c.id
WHERE o.total_amount > 150.00;

-- ------------------------------------------------------------------------------
-- Query 9: Normalize the database by creating a separate table for order items.
-- Explanation: The order_items table serves as a junction table to resolve the 
-- Many-to-Many relationship between orders and products. This script has been 
-- built with this normalization in mind from the beginning. See Deliverables doc
-- for further explanation.
-- ------------------------------------------------------------------------------
-- Example implementation shown here (already created and populated above):
-- CREATE TABLE order_items ( ... );
-- INSERT INTO order_items ... ;

-- ------------------------------------------------------------------------------
-- Query 10: Retrieve the average total of all orders.
-- Explanation: We use the AVG() aggregate function on the total_amount column 
-- to calculate the mean of all order totals.
-- ------------------------------------------------------------------------------
SELECT AVG(total_amount) AS `Average Order Amount`
FROM orders;
