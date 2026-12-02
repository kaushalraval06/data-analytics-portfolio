# Supply Chain Logistics Analysis (MySQL)

A multi-table SQL project on a real outbound logistics network: 9,215 orders, 19 plants and 7 linked tables. I checked the raw data, cleaned it, built a linked data model with primary and foreign keys, and answered business questions about capacity, cost and late shipments.

**Headline finding:** one plant (PLANT03) handled 93% of all orders on the day, at 8.4 times its daily capacity, while 12 of the 19 plants had no orders at all.

## Dataset

Supply Chain Logistics Problem Dataset, Brunel University London (open data):
https://brunel.figshare.com/articles/dataset/Supply_Chain_Logistics_Problem_Dataset/7558679

| Raw table | Rows | Contents |
|---|---|---|
| OrderList | 9,215 | Orders: carrier, ports, plant, product, customer, quantity, weight, late days |
| FreightRates | 1,540 | Carrier rates by route and weight band |
| WhCosts | 19 | Warehouse cost per unit for each plant |
| WhCapacities | 19 | Daily order capacity for each plant |
| ProductsPerPlant | 2,036 | Which plant can make which product |
| VmiCustomers | 14 | Plants that may serve only listed customers |
| PlantPorts | 22 | Which plant ships through which port |

**Limit:** every order is dated 26 May 2013. The data is a one-day snapshot, so no trend analysis is possible, but orders can be compared directly with daily capacity.

## Tools and skills

- **MySQL 9 and MySQL Workbench:** import, data quality checks, cleaning
- **Data modelling:** primary keys, composite keys, foreign keys, one central `plants` table
- **SQL:** joins (INNER, LEFT, anti-joins), CASE, CTEs, subqueries, window functions (RANK, running totals, share of total)

## 1. Data quality checks

| Check | Method | Found |
|---|---|---|
| Duplicate rows in freight rates | GROUP BY all columns, HAVING COUNT(*) > 1 | 3 extra copies |
| Hidden spaces in text | CONCAT('[', mode_dsc, ']') | "AIR   " stored with trailing spaces |
| Carriers with no freight rate | LEFT JOIN … WHERE right side IS NULL | V44_3, 854 orders (customer collects, so no freight) |
| Plants with no master data | LEFT JOIN … IS NULL | CND9, 1 row |
| Date range | MIN, MAX, COUNT(DISTINCT) | One day only |

![Duplicate freight rates](Screenshots/01_duplicates.png)
![Carrier missing from freight rates](Screenshots/02_missing_carrier.png)

## 2. Cleaning and data model

The raw tables were kept untouched. Clean tables were built from them:

- `plants`: warehouse cost and capacity merged into one table (primary key `plant_code`)
- `freight_rates_clean`: duplicates removed with SELECT DISTINCT, spaces removed with TRIM, new `rate_id` key
- `orders`: exact types for IDs, dates and weights, foreign key to `plants`
- `products_per_plant_clean`, `plant_ports_clean`, `vmi_customers_clean`: composite primary keys, foreign keys to `plants`; the orphan plant CND9 was excluded

Row counts were reconciled before and after cleaning (1,540 → 1,537 freight rates; 2,036 → 2,035 product-plant links; all other tables unchanged).

![Clean model row counts](Screenshots/03_clean_model_counts.png)

## 3. Analysis and findings

| # | Question | Finding |
|---|---|---|
| Q1 | How big is the operation? | 9,215 orders, 29.5M units, 46 customers, 772 products, 7 plants used, 2.08% of orders late |
| Q2 | Which plants are overloaded? | PLANT03: 8,541 orders against a capacity of 1,013 (8.4×). PLANT08 is 7.3× over. 4 plants over capacity, 12 idle |
| Q3 | Where does warehouse cost sit? | PLANT03 makes up 94.7% of total warehouse cost |
| Q4 | Which carriers are late? | V444_0 is late on 2.92% of orders (up to 6 days); V444_1 on 0.43% |
| Q5 | Which plants are late? | PLANT08 is late on 17.65% of its orders, the worst rate, and it is 7.3× over capacity |
| Q6 | Service level mix | Door-to-port (DTP) carries 77.7% of units and almost all late orders |
| Q7 | Customer concentration | 10 of 46 customers take 80% of units; the top customer alone takes 27% |
| Q8 | Supply risk | 79.5% of ordered products can be made at only one plant |
| Q9 | Port rule check | 0 orders shipped from a port not linked to their plant |
| Q10 | VMI rule check | 0 orders broke the VMI customer rule |
| Q11 | Can PLANT03 be relieved? | 386 of its orders could go to PLANT04 and 180 to PLANT05, both with spare capacity. Three idle plants (PLANT02, PLANT10, PLANT11) can each make about 2,000 of its orders but are VMI-restricted |

![Plant workload vs capacity](Screenshots/04_capacity.png)
![Warehouse cost by plant](Screenshots/05_warehouse_cost.png)
![Late shipments by carrier](Screenshots/06_late_by_carrier.png)
![Rebalancing options for PLANT03](Screenshots/08_rebalancing.png)

## Recommendations

1. **Rebalance PLANT03.** Move the orders that PLANT04 and PLANT05 can make (about 570) to those plants, which have spare capacity.
2. **Review VMI restrictions.** PLANT02, PLANT10 and PLANT11 can each make about 2,000 of PLANT03's orders and have 588 orders a day of spare capacity between them, but they may only serve a few listed customers. Relaxing these rules would free the most capacity.
3. **Reduce single-source risk.** Four in five ordered products depend on one plant. Qualifying a second plant for high-volume products would protect supply.
4. **Look at PLANT08 and carrier V444_0.** PLANT08 has the highest late rate and is heavily overloaded; V444_0 carries most late orders.
5. **Protect key customers.** With 10 customers taking 80% of volume, their orders should be prioritised during capacity shortages.

## Files

- `01_clean_and_model.sql`: data quality checks, cleaning and the data model
- `02_analysis.sql`: the 11 business questions
- `supply_chain_logistics_raw.xlsx`: the original download (7 sheets)
- `csv/`: the 7 source tables as CSV files
- `Screenshots/`: query results
