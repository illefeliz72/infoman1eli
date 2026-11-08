CREATE DATABASE IF NOT EXISTS infoman1_bookstore;
USE infoman1_bookstore;

DROP TABLE IF EXISTS sales;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS colors;
DROP TABLE IF EXISTS sizes;

CREATE TABLE products (
product_id INT PRIMARY KEY AUTO_INCREMENT,
product_name VARCHAR(100),
sku VARCHAR(30),
price DECIMAL(10,2),
stock_quantity INT,
status VARCHAR(20)
);

CREATE TABLE sales (
sale_id INT PRIMARY KEY AUTO_INCREMENT,
product_id INT,
sale_date DATE,
quantity INT,
FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE employees (
employee_id INT PRIMARY KEY,
employee_name VARCHAR(100) NOT NULL,
manager_id INT
);

CREATE TABLE colors (
color_name VARCHAR(30) PRIMARY KEY
);

CREATE TABLE sizes (
size_name VARCHAR(10) PRIMARY KEY
);

INSERT INTO products (product_name, sku, price, stock_quantity, status) VALUES
('Notebook', 'NB-001', 45.00, 100, 'Active'),
('Ballpen', 'BP-001', 15.00, 250, 'Active'),
('USB Drive', 'USB-001', 350.00, 30, 'Active'),
('Ruler', 'RL-001', 25.00, 80, 'Active'),
('Eraser', 'ER-001', 10.00, 200, 'Active');

INSERT INTO sales (product_id, sale_date, quantity) VALUES
(1, '2026-08-10', 5),
(2, '2026-08-11', 10);

INSERT INTO employees VALUES
(1, 'Lea Ramos', NULL),
(2, 'Carlo Reyes', 1),
(3, 'Dana Cruz', 1);

INSERT INTO colors VALUES ('Red'), ('Blue'), ('Green');
INSERT INTO sizes VALUES ('S'), ('M'), ('L');

INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Scientific Calculator', 'CALC-SCI-001', 850.00, 20, 'Active');

SELECT * FROM products WHERE sku = 'CALC-SCI-001';

INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Compass', 'CMP-001', 120.00, 50, 'Active');

SELECT * FROM products WHERE sku = 'CMP-001';

SELECT product_id, product_name, price
FROM products
WHERE product_id = 6;

UPDATE products
SET price = 875.00
WHERE product_id = 6;

SELECT product_id, product_name, price
FROM products
WHERE product_id = 6;

SELECT product_id, product_name, sku
FROM products
WHERE product_id = 5;

DELETE FROM products
WHERE product_id = 5;

SELECT product_id, product_name, sku
FROM products
WHERE product_id = 5;

SELECT
e.employee_id,
e.employee_name AS employee,
m.employee_name AS manager
FROM employees e
LEFT JOIN employees m
ON e.manager_id = m.employee_id;

SELECT
c.color_name,
s.size_name
FROM colors c
CROSS JOIN sizes s;

SELECT COUNT(*) AS total_variants
FROM colors
CROSS JOIN sizes;

ALTER TABLE products
ADD COLUMN contact_number VARCHAR(20);

DESCRIBE products;

ALTER TABLE products
MODIFY COLUMN product_name VARCHAR(100) NOT NULL;

INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Stapler', 'STP-001', 150.00, 15, 'Active');

ALTER TABLE products
ADD CONSTRAINT unique_sku UNIQUE (sku);

INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Highlighter', 'HL-001', 35.00, 60, 'Active');

ALTER TABLE products
ADD CONSTRAINT check_positive_price CHECK (price > 0);

INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Correction Tape', 'CT-001', 45.00, 40, 'Active');