/* =====================================================================
   SQL Project 3: Superstore Sales and Profit (one-file analysis)
   Script 2: business analysis on superstore_clean
   Author: Kaushal Raval
   Business question: which regions, categories, products and discounts
   lose money, and which customers matter most?
   ===================================================================== */

USE superstore;


/* Q1. Overview KPIs */
SELECT ROUND(SUM(sales), 2)                        AS total_sales,
       ROUND(SUM(profit), 2)                       AS total_profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2)  AS profit_margin_pct,
       COUNT(DISTINCT order_id)                    AS orders,
       COUNT(DISTINCT customer_id)                 AS customers,
       COUNT(DISTINCT product_id)                  AS products
FROM superstore_clean;


/* Q2. Sales, profit and growth by year (LAG compares with the year before) */
WITH yearly AS (
    SELECT YEAR(order_date) AS order_year,
           SUM(sales)        AS sales,
           SUM(profit)       AS profit
    FROM superstore_clean
    GROUP BY YEAR(order_date)
)
SELECT order_year,
       ROUND(sales, 2)                                         AS sales,
       ROUND(profit, 2)                                        AS profit,
       ROUND(100.0 * profit / sales, 2)                        AS margin_pct,
       ROUND(100.0 * (sales - LAG(sales) OVER (ORDER BY order_year))
             / LAG(sales) OVER (ORDER BY order_year), 2)       AS sales_growth_pct
FROM yearly
ORDER BY order_year;


/* Q3. Profit by region and category */
SELECT region,
       category,
       ROUND(SUM(sales), 2)                        AS sales,
       ROUND(SUM(profit), 2)                       AS profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2)  AS margin_pct
FROM superstore_clean
GROUP BY region, category
ORDER BY region, profit;


/* Q4. Which sub-categories lose money? */
SELECT category,
       sub_category,
       ROUND(SUM(sales), 2)                        AS sales,
       ROUND(SUM(profit), 2)                       AS profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2)  AS margin_pct
FROM superstore_clean
GROUP BY category, sub_category
ORDER BY profit
LIMIT 5;


/* Q5. Discount bands: at what discount does profit turn into loss? */
SELECT CASE
           WHEN discount = 0     THEN '1. No discount'
           WHEN discount <= 0.20 THEN '2. Up to 20%'
           WHEN discount <= 0.40 THEN '3. 21% to 40%'
           ELSE                       '4. Over 40%'
       END                                                     AS discount_band,
       COUNT(*)                                                AS line,
       ROUND(SUM(sales), 2)                                    AS sales,
       ROUND(SUM(profit), 2)                                   AS profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2)              AS margin_pct,
       ROUND(100.0 * SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END) / COUNT(*), 1) AS loss_lines_pct
FROM superstore_clean
GROUP BY discount_band
ORDER BY discount_band;


/* Q6. The 10 products that lose the most money */
SELECT product_name,
       sub_category,
       SUM(quantity)                AS units,
       ROUND(AVG(discount), 2)      AS avg_discount,
       ROUND(SUM(profit), 2)        AS profit
FROM superstore_clean
GROUP BY product_name, sub_category
ORDER BY profit
LIMIT 10;


/* Q7. The 5 states that lose the most money, with their average discount */
SELECT state,
       region,
       ROUND(SUM(sales), 2)         AS sales,
       ROUND(SUM(profit), 2)        AS profit,
       ROUND(AVG(discount), 2)      AS avg_discount
FROM superstore_clean
GROUP BY state, region
ORDER BY profit
LIMIT 5;


/* Q8. Shipping: average days from order to ship by ship mode */
SELECT ship_mode,
       COUNT(DISTINCT order_id)     AS orders,
       ROUND(AVG(ship_days), 2)     AS avg_ship_days,
       MAX(ship_days)               AS max_ship_days
FROM superstore_clean
GROUP BY ship_mode
ORDER BY avg_ship_days;


/* Q9. Customer segments */
SELECT segment,
       COUNT(DISTINCT customer_id)                 AS customers,
       ROUND(SUM(sales), 2)                        AS sales,
       ROUND(SUM(profit), 2)                       AS profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2)  AS margin_pct
FROM superstore_clean
GROUP BY segment
ORDER BY sales DESC;


/* Q10. Top customer in each region (ROW_NUMBER per region) */
SELECT region, customer_name, sales, profit
FROM (
    SELECT region,
           customer_name,
           ROUND(SUM(sales), 2)  AS sales,
           ROUND(SUM(profit), 2) AS profit,
           ROW_NUMBER() OVER (PARTITION BY region ORDER BY SUM(sales) DESC) AS rank_in_region
    FROM superstore_clean
    GROUP BY region, customer_name
) ranked
WHERE rank_in_region = 1
ORDER BY sales DESC;


/* Q11. RFM customer segments
   Recency  = days since the customer's last order (fewer is better)
   Frequency = number of orders
   Monetary  = total sales
   NTILE(5) gives each customer a score from 1 (worst) to 5 (best) on each. */
WITH last_day AS (
    SELECT MAX(order_date) AS max_date FROM superstore_clean
),
customer_rfm AS (
    SELECT customer_id,
           customer_name,
           DATEDIFF((SELECT max_date FROM last_day), MAX(order_date)) AS recency_days,
           COUNT(DISTINCT order_id)                                  AS frequency,
           SUM(sales)                                                AS monetary
    FROM superstore_clean
    GROUP BY customer_id, customer_name
),
scored AS (
    SELECT *,
           NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
           NTILE(5) OVER (ORDER BY frequency)         AS f_score,
           NTILE(5) OVER (ORDER BY monetary)          AS m_score
    FROM customer_rfm
),
labelled AS (
    SELECT *,
           CASE
               WHEN r_score >= 4 AND f_score >= 4 THEN 'Champions'
               WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal'
               WHEN r_score >= 4                  THEN 'Recent'
               WHEN r_score <= 2 AND f_score >= 3 THEN 'At risk'
               ELSE 'Low value'
           END AS rfm_segment
    FROM scored
)
SELECT rfm_segment,
       COUNT(*)                                                   AS customers,
       ROUND(AVG(monetary), 2)                                    AS avg_sales_per_customer,
       ROUND(SUM(monetary), 2)                                    AS total_sales,
       ROUND(100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 2) AS sales_share_pct
FROM labelled
GROUP BY rfm_segment
ORDER BY total_sales DESC;
