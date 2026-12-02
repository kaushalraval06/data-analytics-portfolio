# Pizza Place Sales Dashboard 2015 (Excel)

An interactive Excel dashboard that analyses a full year of sales for a pizza restaurant: what sells, when it sells and which items under-perform.

![Dashboard](dashboard.png)

## Dataset

Pizza Place Sales (Kaggle, open data). Four related CSV files covering 1 Jan to 31 Dec 2015:

| File | Rows | Contents |
|---|---|---|
| orders.csv | 21,350 | Order ID, date, time |
| order_details.csv | 48,620 | Order line: pizza ID, quantity |
| pizzas.csv | 96 | Pizza ID, type, size, price |
| pizza_types.csv | 32 | Pizza name, category, ingredients |

## Tools and skills

- **Power Query:** imported all four CSVs, set data types, used File Origin 1252 so special characters display correctly ('Nduja), and fixed the date format with locale
- **Data modelling:** merged the four tables (Left Outer joins on order_id, pizza_id and pizza_type_id) into one `Sales_Model` table of 48,620 rows
- **Custom columns:** Revenue (quantity x price), Hour, Day and Month
- **PivotTables:** six pivots covering revenue by month, by pizza, by category and size, by hour and by day, plus a ranked pizza view
- **Dashboard:** KPI cards built with GETPIVOTDATA, five PivotCharts (monthly trend, category by size, pizzas by hour, revenue by day and the 5 weakest pizzas), and four slicers (size, category, month, day) connected to every pivot

## KPIs

| Measure | Value |
|---|---|
| Total revenue | $817,860 |
| Pizzas sold | 49,574 |
| Orders | 21,350 |
| Average order value | $38.31 |

## Key insights

1. The lunch (12-1pm) and evening (5-7pm) rushes account for over half of all pizzas sold.
2. Friday is the best day ($136K) and Sunday the weakest ($99K).
3. Large pizzas bring in 46% of revenue; XL and XXL together bring in under 2%.
4. Brie Carre, Mediterranean and Spinach Supreme are the weakest pizzas, so they are candidates for removal from the menu.

## Recommendations

- Put extra staff on during the lunch and early-evening peaks, and run promotions in the quiet afternoon slot (2-4pm).
- Review the bottom-selling pizzas and the XXL size, which add menu complexity for little revenue.
- Use Sunday deals to lift the weakest day.

## Files

- `PizzaSales_Model.xlsx`: Power Query tables, Sales_Model, Analysis pivots and Dashboard
- `dashboard.png`: dashboard screenshot
- `archive/`: the original CSV files
