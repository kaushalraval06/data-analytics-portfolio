/* =====================================================================
   SQL Project 2: Supply Chain Logistics (Brunel dataset)
   Script 2: business analysis on the clean model
   Author: Kaushal Raval
   Tables used: orders, plants, freight_rates_clean, products_per_plant_clean,
                plant_ports_clean, vmi_customers_clean
   Business question: which plants, carriers and customers drive workload,
   cost and late shipments, and where is there capacity to rebalance?
   Note: all orders are from one day (26 May 2013), so "orders" compared
   with "daily capacity" is a fair like-for-like comparison.
   ===================================================================== */

USE supply_chain;


/* ---------------------------------------------------------------------
   Q1. Overview: how big is the operation on this day?
   --------------------------------------------------------------------- */
SELECT COUNT(*)                                       AS total_orders,
       SUM(unit_quantity)                             AS total_units,
       ROUND(SUM(weight_kg), 1)                       AS total_weight_kg,
       COUNT(DISTINCT customer)                       AS customers,
       COUNT(DISTINCT product_id)                     AS products,
       COUNT(DISTINCT plant_code)                     AS plants_used,
       SUM(CASE WHEN ship_late_days > 0 THEN 1 ELSE 0 END)        AS late_orders,
       ROUND(100.0 * SUM(CASE WHEN ship_late_days > 0 THEN 1 ELSE 0 END)
             / COUNT(*), 2)                           AS late_pct
FROM orders;


/* ---------------------------------------------------------------------
   Q2. Plant workload vs daily capacity: which plants are overloaded?
   --------------------------------------------------------------------- */
SELECT p.plant_code,
       COUNT(o.order_id)                              AS orders,
       p.daily_capacity,
       ROUND(COUNT(o.order_id) / p.daily_capacity, 2) AS capacity_used_x,
       CASE
           WHEN COUNT(o.order_id) = 0                  THEN 'Idle'
           WHEN COUNT(o.order_id) > p.daily_capacity   THEN 'Over capacity'
           ELSE 'Within capacity'
       END                                            AS status
FROM plants p
LEFT JOIN orders o ON o.plant_code = p.plant_code
GROUP BY p.plant_code, p.daily_capacity
ORDER BY orders DESC;


/* ---------------------------------------------------------------------
   Q3. Warehouse cost by plant (units x cost per unit) and share of total
   --------------------------------------------------------------------- */
SELECT o.plant_code,
       SUM(o.unit_quantity)                                    AS units,
       p.cost_per_unit,
       ROUND(SUM(o.unit_quantity) * p.cost_per_unit, 2)        AS warehouse_cost,
       ROUND(100.0 * SUM(o.unit_quantity) * p.cost_per_unit
             / SUM(SUM(o.unit_quantity) * p.cost_per_unit) OVER (), 2) AS cost_share_pct
FROM orders o
JOIN plants p ON p.plant_code = o.plant_code
GROUP BY o.plant_code, p.cost_per_unit
ORDER BY warehouse_cost DESC;


/* ---------------------------------------------------------------------
   Q4. Late shipments by carrier
   --------------------------------------------------------------------- */
SELECT carrier,
       COUNT(*)                                                AS orders,
       SUM(CASE WHEN ship_late_days > 0 THEN 1 ELSE 0 END)     AS late_orders,
       ROUND(100.0 * SUM(CASE WHEN ship_late_days > 0 THEN 1 ELSE 0 END)
             / COUNT(*), 2)                                    AS late_pct,
       MAX(ship_late_days)                                     AS worst_delay_days
FROM orders
GROUP BY carrier
ORDER BY late_pct DESC;


/* ---------------------------------------------------------------------
   Q5. Late shipments by plant
   --------------------------------------------------------------------- */
SELECT plant_code,
       COUNT(*)                                                AS orders,
       SUM(CASE WHEN ship_late_days > 0 THEN 1 ELSE 0 END)     AS late_orders,
       ROUND(100.0 * SUM(CASE WHEN ship_late_days > 0 THEN 1 ELSE 0 END)
             / COUNT(*), 2)                                    AS late_pct
FROM orders
GROUP BY plant_code
ORDER BY late_orders DESC;


/* ---------------------------------------------------------------------
   Q6. Service level mix: DTD (door to door), DTP (door to port),
       CRF (customer collects, no freight)
   --------------------------------------------------------------------- */
