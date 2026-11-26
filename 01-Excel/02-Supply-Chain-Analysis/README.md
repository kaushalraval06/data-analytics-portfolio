# Supply Chain Analysis — Excel

**Tools:** Microsoft Excel (calculated columns, nested IF/AND logic, PivotTables, PivotCharts, dashboard)
**Data:** Supply chain dataset for 100 beauty products (haircare, skincare, cosmetics): price, units sold, stock levels, lead times, shipping costs
**Built:** April 2026

## Business problem
A beauty products business wants to know which product types bring in the most revenue, which products are at risk of running out of stock, and how efficient its supply chain is.

## What I did
Added calculated columns to the raw data (`supply_chain_data_raw.xlsx` → `supply_chain_analysis.xlsx`):

| Column | Logic |
|---|---|
| Revenue | Price × Units sold |
| Inventory Turnover | Units sold ÷ Stock levels |
| Cost per Unit | Shipping cost ÷ Units sold |
| Supply Chain Efficiency | Revenue ÷ (Shipping cost × Lead time) |
| Risk Level | `High Risk` if units sold > 500 and stock < 100; `Overstock` if units sold < 200 and stock > 300; otherwise `Healthy` |
| Lead Time Category | Fast (≤10 days), Medium (≤20), Slow (>20) |
| Efficiency Level | Low / Medium / High bands |

Then built 4 PivotTables with charts and a one-page dashboard.

## Key findings
- Total revenue across the 100 products: **2.29M**. **Skincare** is the biggest product type (1.05M, 46%), ahead of haircare (0.63M) and cosmetics (0.60M).
- **43 of 100 products are High Risk** (selling fast with low stock).
- Those High Risk products generate **73% of all revenue** (1.67M of 2.29M). For skincare it is 85%. The business's best sellers are the ones most likely to run out — restocking them should be the top priority.
- No products met the Overstock rule, so excess stock is not the problem here; under-stocking is.
- Lead times are evenly spread: 31 Fast, 35 Medium, 34 Slow.

## Files
| File | Description |
|---|---|
| `supply_chain_analysis.xlsx` | Cleaned data with calculated columns, 4 pivot charts and dashboard |
| `supply_chain_data_raw.xlsx` | Original data |
