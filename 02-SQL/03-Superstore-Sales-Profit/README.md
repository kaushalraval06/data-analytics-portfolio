# Superstore Sales and Profit Analysis (MySQL)

A one-file SQL project on four years of US retail orders (9,994 order lines, 2014 to 2017). I checked the raw data, cleaned it in SQL, and answered one business question: **where does the business lose money, and which customers matter most?**

**Headline finding:** discounts drive the losses. Lines sold with no discount make a 29.5% margin, but every line discounted by more than 40% loses money (margin of -77%). Tables, Bookcases and Supplies lose money overall, and Texas alone loses $25.7K.

## Dataset

Superstore Dataset (Kaggle, open data): https://www.kaggle.com/datasets/vivek468/superstore-dataset-final

One table, 9,994 rows and 21 columns: order and ship dates, ship mode, customer, segment, city, state, region, product, category, sub-category, sales, quantity, discount and profit.

## Tools and skills

- **MySQL 9 and MySQL Workbench**
- **Cleaning in SQL:** STR_TO_DATE, LPAD, REPLACE, TRIM, CAST AS BINARY, ROW_NUMBER for de-duplication
- **Analysis:** CASE, CTEs, subqueries, window functions (LAG, ROW_NUMBER, NTILE, share of total)

## 1. Loading the data

The original CSV uses an old Windows encoding (cp1252), and the MySQL Workbench import wizard on Mac either failed on its special characters or silently skipped 302 rows. To load all 9,994 rows with the original text unchanged, I generated `00_load_raw.sql`, which creates `superstore_raw` and inserts every row.

## 2. Data quality checks (`01_checks_and_cleaning.sql`)

| Check | Found |
|---|---|
| Rows and date range | 9,994 rows, 3 Jan 2014 to 30 Dec 2017 |
| Blank key values | None |
| Duplicate lines (same in every column except row_id) | 1 (rows 3406 and 3407) |
| Postcodes that lost their leading zero | 438 rows in 6 north-east states (e.g. 1040 instead of 01040) |
| Hidden non-breaking spaces in product names | 225 rows |
| Product IDs used for more than one product name | 32 |
| Shipped before ordered | None |
| Lines sold at a loss | 1,871 (18.7%), a business issue, not an error |

**A lesson from the checks:** my first search for hidden spaces counted 9,940 rows. MySQL's default collation treats a non-breaking space as equal to a normal space, so the search matched almost every name. Searching the raw bytes (`LOCATE(UNHEX('C2A0'), CAST(product_name AS BINARY))`) gave the true count of 225.

![Duplicate line](Screenshots/01_duplicate.png)
![Postcodes missing a leading zero](Screenshots/02_postcodes.png)

## 3. Cleaning

`superstore_clean` was built from the raw table, which was left untouched:

- text dates converted to real dates with `STR_TO_DATE`, plus a new `ship_days` column
- leading zeros restored with `LPAD(postal_code, 5, '0')`
- hidden spaces replaced and trimmed in product names
- the duplicate removed with `ROW_NUMBER() ... WHERE copy_number = 1`
- `row_id` set as the primary key

Check after cleaning: 9,993 rows, 0 short postcodes, 0 hidden spaces, total sales $2,296,919.49 (the raw total minus exactly the one duplicated line).

![Clean table check](Screenshots/03_clean_check.png)

## 4. Analysis and findings (`02_analysis.sql`)

| # | Question | Finding |
|---|---|---|
| Q1 | Overall | Sales $2.30M, profit $286K, margin 12.5%, 5,009 orders, 793 customers |
| Q2 | Growth by year | Sales fell 2.8% in 2015, then grew 29.5% in 2016 and 20.4% in 2017 |
| Q3 | Region and category | West is the most profitable region; Furniture in Central loses money |
| Q4 | Loss-making sub-categories | Tables (-$17.7K, -8.6% margin), Bookcases (-$3.5K), Supplies (-$1.2K) |
| Q5 | Discounts | No discount: 29.5% margin. 21-40%: -15.3%, 90% of lines lose. Over 40%: -77.4%, every line loses |
| Q6 | Worst products | Cubify CubeX 3D Printer (Double Head) lost $8.9K |
| Q7 | Worst states | Texas -$25.7K, Ohio -$17.0K, Pennsylvania -$15.6K, Illinois -$12.6K; average discounts of 33% to 39% |
| Q8 | Shipping speed | Same Day about 0 days, First Class 2.2, Second Class 3.2, Standard 5.0 |
| Q9 | Segments | Consumer brings the most sales; Home Office has the best margin (14%) |
| Q10 | Top customer per region | Sean Miller (South) is the largest at $23.7K |
| Q11 | RFM customer segments | Champions (recent and frequent buyers): 184 customers (23%) bring in 31.2% of sales. At risk: 137 past regulars bring in 20.8% but have not bought recently |

![Growth by year](Screenshots/04_yearly_growth.png)
![Loss-making sub-categories](Screenshots/05_loss_subcategories.png)
![Discount bands](Screenshots/06_discount_bands.png)
![Loss-making states](Screenshots/07_loss_states.png)
![RFM segments](Screenshots/08_rfm.png)

## Recommendations

1. **Cap discounts at 20%.** Above that, almost every sale loses money. This alone would remove most of the $135K lost on heavily discounted lines.
2. **Review Tables and Bookcases.** Raise prices, cut discounts or reduce the range; they lose money even before the worst discounts.
3. **Fix pricing in Texas, Ohio, Pennsylvania and Illinois,** where average discounts are 33% to 39%.
4. **Look after the Champions** with loyalty offers, and win back "At risk" customers who used to buy often but have not bought recently.

## Files

- `00_load_raw.sql`: loads all 9,994 raw rows
- `01_checks_and_cleaning.sql`: data quality checks and the clean table
- `02_analysis.sql`: the 11 business questions
- `Sample - Superstore.csv`: the original download
- `Screenshots/`: query results