SELECT service_level,
       COUNT(*)                                                AS orders,
       SUM(unit_quantity)                                      AS units,
       ROUND(100.0 * SUM(unit_quantity) / SUM(SUM(unit_quantity)) OVER (), 2) AS units_share_pct,
       SUM(CASE WHEN ship_late_days > 0 THEN 1 ELSE 0 END)     AS late_orders
FROM orders
GROUP BY service_level
ORDER BY units DESC;


/* ---------------------------------------------------------------------
   Q7. Top customers: rank by units and running share (Pareto 80/20)
   --------------------------------------------------------------------- */
WITH customer_units AS (
    SELECT customer,
           COUNT(*)            AS orders,
           SUM(unit_quantity)  AS units
    FROM orders
    GROUP BY customer
)
SELECT customer,
       orders,
       units,
       RANK() OVER (ORDER BY units DESC)                                   AS units_rank,
       ROUND(100.0 * units / SUM(units) OVER (), 2)                        AS share_pct,
       ROUND(100.0 * SUM(units) OVER (ORDER BY units DESC)
             / SUM(units) OVER (), 2)                                      AS running_share_pct
FROM customer_units
ORDER BY units DESC;


/* ---------------------------------------------------------------------
   Q8. Single-source risk: products that only one plant can make
   --------------------------------------------------------------------- */
WITH plants_per_product AS (
    SELECT product_id, COUNT(*) AS plants_able
    FROM products_per_plant_clean
    GROUP BY product_id
)
SELECT COUNT(*)                                                     AS ordered_products,
       SUM(CASE WHEN ppp.plants_able = 1 THEN 1 ELSE 0 END)         AS single_source_products,
       ROUND(100.0 * SUM(CASE WHEN ppp.plants_able = 1 THEN 1 ELSE 0 END)
             / COUNT(*), 2)                                         AS single_source_pct
FROM (SELECT DISTINCT product_id FROM orders) op
JOIN plants_per_product ppp ON ppp.product_id = op.product_id;


/* ---------------------------------------------------------------------
   Q9. Rule check: did every order ship from a port its plant is linked to?
       (expected: 0 orders break the rule)
   --------------------------------------------------------------------- */
SELECT COUNT(*) AS orders_from_unlinked_port
FROM orders o
LEFT JOIN plant_ports_clean pp
       ON pp.plant_code = o.plant_code
      AND pp.port       = o.origin_port
WHERE pp.plant_code IS NULL;


/* ---------------------------------------------------------------------
   Q10. Rule check: VMI plants may serve only their listed customers.
        Did any VMI plant ship to a customer not on its list?
        (expected: 0)
   --------------------------------------------------------------------- */
SELECT COUNT(*) AS vmi_rule_breaks
FROM orders o
LEFT JOIN vmi_customers_clean v
       ON v.plant_code = o.plant_code
      AND v.customer   = o.customer
WHERE o.plant_code IN (SELECT DISTINCT plant_code FROM vmi_customers_clean)
  AND v.plant_code IS NULL;


/* ---------------------------------------------------------------------
   Q11. Rebalancing: PLANT03 is the most overloaded plant.
        Which other plants could make the same products, and do they
        have spare capacity? (VMI plants can only take their own customers)
   --------------------------------------------------------------------- */
WITH plant03_orders AS (
    SELECT order_id, product_id
    FROM orders
    WHERE plant_code = 'PLANT03'
),
current_load AS (
    SELECT plant_code, COUNT(*) AS orders_today
    FROM orders
    GROUP BY plant_code
)
SELECT ppp.plant_code                                         AS alternative_plant,
       COUNT(DISTINCT p3.order_id)                            AS plant03_orders_it_could_make,
       pl.daily_capacity,
       COALESCE(cl.orders_today, 0)                           AS orders_today,
       pl.daily_capacity - COALESCE(cl.orders_today, 0)       AS spare_capacity,
       CASE WHEN ppp.plant_code IN (SELECT plant_code FROM vmi_customers_clean)
            THEN 'Yes' ELSE 'No' END                          AS vmi_restricted
FROM plant03_orders p3
JOIN products_per_plant_clean ppp
     ON ppp.product_id = p3.product_id
    AND ppp.plant_code <> 'PLANT03'
JOIN plants pl        ON pl.plant_code = ppp.plant_code
LEFT JOIN current_load cl ON cl.plant_code = ppp.plant_code
GROUP BY ppp.plant_code, pl.daily_capacity, cl.orders_today
ORDER BY plant03_orders_it_could_make DESC;
