# E-Commerce Simple SQL Database Solution

This directory contains the SQL script for the Simple E-Commerce System database. 
You can find the full script in the `ecommerce_schema.sql` file.

Below are the details regarding the database normalization and the expected outputs of the queries within the script.

## 7. Explanation of Database Normalization

**Why normalization is required:**
Before normalization, there was a Many-to-Many (M:N) relationship between `orders` and `products`. An order can contain many products, and a product can be part of many different orders. If we tried to store products directly inside the `orders` table (e.g., using a comma-separated list of product IDs), it would violate the First Normal Form (1NF). Creating multiple columns like `product_1`, `product_2` would also be inflexible, hard to query, and cause null-value bloat.

**Which normal form is achieved:**
By introducing the `order_items` junction (or bridge) table, we resolve the M:N relationship into two One-to-Many (1:N) relationships. The schema now achieves **Third Normal Form (3NF)**. Every table has a primary key, there are no repeating groups (1NF), all non-key attributes depend on the entire primary key (2NF), and there are no transitive dependencies between non-key attributes (3NF).

**Benefits of the new design:**
1. **Eliminates Redundancy:** Data isn't duplicated. The `products` table stores product details once, and `orders` stores the overarching order details once.
2. **Scalability:** An order can easily contain any number of products without altering the table structure.
3. **Data Integrity:** Foreign keys on `order_items` ensure that an order item cannot reference a non-existent order or product.
4. **Query Efficiency:** It makes aggregate queries much easier and more accurate (e.g., finding out exactly how many units of "Product A" were sold across all orders).

---

## 8. Expected Sample Outputs for Every Query

Based on the realistic sample data provided in the `ecommerce_schema.sql` script, here is what each query will output:

### Query 1: Customers who placed an order in the last 30 days
*(Assuming the script is executed in mid-June 2026)*

| Customer ID | Customer Name | Email | Order Date |
| :--- | :--- | :--- | :--- |
| 1 | Alice Smith | alice@example.com | 2026-06-15 |
| 2 | Bob Johnson | bob@example.com | 2026-06-05 |
| 4 | David Wilson | david@example.com | 2026-06-10 |
| 5 | Eva Green | eva@example.com | 2026-06-18 |

*(Note: Charlie Brown's order was 45 days ago, so he is excluded).*

### Query 2: Total amount of all orders placed by each customer

| Customer Name | Total Orders Amount |
| :--- | :--- |
| Alice Smith | 20.00 |
| Bob Johnson | 180.00 |
| Charlie Brown | 30.00 |
| David Wilson | 200.00 |
| Eva Green | 160.00 |

### Query 3: Update the price of Product C to 45.00

**Output:** 
```text
Query OK, 1 row affected. Rows matched: 1  Changed: 1  Warnings: 0
```

### Query 4: Add a new column discount to the products table

**Output:** 
```text
Query OK, 5 rows affected. Records: 5  Duplicates: 0  Warnings: 0
```
*(A new `discount` column with a default of `0.00` is appended to the schema).*

### Query 5: Retrieve the top 3 products with the highest price
*(Executed after Query 3 has updated Product C's price)*

| Product Name | Price |
| :--- | :--- |
| Product E | 200.00 |
| Product D | 150.00 |
| Product C | 45.00 |

### Query 6: Get the names of customers who have ordered Product A

| Customer Name | Product Name |
| :--- | :--- |
| Alice Smith | Product A |
| Bob Johnson | Product A |
| Eva Green | Product A |

### Query 7: Join orders and customers tables

| Customer Name | Order Date | Order Total |
| :--- | :--- | :--- |
| Alice Smith | 2026-06-15 | 20.00 |
| Bob Johnson | 2026-06-05 | 180.00 |
| Charlie Brown | 2026-05-06 | 30.00 |
| David Wilson | 2026-06-10 | 200.00 |
| Eva Green | 2026-06-18 | 160.00 |

### Query 8: Orders with a total amount greater than 150.00

| Order ID | Customer Name | Total Amount |
| :--- | :--- | :--- |
| 2 | Bob Johnson | 180.00 |
| 4 | David Wilson | 200.00 |
| 5 | Eva Green | 160.00 |

### Query 9: Normalize the database by creating a separate table for order items
*(This requirement involves database design rather than a data retrieval query. The execution of this script successfully creates the `order_items` table and structures the database in 3rd Normal Form. Please refer to **Section 7** above for the detailed explanation of this normalization).*

### Query 10: Retrieve the average total of all orders

| Average Order Amount |
| :--- |
| 118.000000 | 

*(Calculation: (20 + 180 + 30 + 200 + 160) / 5)*
