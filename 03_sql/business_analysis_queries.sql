
-- E-COMMERCE SALES & PROFITABILITY ANALYSIS
-- SQL dialect: PostgreSQL
-- Load CSV files into tables named orders, customers, products, returns, regions.
-- Keep IDs as TEXT, dates as DATE, numeric amounts as NUMERIC.

-- 01. Inspect row count and date coverage
SELECT COUNT(*) AS order_lines,
       COUNT(DISTINCT order_id) AS unique_orders,
       MIN(order_date) AS first_order_date,
       MAX(order_date) AS last_order_date
FROM orders;

-- 02. Check duplicate order-line IDs
SELECT order_line_id, COUNT(*) AS occurrences
FROM orders
GROUP BY order_line_id
HAVING COUNT(*) > 1;

-- 03. Missing-value profile for key columns
SELECT
  COUNT(*) FILTER (WHERE customer_id IS NULL) AS missing_customer,
  COUNT(*) FILTER (WHERE product_id IS NULL) AS missing_product,
  COUNT(*) FILTER (WHERE order_date IS NULL) AS missing_order_date,
  COUNT(*) FILTER (WHERE sales_eur IS NULL) AS missing_sales
FROM orders;

-- 04. Overall KPI scorecard
SELECT
  ROUND(SUM(sales_eur),2) AS gross_sales_eur,
  ROUND(SUM(net_sales_eur),2) AS net_sales_eur,
  ROUND(SUM(net_profit_eur),2) AS net_profit_eur,
  ROUND(SUM(net_profit_eur)/NULLIF(SUM(net_sales_eur),0)*100,2) AS net_profit_margin_pct,
  COUNT(DISTINCT order_id) AS orders,
  COUNT(DISTINCT customer_id) AS customers
FROM orders;

-- 05. Monthly sales and profit trend
SELECT DATE_TRUNC('month', order_date)::date AS month,
       ROUND(SUM(net_sales_eur),2) AS net_sales,
       ROUND(SUM(net_profit_eur),2) AS net_profit
FROM orders
GROUP BY 1
ORDER BY 1;

-- 06. Year-over-year sales growth
WITH yearly AS (
  SELECT EXTRACT(YEAR FROM order_date)::int AS year,
         SUM(net_sales_eur) AS net_sales
  FROM orders GROUP BY 1
)
SELECT year, ROUND(net_sales,2) AS net_sales,
       ROUND((net_sales-LAG(net_sales) OVER(ORDER BY year))
       / NULLIF(LAG(net_sales) OVER(ORDER BY year),0)*100,2) AS yoy_growth_pct
FROM yearly ORDER BY year;

-- 07. Category performance
SELECT p.category,
       ROUND(SUM(o.net_sales_eur),2) AS net_sales,
       ROUND(SUM(o.net_profit_eur),2) AS net_profit,
       ROUND(SUM(o.net_profit_eur)/NULLIF(SUM(o.net_sales_eur),0)*100,2) AS margin_pct
FROM orders o JOIN products p USING(product_id)
GROUP BY p.category ORDER BY net_sales DESC;

-- 08. Subcategory performance
SELECT p.category,p.subcategory,
       ROUND(SUM(o.net_sales_eur),2) AS net_sales,
       ROUND(SUM(o.net_profit_eur),2) AS net_profit
FROM orders o JOIN products p USING(product_id)
GROUP BY 1,2 ORDER BY net_profit DESC;

-- 09. Regional performance
SELECT r.sales_region,c.state,
       ROUND(SUM(o.net_sales_eur),2) AS net_sales,
       ROUND(SUM(o.net_profit_eur),2) AS net_profit
FROM orders o
JOIN customers c USING(customer_id)
JOIN regions r USING(state)
GROUP BY 1,2 ORDER BY net_sales DESC;

-- 10. Customer segment performance
SELECT c.segment,
       COUNT(DISTINCT o.customer_id) AS customers,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(o.net_sales_eur),2) AS net_sales,
       ROUND(SUM(o.net_profit_eur),2) AS net_profit
FROM orders o JOIN customers c USING(customer_id)
GROUP BY c.segment ORDER BY net_sales DESC;

-- 11. Top 10 customers by net sales
SELECT c.customer_id,c.customer_name,
       ROUND(SUM(o.net_sales_eur),2) AS net_sales,
       ROUND(SUM(o.net_profit_eur),2) AS net_profit
FROM orders o JOIN customers c USING(customer_id)
GROUP BY 1,2 ORDER BY net_sales DESC LIMIT 10;

-- 12. Products with negative net profit
SELECT p.product_id,p.product_name,p.category,
       ROUND(SUM(o.net_sales_eur),2) AS net_sales,
       ROUND(SUM(o.net_profit_eur),2) AS net_profit
FROM orders o JOIN products p USING(product_id)
GROUP BY 1,2,3 HAVING SUM(o.net_profit_eur)<0
ORDER BY net_profit;

-- 13. Discount band profitability
SELECT CASE
         WHEN discount_rate=0 THEN '0%'
         WHEN discount_rate<=0.10 THEN '1-10%'
         WHEN discount_rate<=0.20 THEN '11-20%'
         WHEN discount_rate<=0.30 THEN '21-30%'
         ELSE '31-40%'
       END AS discount_band,
       COUNT(*) AS order_lines,
       ROUND(AVG(profit_eur),2) AS avg_line_profit,
       ROUND(SUM(net_profit_eur),2) AS net_profit
