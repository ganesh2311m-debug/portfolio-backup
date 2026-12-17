# E-Commerce Analytics — Power BI Build Guide

    > **Limitation, stated honestly:** a `.pbix` file cannot be authored in this
    > environment, so this folder contains everything needed to recreate the
    > dashboard in Power BI Desktop in ~30–45 minutes: the data model, ready-to-paste
    > DAX measures (`measures.dax`), and the exact page/visual layout below.
    > The dataset is synthetic/sample data (fixed seed 42), not real company data.

    ## 1. Load the data
    Power BI Desktop → **Get Data → Text/CSV** → load the CSV file(s) from `../data/`.
    Check column types in Power Query (dates as Date, amounts as Decimal Number).

    ## 2. Data model
    - `ecommerce_customers` (dimension, 2,500 rows) → `ecommerce_orders` (fact, 7,000 rows):
  one-to-many on `customer_id`, single-direction filter from customers to orders.
- Add a Date table and relate `ecommerce_orders[order_date]` → `Date[Date]`.
- Revenue/profit measures below filter to Delivered orders only.

    ## 3. DAX measures
    Create the 12 measures in [`measures.dax`](measures.dax) one by one
    (Modelling → New measure, paste, press Enter). Format currency measures as ₹ with
    0 decimals and rate measures as Percentage with 1 decimal.

    ## 4. Dashboard layout
    **Page 1 — Sales Overview:** KPI cards (Revenue, Profit, Profit Margin %, Average
Order Value, Return Rate %); bar chart Revenue by Category; line chart Revenue by Month;
donut chart Orders by Device; slicers for Category, Order Status, Year.
**Page 2 — Customer & Operations:** bar chart Revenue by Acquisition Channel; bar chart
Return Rate % by Category; table Top 10 Customers by Revenue; bar chart Orders by
Payment Mode.

    ## 5. Finishing touches
    - Theme: dark navy (#0F2A44) headers, teal (#0E7C7B) accents, white cards.
    - Add a text box title on each page and a small note: "Synthetic sample data — portfolio project".
    - Turn on data labels for bar charts; sort category charts descending by value.
