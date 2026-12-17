-- ============================================================
-- Retail Sales Analysis (SQL)
-- Author: R. Balaganesh — fresher Data Analyst portfolio project
-- Dataset: SYNTHETIC sample data generated with a fixed seed (42).
--          This is not real company data.
-- Dialect: standard SQL (works in MySQL / PostgreSQL with minor tweaks).
-- Load data/retail_orders.csv and data/stores.csv into the tables below.
-- ============================================================

CREATE TABLE stores (
    store_id   VARCHAR(10) PRIMARY KEY,
    store_name VARCHAR(60),
    region     VARCHAR(20),
    state      VARCHAR(40),
    city       VARCHAR(40)
);

CREATE TABLE retail_orders (
    order_id         VARCHAR(12) PRIMARY KEY,
    order_date       DATE,
    store_id         VARCHAR(10),
    customer_id      VARCHAR(12),
    customer_segment VARCHAR(20),
    category         VARCHAR(30),
    product_name     VARCHAR(60),
    quantity         INT,
    unit_price       DECIMAL(12,2),
    discount         DECIMAL(4,2),   -- 0.10 = 10% discount
    sales            DECIMAL(12,2),
    profit           DECIMAL(12,2),
    payment_mode     VARCHAR(20),
    FOREIGN KEY (store_id) REFERENCES stores(store_id)
);

-- Q1. Headline KPIs: orders, sales, profit, margin, average order value
SELECT COUNT(*) AS total_orders,
       ROUND(SUM(sales), 0) AS total_sales,
       ROUND(SUM(profit), 0) AS total_profit,
       ROUND(SUM(profit) / SUM(sales) * 100, 1) AS profit_margin_pct,
       ROUND(AVG(sales), 0) AS avg_order_value
FROM retail_orders;

-- Q2. Sales and profit by category
SELECT category, COUNT(*) AS orders,
       ROUND(SUM(sales), 0) AS sales, ROUND(SUM(profit), 0) AS profit,
       ROUND(SUM(profit) / SUM(sales) * 100, 1) AS margin_pct
FROM retail_orders GROUP BY category ORDER BY sales DESC;

-- Q3. Sales by region and state (JOIN with stores)
SELECT s.region, s.state, COUNT(*) AS orders, ROUND(SUM(o.sales), 0) AS sales
FROM retail_orders o JOIN stores s ON o.store_id = s.store_id
GROUP BY s.region, s.state ORDER BY sales DESC;

-- Q4. Top 10 products by sales
SELECT product_name, category, SUM(quantity) AS units_sold,
       ROUND(SUM(sales), 0) AS sales, ROUND(SUM(profit), 0) AS profit
FROM retail_orders GROUP BY product_name, category ORDER BY sales DESC LIMIT 10;

-- Q5. Monthly sales trend
SELECT DATE_FORMAT(order_date, '%Y-%m') AS month,
       COUNT(*) AS orders, ROUND(SUM(sales), 0) AS sales
FROM retail_orders GROUP BY month ORDER BY month;

-- Q6. Year-on-year comparison using a CTE
WITH yearly AS (
    SELECT YEAR(order_date) AS yr, SUM(sales) AS sales, SUM(profit) AS profit
    FROM retail_orders GROUP BY YEAR(order_date)
)
SELECT yr, ROUND(sales, 0) AS sales, ROUND(profit, 0) AS profit,
       ROUND((sales - LAG(sales) OVER (ORDER BY yr)) / LAG(sales) OVER (ORDER BY yr) * 100, 1) AS sales_growth_pct
FROM yearly ORDER BY yr;

-- Q7. Best-performing store in each region (window function)
WITH store_sales AS (
    SELECT s.region, s.store_name, SUM(o.sales) AS sales,
           RANK() OVER (PARTITION BY s.region ORDER BY SUM(o.sales) DESC) AS rnk
    FROM retail_orders o JOIN stores s ON o.store_id = s.store_id
    GROUP BY s.region, s.store_name
)
SELECT region, store_name, ROUND(sales, 0) AS sales FROM store_sales WHERE rnk = 1;

-- Q8. Discount impact: average profit margin by discount level
SELECT discount, COUNT(*) AS orders, ROUND(AVG(sales), 0) AS avg_order_value,
       ROUND(SUM(profit) / SUM(sales) * 100, 1) AS margin_pct
FROM retail_orders GROUP BY discount ORDER BY discount;

-- Q9. Customer segment performance
SELECT customer_segment, COUNT(DISTINCT customer_id) AS customers, COUNT(*) AS orders,
       ROUND(SUM(sales), 0) AS sales, ROUND(AVG(sales), 0) AS avg_order_value
FROM retail_orders GROUP BY customer_segment ORDER BY sales DESC;

-- Q10. Payment mode share
SELECT payment_mode, COUNT(*) AS orders,
       ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) AS order_share_pct,
       ROUND(SUM(sales), 0) AS sales
FROM retail_orders GROUP BY payment_mode ORDER BY orders DESC;

-- Q11. Top 10 customers by total spend
SELECT customer_id, COUNT(*) AS orders, ROUND(SUM(sales), 0) AS total_spend
FROM retail_orders GROUP BY customer_id ORDER BY total_spend DESC LIMIT 10;

-- Q12. Loss-making orders: how many and in which category?
SELECT category, COUNT(*) AS loss_orders, ROUND(SUM(profit), 0) AS total_loss
FROM retail_orders WHERE profit < 0 GROUP BY category ORDER BY loss_orders DESC;

-- Q13. Quarterly sales with running total (window function)
WITH quarterly AS (
    SELECT YEAR(order_date) AS yr, QUARTER(order_date) AS qtr, SUM(sales) AS sales
    FROM retail_orders GROUP BY YEAR(order_date), QUARTER(order_date)
)
SELECT yr, qtr, ROUND(sales, 0) AS sales,
       ROUND(SUM(sales) OVER (ORDER BY yr, qtr), 0) AS running_total_sales
FROM quarterly ORDER BY yr, qtr;
