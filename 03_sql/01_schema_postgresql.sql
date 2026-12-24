-- PostgreSQL table definitions (run before importing CSVs)
CREATE TABLE customers (
 customer_id TEXT PRIMARY KEY, customer_name TEXT, segment TEXT,
 city TEXT, state TEXT, customer_since DATE
);
CREATE TABLE products (
 product_id TEXT PRIMARY KEY, product_name TEXT, category TEXT, subcategory TEXT,
 unit_cost_eur NUMERIC(12,2), list_price_eur NUMERIC(12,2)
);
CREATE TABLE regions (
 state TEXT PRIMARY KEY, sales_region TEXT, region_manager TEXT
);
CREATE TABLE orders (
 order_id TEXT, order_line_id TEXT PRIMARY KEY, customer_id TEXT REFERENCES customers(customer_id),
 product_id TEXT REFERENCES products(product_id), order_date DATE, ship_date DATE,
 ship_mode TEXT, quantity INT, discount_rate NUMERIC(5,2), unit_price_eur NUMERIC(12,2),
 sales_eur NUMERIC(12,2), product_cost_eur NUMERIC(12,2), shipping_cost_eur NUMERIC(12,2),
 profit_eur NUMERIC(12,2), returned_flag BOOLEAN, net_sales_eur NUMERIC(12,2),
 net_profit_eur NUMERIC(12,2), order_year INT, order_month TEXT
);
CREATE TABLE returns (
 order_id TEXT PRIMARY KEY, return_reason TEXT, return_date DATE
);
