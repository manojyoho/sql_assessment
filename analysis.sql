
CREATE TABLE customers (
    id INTEGER PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL
);

CREATE TABLE orders (
    id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(id),
    amount NUMERIC(10, 2) NOT NULL,
    ordered_at DATE NOT NULL
);

CREATE TABLE products (
    id INTEGER PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    attrs JSONB NOT NULL
);

----------------------------------------------

ALTER TABLE customers
ADD COLUMN IF NOT EXISTS city VARCHAR(100);

UPDATE customers
SET city = CASE
    WHEN id = 1 THEN 'Chennai'
    WHEN id = 2 THEN 'Mumbai'
    WHEN id = 3 THEN 'Chennai'
    WHEN id = 4 THEN 'Bangalore'
END
WHERE id IN (1, 2, 3, 4);


SELECT id, name, city
FROM customers
ORDER BY id;
-- Insert the given customers
INSERT INTO customers (id, name, city) VALUES
(1, 'Arun', 'Chennai'),
(2, 'Priya', 'Mumbai'),
(3, 'Rahul', 'Chennai'),
(4, 'Divya', 'Bangalore');

-- given orders and six additional orders.

INSERT INTO orders (id, customer_id, amount, ordered_at) VALUES
(101, 1, 700, '2026-01-05'),
(102, 1, 600, '2026-02-10'),
(103, 2, 300, '2026-01-20'),
(104, 1, 400, '2026-03-12'),
(105, 2, 900, '2026-03-15'),
(106, 3, 500, '2026-02-01'),
(107, 3, 700, '2026-02-18'),
(108, 1, 200, '2026-04-02'),
(109, 2, 100, '2026-04-10');

--------------------------------------
--  Insert products with JSONB attributes
INSERT INTO products (id, name, attrs) VALUES
(1, 'Laptop A', '{"brand": "Dell", "ram": 16}'),
(2, 'Laptop B', '{"brand": "HP", "ram": 8}');

-- Total sales per customer; show only totals above 1000.
SELECT
    c.id,
    c.name,
    c.city,
    SUM(o.amount) AS total_sales
FROM customers AS c
JOIN orders AS o ON c.id = o.customer_id
GROUP BY c.id, c.name, c.city
HAVING SUM(o.amount) > 1000
ORDER BY total_sales DESC;

--  Customers who have never ordered (LEFT JOIN).
SELECT
    c.id,
    c.name,
    c.city
FROM customers AS c
LEFT JOIN orders AS o ON c.id = o.customer_id
WHERE o.id IS NULL
ORDER BY c.id;

-- Top customer per city using CTE and ROW_NUMBER.
WITH customer_sales AS (
    SELECT
        c.id,
        c.name,
        c.city,
        SUM(o.amount) AS total_sales
    FROM customers AS c
    JOIN orders AS o ON c.id = o.customer_id
    GROUP BY c.id, c.name, c.city
),
ranked_customers AS (
    SELECT
        id,
        name,
        city,
        total_sales,
        ROW_NUMBER() OVER (
            PARTITION BY city
            ORDER BY total_sales DESC
        ) AS city_rank
    FROM customer_sales
)
SELECT id, name, city, total_sales
FROM ranked_customers
WHERE city_rank = 1
ORDER BY city;

-- Rank each customer's orders by amount and show the previous
-- order amount chronologically using LAG().
SELECT
    o.customer_id,
    c.name AS customer_name,
    o.id AS order_id,
    o.amount,
    o.ordered_at,
    ROW_NUMBER() OVER (
        PARTITION BY o.customer_id
        ORDER BY o.amount DESC
    ) AS amount_rank,
    LAG(o.amount) OVER (
        PARTITION BY o.customer_id
        ORDER BY o.ordered_at
    ) AS previous_order_amount
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
ORDER BY o.customer_id, o.ordered_at;

-- Dell products using JSONB containment and extract RAM.
SELECT * FROM products;
SELECT
    id,
    name,
    attrs,
    attrs ->> 'ram' AS ram
FROM products
WHERE attrs @> '{"brand": "Dell"}'::jsonb;