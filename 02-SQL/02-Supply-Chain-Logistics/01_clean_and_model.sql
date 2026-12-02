/* =====================================================================
   SQL Project 2: Supply Chain Logistics (Brunel dataset)
   Script 1: data quality checks, cleaning and building the data model
   Author: Kaushal Raval
   ===================================================================== */

USE supply_chain;

/* ---------------------------------------------------------------------
   Imported Data :
   ---------------------------------------------------------------------*/ 
SELECT 'order_list', COUNT(*) FROM order_list UNION ALL
SELECT 'freight_rates', COUNT(*) FROM freight_rates UNION ALL
SELECT 'wh_costs', COUNT(*) FROM wh_costs UNION ALL
SELECT 'wh_capacities', COUNT(*) FROM wh_capacities UNION ALL
SELECT 'products_per_plant', COUNT(*) FROM products_per_plant UNION ALL
SELECT 'vmi_customers', COUNT(*) FROM vmi_customers UNION ALL
SELECT 'plant_ports', COUNT(*) FROM plant_ports;
/* ---------------------------------------------------------------------
   PART A. DATA QUALITY CHECKS on the raw imported tables
   --------------------------------------------------------------------- */

-- A1. Duplicate rows in freight_rates (expected: 3 extra copies)
SELECT carrier, orig_port_cd, dest_port_cd, minm_wgh_qty, max_wgh_qty, svc_cd,
       minimum_cost, rate, mode_dsc, tpt_day_cnt, carrier_type,
       COUNT(*) AS copies
FROM freight_rates
GROUP BY carrier, orig_port_cd, dest_port_cd, minm_wgh_qty, max_wgh_qty, svc_cd,
         minimum_cost, rate, mode_dsc, tpt_day_cnt, carrier_type
HAVING COUNT(*) > 1;

-- A2. Hidden spaces in the shipping mode (brackets show the spaces: [AIR   ])
SELECT DISTINCT CONCAT('[', mode_dsc, ']') AS mode_with_brackets
FROM freight_rates;

-- A3. Carriers used in orders that have no freight rate (expected: V44_3)
SELECT o.carrier, COUNT(*) AS orders
FROM order_list o
LEFT JOIN (SELECT DISTINCT carrier FROM freight_rates) f
       ON o.carrier = f.carrier
WHERE f.carrier IS NULL
GROUP BY o.carrier;

-- A4. Plants in products_per_plant that are not in the plant list (expected: CND9)
SELECT DISTINCT p.plant_code
FROM products_per_plant p
LEFT JOIN wh_costs w ON p.plant_code = w.wh
WHERE w.wh IS NULL;

-- A5. Date range of the orders (expected: one single day, 2013-05-26)
SELECT MIN(order_date) AS first_date, MAX(order_date) AS last_date,
       COUNT(DISTINCT order_date) AS different_days
FROM order_list;


/* ---------------------------------------------------------------------
   PART B. BUILD THE CLEAN DATA MODEL
   One plants table at the centre; orders, ports, products and
   VMI customers all link to it with foreign keys.
   --------------------------------------------------------------------- */

-- B0. Start fresh (lets you re-run this part safely)
DROP TABLE IF EXISTS orders, vmi_customers_clean, plant_ports_clean,
                     products_per_plant_clean, freight_rates_clean, plants;

-- B1. plants: joins warehouse cost and capacity into one table
CREATE TABLE plants (
    plant_code      VARCHAR(10) PRIMARY KEY,
    cost_per_unit   DECIMAL(10,4) NOT NULL,
    daily_capacity  INT NOT NULL
);

INSERT INTO plants (plant_code, cost_per_unit, daily_capacity)
SELECT c.wh, c.cost_unit, k.daily_capacity
FROM wh_costs c
JOIN wh_capacities k ON c.wh = k.plant_id;

-- B2. freight_rates_clean: duplicates removed, spaces trimmed, clearer names
CREATE TABLE freight_rates_clean (
    rate_id        INT AUTO_INCREMENT PRIMARY KEY,
    carrier        VARCHAR(10),
    orig_port      VARCHAR(10),
    dest_port      VARCHAR(10),
    min_weight     DECIMAL(10,2),
    max_weight     DECIMAL(10,2),
    service_code   VARCHAR(5),
    minimum_cost   DECIMAL(10,4),
    rate_per_kg    DECIMAL(10,4),
    ship_mode      VARCHAR(10),
    transit_days   INT,
    carrier_type   VARCHAR(20)
);

