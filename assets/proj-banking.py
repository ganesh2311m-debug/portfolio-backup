"""
Banking Customer Analysis — R. Balaganesh (fresher portfolio project)
Dataset: synthetic/sample data generated with a fixed seed (42). Not real bank data.
Run:  python banking_analysis.py
Outputs: printed KPIs/insights + chart PNGs in python/output/
"""
from pathlib import Path
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

BASE = Path(__file__).resolve().parent.parent
OUT = Path(__file__).resolve().parent / "output"
OUT.mkdir(parents=True, exist_ok=True)

customers = pd.read_csv(BASE / "data" / "bank_customers.csv")
transactions = pd.read_csv(BASE / "data" / "bank_transactions.csv", parse_dates=["transaction_date"])

# --- Cleaning ---
customers = customers.drop_duplicates("customer_id")
customers["city"] = customers["city"].str.strip()
numeric = ["age", "tenure_months", "monthly_income", "account_balance", "credit_score", "digital_usage_score"]
customers[numeric] = customers[numeric].apply(pd.to_numeric, errors="coerce")
customers = customers.dropna(subset=numeric)
transactions = transactions[transactions["amount"] > 0]

# --- Headline KPIs ---
total_customers = len(customers)
churn_rate = customers["churned"].mean() * 100
avg_balance = customers["account_balance"].mean()
avg_credit = customers["credit_score"].mean()
total_tx_value = transactions["amount"].sum()

print("=== Banking Customer Analysis (synthetic data) ===")
print(f"Total customers        : {total_customers:,}")
print(f"Churn rate             : {churn_rate:.1f}%  ({customers['churned'].sum():,} churned)")
print(f"Average balance        : ₹{avg_balance:,.0f}")
print(f"Average credit score   : {avg_credit:.0f}")
print(f"Transactions analysed  : {len(transactions):,}  (total value ₹{total_tx_value:,.0f})")

# --- Segments ---
def churn_by(column):
    return (customers.groupby(column, observed=True)["churned"].agg(["count", "mean"])
            .rename(columns={"count": "customers", "mean": "churn_rate"})
            .assign(churn_rate=lambda d: (d["churn_rate"] * 100).round(1))
            .sort_values("churn_rate", ascending=False))

print("\nChurn by account type:\n", churn_by("account_type").to_string())
print("\nChurn by credit card holding:\n", churn_by("has_credit_card").to_string())

customers["balance_band"] = pd.cut(customers["account_balance"],
    bins=[0, 10000, 50000, 150000, float("inf")],
    labels=["< ₹10k", "₹10k–50k", "₹50k–1.5L", "> ₹1.5L"])
print("\nChurn by balance band:\n", churn_by("balance_band").to_string())

customers["age_group"] = pd.cut(customers["age"], bins=[17, 30, 45, 60, 100],
                                labels=["18–30", "31–45", "46–60", "60+"])
print("\nCustomers by age group:\n", customers["age_group"].value_counts().sort_index().to_string())

channel = transactions.groupby("channel")["amount"].agg(["count", "sum"]).sort_values("sum", ascending=False)
print("\nTransaction value by channel:\n", channel.round(0).to_string())

# --- Charts ---
plt.rcParams["figure.figsize"] = (8, 4.5)
ax = churn_by("account_type")["churn_rate"].plot(kind="bar", color="#0E7C7B")
ax.set_title("Churn Rate by Account Type (%)"); ax.set_ylabel("Churn rate (%)"); ax.set_xlabel("")
plt.tight_layout(); plt.savefig(OUT / "churn_by_account_type.png", dpi=150); plt.close()

ax = churn_by("balance_band").reindex(["< ₹10k", "₹10k–50k", "₹50k–1.5L", "> ₹1.5L"])["churn_rate"].plot(kind="bar", color="#0F2A44")
ax.set_title("Churn Rate by Balance Band (%)"); ax.set_ylabel("Churn rate (%)"); ax.set_xlabel("")
plt.tight_layout(); plt.savefig(OUT / "churn_by_balance_band.png", dpi=150); plt.close()

ax = channel["sum"].plot(kind="bar", color="#F2B705")
ax.set_title("Transaction Value by Channel (₹)"); ax.set_ylabel("Total amount (₹)"); ax.set_xlabel("")
plt.tight_layout(); plt.savefig(OUT / "transaction_value_by_channel.png", dpi=150); plt.close()

print(f"\nCharts saved to: {OUT}")
