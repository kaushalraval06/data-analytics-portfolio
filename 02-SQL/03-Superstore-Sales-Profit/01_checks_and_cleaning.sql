/* =====================================================================
   SQL Project 3: Superstore Sales and Profit (one-file analysis)
   Script 1: data quality checks and cleaning
   Author: Kaushal Raval
   Run 00_load_raw.sql first. Then run each block here one at a time
   (click inside it and press Cmd + Enter).
   ===================================================================== */

USE superstore;

/* ---------------------------------------------------------------------
   PART A. DATA QUALITY CHECKS on superstore_raw
   --------------------------------------------------------------------- */

-- A1. Size and date range (dates are stored as text such as 11/8/2016)
SELECT COUNT(*)                                       AS total_rows,
       MIN(STR_TO_DATE(order_date, '%m/%d/%Y'))       AS first_order,
       MAX(STR_TO_DATE(order_date, '%m/%d/%Y'))       AS last_order
FROM superstore_raw;

-- A2. Blank or missing values in the key columns (expected: all 0)
SELECT SUM(order_id IS NULL OR order_id = '')         AS blank_order_id,
       SUM(customer_id IS NULL OR customer_id = '')   AS blank_customer_id,
       SUM(product_id IS NULL OR product_id = '')     AS blank_product_id,
       SUM(sales IS NULL)                             AS blank_sales,
       SUM(profit IS NULL)                            AS blank_profit
FROM superstore_raw;

-- A3. Duplicate lines: identical in every column except row_id (expected: 1)
SELECT order_id, product_id, sales, quantity, discount, profit,
       COUNT(*) AS copies, MIN(row_id) AS first_row, MAX(row_id) AS copy_row
FROM superstore_raw
GROUP BY order_id, order_date, ship_date, ship_mode, customer_id, customer_name,
         segment, country, city, state, postal_code, region, product_id,
         category, sub_category, product_name, sales, quantity, discount, profit
HAVING COUNT(*) > 1;

-- A4. Postcodes that lost their leading zero (expected: 438 rows in 6 north-east states)
SELECT state, COUNT(*) AS rows_affected, MIN(postal_code) AS example
FROM superstore_raw
WHERE CHAR_LENGTH(postal_code) < 5
GROUP BY state
ORDER BY rows_affected DESC;

-- A5. Product names containing hidden non-breaking spaces (expected: 225 rows)
SELECT COUNT(*) AS rows_with_hidden_spaces
FROM superstore_raw
WHERE LOCATE(UNHEX('C2A0'), CAST(product_name AS BINARY)) > 0;
-- Note: the search is done on the raw bytes (CAST AS BINARY). A normal LIKE uses
-- MySQL's default collation, which treats a non-breaking space the same as a
-- normal space, so it would wrongly match almost every product name.

-- A6. Product IDs used for more than one product name (expected: 32)
SELECT product_id, COUNT(DISTINCT product_name) AS names
FROM superstore_raw
GROUP BY product_id
HAVING COUNT(DISTINCT product_name) > 1
ORDER BY names DESC;

-- A7. Orders shipped before they were ordered (expected: 0)
SELECT COUNT(*) AS ship_before_order
FROM superstore_raw
WHERE STR_TO_DATE(ship_date, '%m/%d/%Y') < STR_TO_DATE(order_date, '%m/%d/%Y');

-- A8. Lines sold at a loss (not an error: this is the business problem to explain)
SELECT COUNT(*)                                       AS loss_lines,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM superstore_raw), 2) AS loss_lines_pct,
       ROUND(SUM(profit), 2)                          AS total_loss
FROM superstore_raw
WHERE profit < 0;


/* ---------------------------------------------------------------------
   PART B. BUILD THE CLEAN TABLE
   Fixes: text dates to real dates, leading zeros restored, hidden spaces
   replaced, duplicate removed, ship_days added, primary key added.
   --------------------------------------------------------------------- */

DROP TABLE IF EXISTS superstore_clean;

CREATE TABLE superstore_clean AS
SELECT row_id,
       order_id,
       STR_TO_DATE(order_date, '%m/%d/%Y')                     AS order_date,
       STR_TO_DATE(ship_date,  '%m/%d/%Y')                     AS ship_date,
       DATEDIFF(STR_TO_DATE(ship_date,  '%m/%d/%Y'),
                STR_TO_DATE(order_date, '%m/%d/%Y'))           AS ship_days,
       ship_mode, customer_id, customer_name, segment, country, city, state,
       LPAD(postal_code, 5, '0')                               AS postal_code,
       region, product_id, category, sub_category,
       TRIM(REPLACE(product_name, CONVERT(UNHEX('C2A0') USING utf8mb4), ' ')) AS product_name,
       sales, quantity, discount, profit
FROM (
    SELECT r.*,
           ROW_NUMBER() OVER (
               PARTITION BY order_id, order_date, ship_date, ship_mode, customer_id,
                            product_id, product_name, sales, quantity, discount, profit
               ORDER BY row_id) AS copy_number
    FROM superstore_raw r
) numbered
WHERE copy_number = 1;

ALTER TABLE superstore_clean ADD PRIMARY KEY (row_id);


/* ---------------------------------------------------------------------
   PART C. CHECK THE CLEAN TABLE
   Expected: 9993 rows, 0 short postcodes, 0 hidden spaces,
             first order 2014-01-03, last order 2017-12-30
   --------------------------------------------------------------------- */

SELECT COUNT(*)                                                       AS clean_rows,
       SUM(CHAR_LENGTH(postal_code) < 5)                              AS short_postcodes,
       SUM(LOCATE(UNHEX('C2A0'), CAST(product_name AS BINARY)) > 0)       AS hidden_spaces,
       MIN(order_date)                                                AS first_order,
       MAX(order_date)                                                AS last_order,
       ROUND(SUM(sales), 2)                                           AS total_sales
FROM superstore_clean;
