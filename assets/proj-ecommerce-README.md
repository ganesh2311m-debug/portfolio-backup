# E-Commerce Analytics — SQL + Python + Power BI

**Author:** R. Balaganesh · BCA fresher · Data Analyst portfolio project
**Dataset:** synthetic/sample data generated with a fixed seed (42) — not real company data.
Revenue/profit figures use **Delivered** orders only.

## Business problem
An online store wants to know what drives revenue and profit, how returns/cancellations
behave, which acquisition channels bring valuable customers, and whether customers repeat.

## Tools
SQL (schema + 13 analysis queries) · Python/pandas (cleaning, KPIs, segmentation, charts) ·
Power BI (data model, DAX measures and dashboard spec in `powerbi/`).

## Dataset
- `data/ecommerce_orders.csv` — 7,000 orders, 2024-01-01 to 2025-12-30:
  customer, category, quantity, price, discount, revenue, cost, profit, payment, device, status, delivery days.
- `data/ecommerce_customers.csv` — 2,500 customers: signup date, age, gender, city, acquisition channel.

## Key questions
1. Revenue, profit, margin and AOV? 2. Which category/channel leads?
3. Return/cancellation rates and their drivers? 4. How many customers repeat?

## Headline findings (computed from the generated data)
- Delivered revenue **₹35,262,182**, profit **₹11,073,434** (31.4% margin),
  average order value **₹5,888** across 5,989 delivered orders.
- **Electronics** is the top category with ₹22,052,908 delivered revenue.
- Return rate **9.3%** and cancellation rate 5.2% of all orders.
- **76.1%** of buying customers ordered more than once (repeat customers).
- Mobile accounts for 72.7% of orders.

## How to run / recreate
1. **Python:** `cd python && python ecommerce_analysis.py` — prints KPIs/segments and saves 3 charts to `python/output/`.
2. **SQL:** load the two CSVs into the tables in `sql/ecommerce_analytics.sql`, then run the queries.
3. **Power BI:** follow `powerbi/README.md` (a `.pbix` cannot be authored here, so the model, DAX and layout are provided to recreate it).
