-- ============================================================
-- Banking Customer Analysis (SQL)
-- Author: R. Balaganesh — fresher Data Analyst portfolio project
-- Dataset: SYNTHETIC sample data generated with a fixed seed (42).
--          This is not real bank/customer data.
-- Dialect: standard SQL (works in MySQL / PostgreSQL with minor tweaks).
-- Load data/bank_customers.csv and data/bank_transactions.csv below.
-- ============================================================

CREATE TABLE bank_customers (
    customer_id         VARCHAR(12) PRIMARY KEY,
    age                 INT,
    gender              VARCHAR(10),
    city                VARCHAR(40),
    account_type        VARCHAR(20),
    tenure_months       INT,
    monthly_income      DECIMAL(12,2),
    account_balance     DECIMAL(14,2),
    credit_score        INT,
    has_credit_card     VARCHAR(3),
    has_loan            VARCHAR(3),
    digital_usage_score INT,        -- 0-100
    churned             INT         -- 1 = churned, 0 = active
);

CREATE TABLE bank_transactions (
    transaction_id   VARCHAR(14) PRIMARY KEY,
    customer_id      VARCHAR(12),
    transaction_date DATE,
    transaction_type VARCHAR(30),
    channel          VARCHAR(30),
    amount           DECIMAL(12,2),
    FOREIGN KEY (customer_id) REFERENCES bank_customers(customer_id)
);

-- Q1. Headline KPIs
SELECT COUNT(*) AS total_customers, SUM(churned) AS churned_customers,
       ROUND(AVG(churned) * 100, 1) AS churn_rate_pct,
       ROUND(AVG(account_balance), 0) AS avg_balance,
       ROUND(AVG(credit_score), 0) AS avg_credit_score
FROM bank_customers;

-- Q2. Churn by account type
SELECT account_type, COUNT(*) AS customers,
       ROUND(AVG(churned) * 100, 1) AS churn_rate_pct,
       ROUND(AVG(account_balance), 0) AS avg_balance
FROM bank_customers GROUP BY account_type ORDER BY churn_rate_pct DESC;

-- Q3. Churn by city
SELECT city, COUNT(*) AS customers, ROUND(AVG(churned) * 100, 1) AS churn_rate_pct
FROM bank_customers GROUP BY city ORDER BY churn_rate_pct DESC;

-- Q4. Churn by balance band (CASE segmentation)
SELECT CASE WHEN account_balance < 10000 THEN '< 10k'
            WHEN account_balance < 50000 THEN '10k-50k'
            WHEN account_balance < 150000 THEN '50k-1.5L'
            ELSE '> 1.5L' END AS balance_band,
       COUNT(*) AS customers, ROUND(AVG(churned) * 100, 1) AS churn_rate_pct
FROM bank_customers GROUP BY balance_band ORDER BY churn_rate_pct DESC;

-- Q5. Product holding vs churn (credit card / loan)
SELECT has_credit_card, has_loan, COUNT(*) AS customers,
       ROUND(AVG(churned) * 100, 1) AS churn_rate_pct
FROM bank_customers GROUP BY has_credit_card, has_loan ORDER BY churn_rate_pct DESC;

-- Q6. Credit score bands: customers, average balance, churn
SELECT CASE WHEN credit_score < 580 THEN 'Poor (<580)'
            WHEN credit_score < 670 THEN 'Fair (580-669)'
            WHEN credit_score < 740 THEN 'Good (670-739)'
            ELSE 'Very Good (740+)' END AS credit_band,
       COUNT(*) AS customers, ROUND(AVG(account_balance), 0) AS avg_balance,
       ROUND(AVG(churned) * 100, 1) AS churn_rate_pct
FROM bank_customers GROUP BY credit_band ORDER BY avg_balance DESC;

-- Q7. Age-group profile
SELECT CASE WHEN age <= 30 THEN '18-30' WHEN age <= 45 THEN '31-45'
            WHEN age <= 60 THEN '46-60' ELSE '60+' END AS age_group,
       COUNT(*) AS customers, ROUND(AVG(monthly_income), 0) AS avg_income,
       ROUND(AVG(churned) * 100, 1) AS churn_rate_pct
FROM bank_customers GROUP BY age_group ORDER BY age_group;

-- Q8. Tenure vs churn: do long-tenure customers stay?
SELECT CASE WHEN tenure_months < 12 THEN '< 1 year'
            WHEN tenure_months < 36 THEN '1-3 years'
            WHEN tenure_months < 72 THEN '3-6 years'
            ELSE '6+ years' END AS tenure_band,
       COUNT(*) AS customers, ROUND(AVG(churned) * 100, 1) AS churn_rate_pct
FROM bank_customers GROUP BY tenure_band ORDER BY churn_rate_pct DESC;

-- Q9. Transaction value and count by channel (2025 transactions)
SELECT channel, COUNT(*) AS transactions, ROUND(SUM(amount), 0) AS total_amount,
       ROUND(AVG(amount), 0) AS avg_amount
FROM bank_transactions GROUP BY channel ORDER BY total_amount DESC;

-- Q10. Monthly transaction trend
SELECT DATE_FORMAT(transaction_date, '%Y-%m') AS month,
       COUNT(*) AS transactions, ROUND(SUM(amount), 0) AS total_amount
FROM bank_transactions GROUP BY month ORDER BY month;

-- Q11. Active vs churned customers: transaction behaviour (JOIN)
SELECT c.churned, COUNT(DISTINCT c.customer_id) AS customers,
       COUNT(t.transaction_id) AS transactions,
       ROUND(COUNT(t.transaction_id) * 1.0 / COUNT(DISTINCT c.customer_id), 1) AS tx_per_customer,
       ROUND(AVG(t.amount), 0) AS avg_tx_amount
FROM bank_customers c LEFT JOIN bank_transactions t ON c.customer_id = t.customer_id
GROUP BY c.churned;

-- Q12. Top 10 customers by transaction value (CTE + window rank)
WITH customer_value AS (
    SELECT customer_id, COUNT(*) AS transactions, SUM(amount) AS total_amount,
           RANK() OVER (ORDER BY SUM(amount) DESC) AS value_rank
    FROM bank_transactions GROUP BY customer_id
)
SELECT customer_id, transactions, ROUND(total_amount, 0) AS total_amount, value_rank
FROM customer_value WHERE value_rank <= 10 ORDER BY value_rank;

-- Q13. High-value customers at churn risk: high balance but low digital usage
SELECT customer_id, city, account_type, ROUND(account_balance, 0) AS balance,
       tenure_months, digital_usage_score
FROM bank_customers
WHERE churned = 0 AND account_balance > 150000 AND digital_usage_score < 30
ORDER BY account_balance DESC LIMIT 20;
