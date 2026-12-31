-- Toy Sales Dashboard: the same analysis in SQL (PostgreSQL)
-- Data: Mexico Toy Sales, a fictional dataset from Maven Analytics.
-- Each query answers a question from the Power BI dashboard, so the two can be checked against each other.


-- ---------------------------------------------------------------
-- Setup: tables
-- ---------------------------------------------------------------

CREATE TABLE products(
    product_id INT PRIMARY KEY,
    product_name TEXT,
    product_category TEXT,
    product_cost TEXT,      -- loaded as text because the file has values like '$9.99 '
    product_price TEXT
);

CREATE TABLE stores(
    store_id INT PRIMARY KEY,
    store_name TEXT,
    store_city TEXT,
    store_location TEXT,
    store_open_date DATE
);

CREATE TABLE sales(
    sale_id INT PRIMARY KEY,
    sale_date DATE,
    store_id INT REFERENCES stores(store_id),
    product_id INT REFERENCES products(product_id),
    units INT
);

-- The CSV files were then imported in this order: products, stores, sales.
-- Sales has to come last, because each sale points to a store and a product.


-- ---------------------------------------------------------------
-- Cleaning: turn cost and price from text into numbers
-- ---------------------------------------------------------------

-- Check first: LENGTH shows a hidden space after each price ('$15.99 ' is 7 characters).
SELECT product_price, LENGTH(product_price),
       TRIM(REPLACE(product_price, '$', '')), LENGTH(TRIM(REPLACE(product_price, '$', '')))
FROM products;

-- Then make the change: remove the $, remove the space, and convert to a number.
ALTER TABLE products
    ALTER COLUMN product_price TYPE NUMERIC(6,2)
    USING TRIM(REPLACE(product_price, '$', ''))::NUMERIC;

ALTER TABLE products
    ALTER COLUMN product_cost TYPE NUMERIC(6,2)
    USING TRIM(REPLACE(product_cost, '$', ''))::NUMERIC;


-- ---------------------------------------------------------------
-- Query 1: units, revenue and profit for each product
-- ---------------------------------------------------------------
-- Answer: Colorbuds makes the most profit ($834,944) and sells the most units (104,368).
-- Lego Bricks has the highest revenue ($2,388,882.63) but is only third for profit ($298,685).

SELECT p.product_name,
       SUM(s.units) AS units,
       SUM(s.units * p.product_price) AS revenue,
       SUM(s.units * (p.product_price - p.product_cost)) AS profit
FROM products p
LEFT JOIN sales s
ON p.product_id = s.product_id
GROUP BY p.product_name
ORDER BY profit DESC;


-- ---------------------------------------------------------------
-- Query 2: units per store, by type of location
-- ---------------------------------------------------------------
-- Answer: Airport has the lowest total (96,442 units) but the highest per store (32,147),
-- about 50% more than the other locations (20,054 to 21,657).
-- Downtown sells the most in total because it has 29 of the 50 stores.
-- COUNT(DISTINCT ...) is needed because each store appears once per sale after the join.

SELECT st.store_location,
       SUM(s.units) AS units,
       COUNT(DISTINCT st.store_id) AS store_count,
       (SUM(s.units) / COUNT(DISTINCT st.store_id)) AS units_per_store
FROM stores st
JOIN sales s
ON s.store_id = st.store_id
GROUP BY st.store_location
ORDER BY units_per_store DESC;


-- ---------------------------------------------------------------
-- Query 3: the five busiest days
-- ---------------------------------------------------------------
-- Answer: 30 April 2023 (Children's Day in Mexico) is the busiest day by a long way, with 5,095 units.
-- The next four are 30 March 2023 (3,774), 24 December 2022 (3,586), 18 March 2023 (3,434)
-- and 29 April 2023 (3,408).
-- 30 April 2022 (3,307 units) is not in the top five: 2023 was busier overall,
-- and Christmas Eve 2022 was higher.

SELECT sale_date, SUM(units) AS units
FROM sales
GROUP BY sale_date
ORDER BY units DESC
LIMIT 5;


-- ---------------------------------------------------------------
-- Query 4: rank every product by units, revenue and profit
-- ---------------------------------------------------------------
-- Answer: "best" depends on what you measure.
-- Colorbuds is 1st for units, 2nd for revenue and 1st for profit.
-- Lego Bricks is 7th for units, 1st for revenue and 3rd for profit.
-- Action Figure is 8th for units, 4th for revenue and 2nd for profit.
-- Barrel O' Slime is 3rd for units but 16th for revenue, because it is cheap.
-- RANK() OVER (...) is a window function: it adds each row's position as a column.

SELECT p.product_name,
       RANK() OVER (ORDER BY SUM(s.units) DESC) AS unit_rank,
       RANK() OVER (ORDER BY SUM(s.units * p.product_price) DESC) AS revenue_rank,
       RANK() OVER (ORDER BY SUM(s.units * (p.product_price - p.product_cost)) DESC) AS profit_rank
FROM products p
LEFT JOIN sales s
ON s.product_id = p.product_id
GROUP BY p.product_name
ORDER BY profit_rank ASC;