FROM orders GROUP BY 1
ORDER BY MIN(discount_rate);

-- 14. Discount-profit correlation proxy by discount band
SELECT ROUND(discount_rate,2) AS discount_rate,
       COUNT(*) AS line_count,
       ROUND(AVG(profit_eur),2) AS avg_profit
FROM orders GROUP BY 1 ORDER BY 1;

-- 15. Shipping mode performance
SELECT ship_mode,COUNT(DISTINCT order_id) AS orders,
       ROUND(AVG(ship_date-order_date),2) AS avg_shipping_days,
       ROUND(SUM(net_profit_eur),2) AS net_profit
FROM orders GROUP BY 1 ORDER BY net_profit DESC;

-- 16. Return rate by category
SELECT p.category,
       COUNT(DISTINCT o.order_id) AS orders,
       COUNT(DISTINCT CASE WHEN o.returned_flag THEN o.order_id END) AS returned_orders,
       ROUND(COUNT(DISTINCT CASE WHEN o.returned_flag THEN o.order_id END)::numeric
       / NULLIF(COUNT(DISTINCT o.order_id),0)*100,2) AS return_rate_pct
FROM orders o JOIN products p USING(product_id)
GROUP BY 1 ORDER BY return_rate_pct DESC;

-- 17. Repeat customer rate
WITH customer_orders AS (
  SELECT customer_id,COUNT(DISTINCT order_id) AS order_count
  FROM orders GROUP BY customer_id
)
SELECT COUNT(*) FILTER(WHERE order_count>1) AS repeat_customers,
       COUNT(*) AS total_customers,
       ROUND(COUNT(*) FILTER(WHERE order_count>1)::numeric/COUNT(*)*100,2) AS repeat_customer_pct
FROM customer_orders;

-- 18. Customer RFM-style summary
SELECT customer_id,
       MAX(order_date) AS last_order_date,
       COUNT(DISTINCT order_id) AS frequency,
       ROUND(SUM(net_sales_eur),2) AS monetary_value
FROM orders GROUP BY customer_id;

-- 19. Rank products within category by sales
WITH product_sales AS (
  SELECT p.category,p.product_id,p.product_name,SUM(o.net_sales_eur) AS net_sales
  FROM orders o JOIN products p USING(product_id)
  GROUP BY 1,2,3
)
SELECT *,DENSE_RANK() OVER(PARTITION BY category ORDER BY net_sales DESC) AS category_rank
FROM product_sales;

-- 20. 3-month rolling sales
WITH monthly AS (
  SELECT DATE_TRUNC('month',order_date)::date AS month,
         SUM(net_sales_eur) AS net_sales
  FROM orders GROUP BY 1
)
SELECT month,ROUND(net_sales,2) AS net_sales,
       ROUND(AVG(net_sales) OVER(ORDER BY month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW),2) AS rolling_3m_avg
FROM monthly ORDER BY month;

-- 21. Month-over-month sales change
WITH monthly AS (
  SELECT DATE_TRUNC('month',order_date)::date AS month,SUM(net_sales_eur) AS sales
  FROM orders GROUP BY 1
)
SELECT month,ROUND(sales,2) AS sales,
       ROUND((sales-LAG(sales) OVER(ORDER BY month))/NULLIF(LAG(sales) OVER(ORDER BY month),0)*100,2) AS mom_change_pct
FROM monthly ORDER BY month;

-- 22. Return reasons
SELECT r.return_reason,COUNT(*) AS returned_orders
FROM returns r GROUP BY 1 ORDER BY 2 DESC;

-- 23. Customer acquisition cohort by first purchase year
WITH first_purchase AS (
  SELECT customer_id,MIN(order_date) AS first_order_date
  FROM orders GROUP BY customer_id
)
SELECT EXTRACT(YEAR FROM first_order_date)::int AS cohort_year,
       COUNT(*) AS acquired_customers
FROM first_purchase GROUP BY 1 ORDER BY 1;

-- 24. Profit contribution by region
WITH regional AS (
  SELECT r.sales_region,SUM(o.net_profit_eur) AS profit
  FROM orders o JOIN customers c USING(customer_id)
  JOIN regions r USING(state) GROUP BY 1
)
SELECT sales_region,ROUND(profit,2) AS net_profit,
       ROUND(profit/SUM(profit) OVER()*100,2) AS profit_contribution_pct
FROM regional ORDER BY profit DESC;

-- 25. Orders with long delivery time
SELECT order_id,order_date,ship_date,(ship_date-order_date) AS shipping_days,ship_mode
FROM orders
WHERE ship_date-order_date>=5
ORDER BY shipping_days DESC;

-- 26. Validate net-sales logic: returned orders should have zero net sales
SELECT COUNT(*) AS invalid_return_sales
FROM orders
WHERE returned_flag=TRUE AND net_sales_eur<>0;

-- 27. Average order value by segment (aggregate to order first)
WITH order_values AS (
  SELECT o.order_id,o.customer_id,SUM(o.net_sales_eur) AS order_net_sales
  FROM orders o GROUP BY 1,2
)
SELECT c.segment,ROUND(AVG(ov.order_net_sales),2) AS avg_order_value
FROM order_values ov JOIN customers c USING(customer_id)
GROUP BY 1 ORDER BY 2 DESC;
