# HR Analytics Dashboard — Power BI Build Guide

    > **Limitation, stated honestly:** a `.pbix` file cannot be authored in this
    > environment, so this folder contains everything needed to recreate the
    > dashboard in Power BI Desktop in ~30–45 minutes: the data model, ready-to-paste
    > DAX measures (`measures.dax`), and the exact page/visual layout below.
    > The dataset is synthetic/sample data (fixed seed 42), not real company data.

    ## 1. Load the data
    Power BI Desktop → **Get Data → Text/CSV** → load the CSV file(s) from `../data/`.
    Check column types in Power Query (dates as Date, amounts as Decimal Number).

    ## 2. Data model
    - `hr_employees` (fact, 1,500 rows) → `departments` (dimension, 7 rows):
  many-to-one on `department_id`, single-direction filter from departments to employees.
- No Date table is required; `hire_date` can be used directly for hiring trend.

    ## 3. DAX measures
    Create the 11 measures in [`measures.dax`](measures.dax) one by one
    (Modelling → New measure, paste, press Enter). Format currency measures as ₹ with
    0 decimals and rate measures as Percentage with 1 decimal.

    ## 4. Dashboard layout
    **Page 1 — Workforce Overview:** KPI cards (Total Employees, Attrition Rate %,
Average Monthly Salary, Average Job Satisfaction); bar chart Employees by Department;
bar chart Attrition Rate % by Department; donut chart Employees by Gender; slicers for
Department, Gender, Job Role.
**Page 2 — Attrition Drivers:** bar chart Attrition Rate % by Overtime; bar chart
Attrition Rate % by Job Satisfaction; column chart Hires by Hire Year; table of
departments with headcount, attrition and average salary.

    ## 5. Finishing touches
    - Theme: dark navy (#0F2A44) headers, teal (#0E7C7B) accents, white cards.
    - Add a text box title on each page and a small note: "Synthetic sample data — portfolio project".
    - Turn on data labels for bar charts; sort category charts descending by value.
