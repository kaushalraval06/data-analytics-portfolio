# Global Electronics Retailer — Sales Performance Analysis (Excel)

**Tools:** Microsoft Excel (Power Query, PivotTables, PivotCharts, Slicers, GETPIVOTDATA)
**Data:** [Global Electronics Retailers — Kaggle](https://www.kaggle.com/datasets/bhavikjikadara/global-electronics-retailers) (5 linked tables, 62,884 sales lines, Jan 2016 – Feb 2021)
**Author:** Kaushal Raval

![Dashboard](dashboard.png)

---

## 1. Business problem

A global electronics retailer sells through physical stores in 8 countries and through an online store. Management wants to know:

1. How have sales and profit changed over time?
2. Which product categories make the most money, and at what margin?
3. Which countries and stores perform best and worst?
4. How does online compare with in-store?
5. Who are the customers (age and gender)?

---

## 2. Data

| Table | Rows | What it holds |
|---|---|---|
| Sales | 62,884 | One row per order line: order and delivery dates, customer, store, product, quantity, currency |
| Products | 2,517 | Product name, brand, category, subcategory, unit cost and unit price (USD) |
| Customers | 15,266 | Gender, city, country, continent, birthday |
| Stores | 67 | Country, state, size (m²), open date. StoreKey 0 = Online store |
| Exchange_Rates | 11,215 | Daily rate to USD for USD, CAD, AUD, EUR, GBP |

**Data model:** Sales is the fact table. Products, Customers and Stores join on their keys. Exchange_Rates joins on **two columns** (Order Date + Currency) so each sale gets the rate from the day it was made.

---

## 3. Data cleaning (Power Query)

| Issue found | Fix |
|---|---|
| All dates stored in **US format** (M/D/YYYY); Excel on a UK machine misread them (e.g. 1/13/2016 = error, 3/1/2016 = 3 Jan) | Changed type **Using Locale → English (United States)** on every date column |
| Customer names with accents showed as wrong symbols (e.g. "A‰ron" instead of "Aäron") | Set File Origin to **1252: Western European (Windows)** |
| Unit Cost and Unit Price stored as text, e.g. `"$2,899.99 "` | Converted to Currency type; checked 0% errors with Column Quality |
| Delivery Date blank for 49,719 rows (79%) | Kept as blank: these are in-store orders. Verified: exactly the 13,165 online orders have a delivery date |
| State Code looked missing for 10 customers | Not missing: the value is **"NA" = Napoli**, Italy. Kept as is |
| Online store has no floor size | Kept blank, not 0, so it does not distort store-size averages |

**Columns added:** Channel (Online / In-store), Delivery Days, Customer Age and Age Band, Unit Margin, Revenue USD, Cost USD, Profit USD, Revenue in local currency.

**Validation:** the merged model has exactly 62,884 rows (no duplication from joins), 0 missing products, stores, customers or exchange rates. Total revenue was re-calculated independently from the raw CSVs and matched to the dollar ($55,755,480).

---

## 4. Analysis and dashboard

- **Analysis sheet:** 5 PivotTables (sales trend with year-on-year % change, category revenue and margin, country performance, channel split, age × gender).
- **Dashboard sheet:** 4 KPI cards (built with GETPIVOTDATA so they respond to filters), 5 PivotCharts including a combo chart (revenue and profit bars + margin % line on a secondary axis), and 4 slicers (Category, Store Country, Channel, Year) connected to every pivot.

---

## 5. Key findings

**Headline:** $55.8M revenue, $32.7M profit, **58.6% gross margin**, 62,884 order lines across 26,326 orders (≈2.4 products per order).

### Sales trend
| Year | Revenue | Change |
|---|---|---|
| 2016 | $6.95M | — |
| 2017 | $7.42M | +6.8% |
| 2018 | $12.79M | **+72.3%** |
| 2019 | **$18.26M** | +42.8% (peak) |
| 2020 | $9.29M | **−49.1%** |
| 2021* | $1.04M | partial year |

\*2021 covers 1 Jan – 20 Feb only, so it is not comparable with full years.

- Strong growth from 2017 to 2019, then revenue roughly halved in 2020. The timing coincides with the pandemic; the data alone cannot confirm the cause.

### Categories
- **Computers** are the biggest category: $19.3M, **35% of revenue**.
- Margins are very similar across all 8 categories (**54.7% to 61.0%**). Highest: Music, Movies & Audio Books (61.0%). Lowest: Games & Toys (54.7%, also the smallest category).
- **So profit follows sales volume, not pricing.** Computers earn the most profit because they sell the most.

### Countries and stores
- **United States** = 42.6% of revenue. The **Online store** alone = 20.5%, more than any country except the US. United Kingdom is third at 10.3%.
- Revenue per trading store: Canada **$1.20M**, US $1.19M, UK $0.82M … **France $0.18M**. France has 7 stores (as many as the UK) but earns about a fifth as much per store — a clear candidate for review.
- **9 of the 66 physical stores recorded no sales at all** in the period (e.g. Delaware, Mississippi, New Brunswick, Yukon).

### Online vs in-store
- In-store: $44.4M (79.5%). Online: $11.4M (20.5%).
- Product margin is the same in both channels (58.6% vs 58.5%). **Caveat:** the data has no delivery or shipping costs, and only online orders are delivered, so online's true margin is likely lower.
- Online delivery got faster every year: average **7.3 days in 2016 → 3.8 days in 2021**.

### Customers
- Men and women spend almost equally (50.8% / 49.2%).
- The **65+** age band brings in the most revenue (31%), but that matches its share of customers (31%), so older customers are more numerous, not bigger spenders.

---

## 6. Recommendations

1. **Review the French stores** (lowest revenue per store) and the 9 stores with no sales: fix, relocate or close.
2. **Protect the Computers category** — it drives over a third of revenue; stock and promotion decisions there matter most.
3. **Grow online**, but first add delivery costs to the data to confirm online is as profitable as it looks.
4. **Investigate the 2020 drop by country and category** to see which markets recovered first.

---

## 7. Limitations

- The dataset is fictional (Microsoft Contoso-style sample data); the large 65+ customer share suggests randomly generated birthdays.
- No delivery, staff, rent or marketing costs — margin here is product (gross) margin only.
- 2021 is a partial year.
- Excel for Mac has no Power Pivot, so tables were joined with Power Query merges, and distinct counts (e.g. orders, stores) were calculated separately.

---

## 8. Files

| File | Description |
|---|---|
| `GlobalElectronics_Model.xlsx` | Full workbook: Power Query model, Analysis pivots, Dashboard |
| `dashboard.png` | Screenshot of the dashboard |
| `data/` | Original CSVs from Kaggle |
