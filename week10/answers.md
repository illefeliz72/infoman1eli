# Lab 10 Answers: Safe DML & Data Integrity Practical Test

---

## Task 1 — Safe INSERT

### Insert Statements & Execution Results
```sql
INSERT INTO products (product_name, sku, price, stock_quantity, status) 
VALUES ('Scientific Calculator', 'CALC-SCI-001', 850.00, 20, 'Active');

INSERT INTO products (product_name, sku, price, stock_quantity, status) 
VALUES ('Compass', 'CMP-001', 120.00, 50, 'Active');