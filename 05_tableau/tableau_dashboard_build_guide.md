# Tableau Dashboard Build Guide

## Connect
Connect Tableau Public to `orders.csv`. Add relationships/joins:
- orders.Customer_ID -> customers.Customer_ID
- orders.Product_ID -> products.Product_ID
- customers.State -> regions.State

Use `Order_Date` as the primary date field. Use `Net_Sales_EUR` and `Net_Profit_EUR` for post-return performance.

## Dashboard layout (recommended 1200 x 850)
1. Header: E-Commerce Performance | Reporting period: 2023–2025
2. KPI cards: Net Sales, Net Profit, Net Profit Margin, Orders, Return Rate
3. Monthly trend: Net Sales and Net Profit
4. Category profitability: Net Sales vs Net Profit
5. Regional performance: Sales by State / Region
6. Customer segment: Net Sales and Profit by Segment
7. Discount analysis: Discount Rate vs Profit
8. Filters: Order Year, Sales Region, Category, Segment

## Calculated fields
**Net Profit Margin**
SUM([Net_Profit_EUR]) / SUM([Net_Sales_EUR])

**Average Order Value (net)**
SUM([Net_Sales_EUR]) / COUNTD([Order_ID])

**Return Rate**
COUNTD(IF [Returned_Flag] THEN [Order_ID] END) / COUNTD([Order_ID])

**Shipping Days**
DATEDIFF('day',[Order_Date],[Ship_Date])

**Profit per Unit**
SUM([Net_Profit_EUR]) / SUM([Quantity])

## Design rules
- Use a restrained navy / teal / warm-neutral palette.
- Keep KPI labels short and values prominent.
- Use consistent EUR formatting.
- Avoid 3D charts and excessive gridlines.
- Add informative tooltips with sales, profit, margin, and order count.
- Use dashboard actions for category/region cross-filtering.

## Validation checklist
- Compare Tableau KPI totals against Python and SQL.
- Ensure returns are not double-counted.
- Ensure joins do not multiply order-line rows.
- Use COUNTD(Order_ID) for orders, not COUNT(Order_ID).
- Use a clear date filter and document the reporting period.

## Important
The provided data is synthetic and for portfolio learning only. State this clearly in your published project.
