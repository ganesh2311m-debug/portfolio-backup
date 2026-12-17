-- ============================================================
-- E-Commerce Analytics (SQL)
-- Author: R. Balaganesh — fresher Data Analyst portfolio project
-- Dataset: SYNTHETIC sample data generated with a fixed seed (42).
--          This is not real company data.
-- Dialect: standard SQL (works in MySQL / PostgreSQL with minor tweaks).
-- Revenue/profit KPIs use Delivered orders only unless stated.
-- Load data/ecommerce_orders.csv and data/ecommerce_customers.csv below.
-- ============================================================

CREATE TABLE ecommerce_customers (
    customer_id         VARCHAR(12) PRIMARY KEY,
    signup_date         DATE,
    age                 INT,
    gender              VARCHAR(10),
    city                VARCHAR(40),
    acquisition_channel VARCHAR(30)
);

CREATE TABLE ecommerce_orders (
    order_id     VARCHAR(12) PRIMARY KEY,
    order_date   DATE,
    customer_id  VARCHAR(12),
    category     VARCHAR(30),
    quantity     INT,
    unit_price   DECIMAL(12,2),
    discount     DECIMAL(4,2),   -- 0.20 = 20% discount
    revenue      DECIMAL(12,2),
    cost         DECIMAL(12,2),
    profit       DECIMAL(12,2),
    payment_mode VARCHAR(20),
    device       VARCHAR(20),
    order_status VARCHAR(20),    -- Delivered / Returned / Cancelled
    delivery_days INT,
    FOREIGN KEY (customer_id) REFERENCES ecommerce_customers(customer_id)
);

-- Q1. Headline KPIs (delivered orders)
SELECT COUNT(*) AS delivered_orders,
       ROUND(SUM(revenue), 0) AS revenue, ROUND(SUM(profit), 0) AS profit,
       ROUND(SUM(profit) / SUM(revenue) * 100, 1) AS margin_pct,
       ROUND(AVG(revenue), 0) AS avg_order_value
FROM ecommerce_orders WHERE order_status = 'Delivered';

-- Q2. Order status mix: delivered vs returned vs cancelled
SELECT order_status, COUNT(*) AS orders,
       ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) AS share_pct
FROM ecommerce_orders GROUP BY order_status ORDER BY orders DESC;

-- Q3. Revenue and profit by category (delivered)
SELECT category, COUNT(*) AS orders, ROUND(SUM(revenue), 0) AS revenue,
       ROUND(SUM(profit), 0) AS profit,
       ROUND(SUM(profit) / SUM(revenue) * 100, 1) AS margin_pct
FROM ecommerce_orders WHERE order_status = 'Delivered'
GROUP BY category ORDER BY revenue DESC;

-- Q4. Monthly revenue trend with month-on-month growth (CTE + LAG)
WITH monthly AS (
    SELECT DATE_FORMAT(order_date, '%Y-%m') AS month, SUM(revenue) AS revenue
    FROM ecommerce_orders WHERE order_status = 'Delivered'
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT month, ROUND(revenue, 0) AS revenue,
       ROUND((revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month) * 100, 1) AS mom_growth_pct
FROM monthly ORDER BY month;

-- Q5. Return rate by category
SELECT category, COUNT(*) AS orders,
       SUM(CASE WHEN order_status = 'Returned' THEN 1 ELSE 0 END) AS returns,
       ROUND(AVG(CASE WHEN order_status = 'Returned' THEN 1 ELSE 0 END) * 100, 1) AS return_rate_pct
FROM ecommerce_orders GROUP BY category ORDER BY return_rate_pct DESC;

-- Q6. Revenue by acquisition channel (JOIN customers)
SELECT c.acquisition_channel, COUNT(DISTINCT c.customer_id) AS customers,
       COUNT(*) AS delivered_orders, ROUND(SUM(o.revenue), 0) AS revenue,
       ROUND(SUM(o.revenue) / COUNT(DISTINCT c.customer_id), 0) AS revenue_per_customer
FROM ecommerce_orders o JOIN ecommerce_customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.acquisition_channel ORDER BY revenue DESC;

-- Q7. Repeat vs one-time customers (CTE)
WITH customer_orders AS (
    SELECT customer_id, COUNT(*) AS delivered_orders, SUM(revenue) AS total_spend
    FROM ecommerce_orders WHERE order_status = 'Delivered' GROUP BY customer_id
)
SELECT CASE WHEN delivered_orders > 1 THEN 'Repeat' ELSE 'One-time' END AS customer_type,
       COUNT(*) AS customers, ROUND(AVG(total_spend), 0) AS avg_total_spend
FROM customer_orders GROUP BY customer_type;

-- Q8. Top 10 customers by delivered spend
SELECT o.customer_id, c.city, c.acquisition_channel,
       COUNT(*) AS orders, ROUND(SUM(o.revenue), 0) AS total_spend
FROM ecommerce_orders o JOIN ecommerce_customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY o.customer_id, c.city, c.acquisition_channel
ORDER BY total_spend DESC LIMIT 10;

-- Q9. Discount impact on order value and margin (delivered)
SELECT discount, COUNT(*) AS orders, ROUND(AVG(revenue), 0) AS avg_order_value,
       ROUND(SUM(profit) / SUM(revenue) * 100, 1) AS margin_pct
FROM ecommerce_orders WHERE order_status = 'Delivered'
GROUP BY discount ORDER BY discount;

-- Q10. Device and payment mode mix
SELECT device, payment_mode, COUNT(*) AS orders, ROUND(SUM(revenue), 0) AS revenue
FROM ecommerce_orders WHERE order_status = 'Delivered'
GROUP BY device, payment_mode ORDER BY orders DESC;

-- Q11. Delivery speed vs returns: do slow deliveries get returned more?
SELECT CASE WHEN delivery_days <= 3 THEN '1-3 days'
            WHEN delivery_days <= 6 THEN '4-6 days'
            ELSE '7+ days' END AS delivery_band,
       COUNT(*) AS orders,
       ROUND(AVG(CASE WHEN order_status = 'Returned' THEN 1 ELSE 0 END) * 100, 1) AS return_rate_pct
FROM ecommerce_orders GROUP BY delivery_band ORDER BY return_rate_pct DESC;

-- Q12. City-wise revenue ranking (window function)
WITH city_revenue AS (
    SELECT c.city, SUM(o.revenue) AS revenue,
           RANK() OVER (ORDER BY SUM(o.revenue) DESC) AS city_rank
    FROM ecommerce_orders o JOIN ecommerce_customers c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'Delivered' GROUP BY c.city
)
SELECT city, ROUND(revenue, 0) AS revenue, city_rank FROM city_revenue ORDER BY city_rank;

-- Q13. New customers per signup month
SELECT DATE_FORMAT(signup_date, '%Y-%m') AS signup_month, COUNT(*) AS new_customers
FROM ecommerce_customers GROUP BY signup_month ORDER BY signup_month;