INSERT INTO freight_rates_clean (carrier, orig_port, dest_port, min_weight, max_weight,
       service_code, minimum_cost, rate_per_kg, ship_mode, transit_days, carrier_type)
SELECT DISTINCT carrier, orig_port_cd, dest_port_cd, minm_wgh_qty, max_wgh_qty,
       svc_cd, minimum_cost, rate, TRIM(mode_dsc), tpt_day_cnt, carrier_type
FROM freight_rates;

-- B3. orders: the main (fact) table, linked to plants
CREATE TABLE orders (
    order_id          DECIMAL(12,1) PRIMARY KEY,
    order_date        DATE,
    origin_port       VARCHAR(10),
    carrier           VARCHAR(10),
    transit_days      INT,
    service_level     VARCHAR(5),
    ship_ahead_days   INT,
    ship_late_days    INT,
    customer          VARCHAR(30),
    product_id        INT,
    plant_code        VARCHAR(10),
    destination_port  VARCHAR(10),
    unit_quantity     INT,
    weight_kg         DECIMAL(12,4),
    FOREIGN KEY (plant_code) REFERENCES plants(plant_code)
);

INSERT INTO orders
SELECT CAST(order_id AS DECIMAL(12,1)), CAST(order_date AS DATE), origin_port, carrier,
       tpt, service_level, ship_ahead_day_count, ship_late_day_count, customer,
       product_id, plant_code, destination_port, unit_quantity, weight
FROM order_list;

-- B4. products_per_plant_clean: drops the unknown plant CND9 (no cost or capacity data)
CREATE TABLE products_per_plant_clean (
    plant_code  VARCHAR(10),
    product_id  INT,
    PRIMARY KEY (plant_code, product_id),
    FOREIGN KEY (plant_code) REFERENCES plants(plant_code)
);

INSERT INTO products_per_plant_clean
SELECT p.plant_code, p.product_id
FROM products_per_plant p
JOIN plants pl ON p.plant_code = pl.plant_code;

-- B5. plant_ports_clean: which plant ships through which port
CREATE TABLE plant_ports_clean (
    plant_code  VARCHAR(10),
    port        VARCHAR(10),
    PRIMARY KEY (plant_code, port),
    FOREIGN KEY (plant_code) REFERENCES plants(plant_code)
);

INSERT INTO plant_ports_clean
SELECT plant_code, port FROM plant_ports;

-- B6. vmi_customers_clean: customers served only by specific plants
CREATE TABLE vmi_customers_clean (
    plant_code  VARCHAR(10),
    customer    VARCHAR(30),
    PRIMARY KEY (plant_code, customer),
    FOREIGN KEY (plant_code) REFERENCES plants(plant_code)
);

INSERT INTO vmi_customers_clean
SELECT plant_code, customers FROM vmi_customers;


/* ---------------------------------------------------------------------
   PART C. CHECK THE CLEAN MODEL
   Expected: plants 19, freight_rates_clean 1537, orders 9215,
             products_per_plant_clean 2035, plant_ports_clean 22,
             vmi_customers_clean 14
   --------------------------------------------------------------------- */

SELECT
    (SELECT COUNT(*) FROM plants)                   AS plants,
    (SELECT COUNT(*) FROM freight_rates_clean)      AS freight_rates_clean,
    (SELECT COUNT(*) FROM orders)                   AS orders,
    (SELECT COUNT(*) FROM products_per_plant_clean) AS products_per_plant_clean,
    (SELECT COUNT(*) FROM plant_ports_clean)        AS plant_ports_clean,
    (SELECT COUNT(*) FROM vmi_customers_clean)      AS vmi_customers_clean;

-- Spaces gone? (expected: [AIR] and [GROUND])
SELECT DISTINCT CONCAT('[', ship_mode, ']') AS mode_with_brackets
FROM freight_rates_clean;
