# HR Analytics Dashboard — Excel + SQL + Power BI

**Author:** R. Balaganesh · BCA fresher · Data Analyst portfolio project
**Dataset:** synthetic/sample data generated with a fixed seed (42) — not real employee/company data.

## Business problem
HR wants to understand attrition: which departments lose the most people, and how
overtime, satisfaction, salary and tenure relate to employees leaving.

## Tools
Excel (formula-driven KPI dashboard + charts) · SQL (schema + 13 analysis queries) ·
Power BI (data model, DAX measures and dashboard spec in `powerbi/`).

## Dataset
- `data/hr_employees.csv` — 1,500 employees: age, gender, department, role, hire date,
  years at company, salary, overtime, satisfaction, performance, training, distance, attrition.
- `data/departments.csv` — 7 departments.

## Key questions
1. Overall attrition rate? 2. Which department is highest/lowest?
3. How do overtime and satisfaction relate to attrition? 4. Salary/tenure patterns?

## Headline findings (computed from the generated data)
- Attrition rate **8.1%** (121 of 1,500 employees left);
  average monthly salary **₹63,604**.
- Highest attrition department: **Customer Support** at 12.0%;
  lowest: **Finance** at 2.8%.
- Employees working overtime leave at 14.2% vs 5.8% for non-overtime.
- Average job satisfaction is 3.38 / 5; average tenure 10.2 years.

## How to run / recreate
1. **Excel:** open `excel/hr_analytics_dashboard.xlsx` — KPIs on the Summary sheet are live formulas over the Data sheet.
2. **SQL:** load the two CSVs into the tables in `sql/hr_analytics.sql`, then run the queries.
3. **Power BI:** follow `powerbi/README.md` (a `.pbix` cannot be authored here, so the model, DAX and layout are provided to recreate it).
