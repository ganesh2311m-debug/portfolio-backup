# Retail Sales Analysis — Power BI Build Guide

    > **Limitation, stated honestly:** a `.pbix` file cannot be authored in this
    > environment, so this folder contains everything needed to recreate the
    > dashboard in Power BI Desktop in ~30–45 minutes: the data model, ready-to-paste
    > DAX measures (`measures.dax`), and the exact page/visual layout below.
    > The dataset is synthetic/sample data (fixed seed 42), not real company data.

    ## 1. Load the data
    Power BI Desktop → **Get Data → Text/CSV** → load the CSV file(s) from `../data/`.
    Check column types in Power Query (dates as Date, amounts as Decimal Number).

    ## 2. Data model
    - `retail_orders` (fact, 6,000 rows) → `stores` (dimension, 10 rows):
  many-to-one on `store_id`, single-direction filter from `stores` to `retail_orders`.
- Add a Date table (CALENDARAUTO) and relate `retail_orders[order_date]` → `Date[Date]`
  for time-intelligence measures.

    ## 3. DAX measures
    Create the 11 measures in [`measures.dax`](measures.dax) one by one
    (Modelling → New measure, paste, press Enter). Format currency measures as ₹ with
    0 decimals and rate measures as Percentage with 1 decimal.

    ## 4. Dashboard layout
    **Page 1 — Sales Overview:** KPI cards (Total Sales, Total Profit, Profit Margin %,
Total Orders, Average Order Value); clustered bar chart Sales by Category; bar chart
Sales by Region; line chart Total Sales by Month; slicers for Region, Category, Year.
**Page 2 — Product & Customer:** table Top 10 Products by Sales; bar chart Sales by
Customer Segment; donut chart Orders by Payment Mode; scatter Discount vs Profit Margin
by Category.

    ## 5. Finishing touches
    - Theme: dark navy (#0F2A44) headers, teal (#0E7C7B) accents, white cards.
    - Add a text box title on each page and a small note: "Synthetic sample data — portfolio project".
    - Turn on data labels for bar charts; sort category charts descending by value.
