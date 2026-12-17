# Retail Sales Analysis — SQL + Excel + Power BI

**Author:** R. Balaganesh · BCA fresher · Data Analyst portfolio project
**Dataset:** synthetic/sample data generated with a fixed seed (42) — not real company data.

## Business problem
A multi-store retail chain wants to know where sales and profit come from, which
categories/products/regions drive performance, and whether discounting is hurting margin.

## Tools
SQL (schema + 13 analysis queries) · Excel (formula-driven summary + charts) ·
Power BI (data model, DAX measures and dashboard spec in `powerbi/`).

## Dataset
- `data/retail_orders.csv` — 6,000 orders, 2024-01-01 to 2025-12-30:
  order, store, customer segment, category, product, quantity, price, discount, sales, profit, payment mode.
- `data/stores.csv` — 10 stores with region/state/city.

## Key questions
1. What are total sales, profit and margin? 2. Which category, region and product lead?
3. How does discount level affect margin? 4. Which customer segment and payment mode dominate?

## Headline findings (computed from the generated data)
- Total sales **₹37,564,157** and profit **₹3,843,030** (10.2% margin)
  across 6,000 orders; average order value **₹6,261**.
- **Electronics** is the largest category with ₹27,068,085 sales
  (72.1% of total).
- **South** region leads with ₹19,066,929 sales.
- Top product: **Smart TV** (₹15,747,149 sales).
- 365 orders (6.1%) were loss-making, mostly at high discounts.

## How to run / recreate
1. **SQL:** load the two CSVs into the tables in `sql/retail_sales_analysis.sql`, then run the queries.
2. **Excel:** open `excel/retail_sales_analysis.xlsx` — KPIs on the Summary sheet are live formulas over the Data sheet.
3. **Power BI:** follow `powerbi/README.md` (a `.pbix` cannot be authored here, so the model, DAX and layout are provided to recreate it).
