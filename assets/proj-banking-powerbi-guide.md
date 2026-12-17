# Banking Customer Analysis — Power BI Build Guide

    > **Limitation, stated honestly:** a `.pbix` file cannot be authored in this
    > environment, so this folder contains everything needed to recreate the
    > dashboard in Power BI Desktop in ~30–45 minutes: the data model, ready-to-paste
    > DAX measures (`measures.dax`), and the exact page/visual layout below.
    > The dataset is synthetic/sample data (fixed seed 42), not real company data.

    ## 1. Load the data
    Power BI Desktop → **Get Data → Text/CSV** → load the CSV file(s) from `../data/`.
    Check column types in Power Query (dates as Date, amounts as Decimal Number).

    ## 2. Data model
    - `bank_customers` (dimension/fact, 3,500 rows) → `bank_transactions` (fact, 9,000 rows):
  one-to-many on `customer_id`, single-direction filter from customers to transactions.
- Add a Date table and relate `bank_transactions[transaction_date]` → `Date[Date]`.

    ## 3. DAX measures
    Create the 12 measures in [`measures.dax`](measures.dax) one by one
    (Modelling → New measure, paste, press Enter). Format currency measures as ₹ with
    0 decimals and rate measures as Percentage with 1 decimal.

    ## 4. Dashboard layout
    **Page 1 — Customer Overview:** KPI cards (Total Customers, Churn Rate %, Average
Balance, Average Credit Score); bar chart Churn Rate % by Account Type; bar chart
Customers by City; donut chart Customers by Account Type; slicers for City, Account Type, Gender.
**Page 2 — Churn & Transactions:** bar chart Churn Rate % by Balance Band (add a
calculated column for the band); line chart Transaction Value by Month; bar chart
Transaction Value by Channel; table of high-balance, low-digital-usage active customers.

    ## 5. Finishing touches
    - Theme: dark navy (#0F2A44) headers, teal (#0E7C7B) accents, white cards.
    - Add a text box title on each page and a small note: "Synthetic sample data — portfolio project".
    - Turn on data labels for bar charts; sort category charts descending by value.
