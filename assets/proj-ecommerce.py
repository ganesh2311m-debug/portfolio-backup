"""
E-Commerce Analytics — R. Balaganesh (fresher portfolio project)
Dataset: synthetic/sample data generated with a fixed seed (42). Not real company data.
Run:  python ecommerce_analysis.py
Outputs: printed KPIs/insights + chart PNGs in python/output/
Note: revenue/profit KPIs use Delivered orders only; returns/cancellations are reported separately.
"""
from pathlib import Path
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

BASE = Path(__file__).resolve().parent.parent
OUT = Path(__file__).resolve().parent / "output"
OUT.mkdir(parents=True, exist_ok=True)

orders = pd.read_csv(BASE / "data" / "ecommerce_orders.csv", parse_dates=["order_date"])
customers = pd.read_csv(BASE / "data" / "ecommerce_customers.csv", parse_dates=["signup_date"])

# --- Cleaning ---
orders = orders.drop_duplicates("order_id")
orders = orders[(orders["quantity"] > 0) & (orders["revenue"] >= 0)]
delivered = orders[orders["order_status"] == "Delivered"].copy()

# --- Headline KPIs ---
total_orders = len(orders)
revenue = delivered["revenue"].sum()
profit = delivered["profit"].sum()
aov = delivered["revenue"].mean()
return_rate = (orders["order_status"] == "Returned").mean() * 100
cancel_rate = (orders["order_status"] == "Cancelled").mean() * 100
repeat_customers = delivered.groupby("customer_id").size()
repeat_rate = (repeat_customers > 1).mean() * 100

print("=== E-Commerce Analytics (synthetic data) ===")
print(f"Total orders           : {total_orders:,}  (delivered {len(delivered):,})")
print(f"Delivered revenue      : ₹{revenue:,.0f}")
print(f"Delivered profit       : ₹{profit:,.0f}  (margin {profit / revenue * 100:.1f}%)")
print(f"Average order value    : ₹{aov:,.0f}")
print(f"Return rate            : {return_rate:.1f}%   Cancellation rate: {cancel_rate:.1f}%")
print(f"Repeat customer rate   : {repeat_rate:.1f}% of buying customers ordered more than once")

# --- Segments ---
by_category = (delivered.groupby("category")
               .agg(orders=("order_id", "count"), revenue=("revenue", "sum"), profit=("profit", "sum"))
               .assign(margin_pct=lambda d: (d["profit"] / d["revenue"] * 100).round(1))
               .sort_values("revenue", ascending=False))
print("\nRevenue & profit by category (delivered):\n", by_category.round(0).to_string())

monthly = delivered.groupby(delivered["order_date"].dt.to_period("M"))["revenue"].sum()
monthly.index = monthly.index.to_timestamp()
print("\nMonthly delivered revenue (last 6 months):\n", monthly.tail(6).round(0).to_string())

merged = delivered.merge(customers, on="customer_id", how="left")
by_channel = (merged.groupby("acquisition_channel")
              .agg(customers=("customer_id", "nunique"), revenue=("revenue", "sum"))
              .assign(revenue_per_customer=lambda d: (d["revenue"] / d["customers"]).round(0))
              .sort_values("revenue", ascending=False))
print("\nRevenue by acquisition channel:\n", by_channel.round(0).to_string())
print("\nOrders by device:\n", orders["device"].value_counts(normalize=True).mul(100).round(1).to_string())

# --- Charts ---
plt.rcParams["figure.figsize"] = (8, 4.5)
ax = by_category["revenue"].plot(kind="bar", color="#0E7C7B")
ax.set_title("Delivered Revenue by Category (₹)"); ax.set_ylabel("Revenue (₹)"); ax.set_xlabel("")
plt.tight_layout(); plt.savefig(OUT / "revenue_by_category.png", dpi=150); plt.close()

ax = monthly.plot(kind="line", marker="o", color="#0F2A44")
ax.set_title("Monthly Delivered Revenue (₹)"); ax.set_ylabel("Revenue (₹)"); ax.set_xlabel("")
plt.tight_layout(); plt.savefig(OUT / "monthly_revenue_trend.png", dpi=150); plt.close()

ax = by_channel["revenue_per_customer"].plot(kind="bar", color="#F2B705")
ax.set_title("Revenue per Customer by Acquisition Channel (₹)"); ax.set_ylabel("₹ per customer"); ax.set_xlabel("")
plt.tight_layout(); plt.savefig(OUT / "revenue_per_customer_by_channel.png", dpi=150); plt.close()

print(f"\nCharts saved to: {OUT}")
