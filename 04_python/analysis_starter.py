# E-Commerce Sales Analysis - starter script
# Run from this folder or update DATA_DIR.
from pathlib import Path
import pandas as pd
import numpy as np
from scipy import stats

DATA_DIR = Path("../01_data")
orders = pd.read_csv(DATA_DIR/"orders.csv", parse_dates=["Order_Date","Ship_Date"])
customers = pd.read_csv(DATA_DIR/"customers.csv")
products = pd.read_csv(DATA_DIR/"products.csv")

df = orders.merge(customers, on="Customer_ID").merge(products, on="Product_ID")
print("Shape:", df.shape)
print("Missing values:\n", df.isna().sum())
print("KPI summary:\n", df[["Sales_EUR","Net_Sales_EUR","Net_Profit_EUR"]].sum())
print("Discount-profit correlation:", df[["Discount_Rate","Profit_EUR"]].corr().iloc[0,1])
