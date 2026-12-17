# Banking Customer Analysis — SQL + Python + Power BI

**Author:** R. Balaganesh · BCA fresher · Data Analyst portfolio project
**Dataset:** synthetic/sample data generated with a fixed seed (42) — not real bank/customer data.

## Business problem
A retail bank wants to understand which customers churn, how balance/product holding/
digital usage relate to churn, and how customers transact across channels.

## Tools
SQL (schema + 13 analysis queries) · Python/pandas (cleaning, KPIs, segmentation, charts) ·
Power BI (data model, DAX measures and dashboard spec in `powerbi/`).

## Dataset
- `data/bank_customers.csv` — 3,500 customers: age, gender, city, account type, tenure,
  income, balance, credit score, credit card/loan holding, digital usage score, churned flag.
- `data/bank_transactions.csv` — 9,000 transactions in 2025: type, channel, amount.

## Key questions
1. What is the churn rate and who churns most? 2. Does balance/product holding predict churn?
3. Which channels carry transaction value? 4. Which high-value customers look at risk?

## Headline findings (computed from the generated data)
- Churn rate **15.1%** (529 of 3,500 customers);
  average balance **₹67,815**, average credit score **689**.
- Highest churn by account type: **Current** at 16.1%;
  lowest: **Salary** at 14.0%.
- Low-balance customers churn most: **< ₹10k** band at 30.3%
  vs 11.1% for the > ₹1.5L band.
- **Mobile App** carries the most transaction value (₹28,742,494 of ₹54,571,230 total).

## How to run / recreate
1. **Python:** `cd python && python banking_analysis.py` — prints KPIs/segments and saves 3 charts to `python/output/`.
2. **SQL:** load the two CSVs into the tables in `sql/banking_customer_analysis.sql`, then run the queries.
3. **Power BI:** follow `powerbi/README.md` (a `.pbix` cannot be authored here, so the model, DAX and layout are provided to recreate it).
