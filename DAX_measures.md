# Power BI DAX Measures — UPI Payments Analytics
**Copy these measures exactly into Power BI**

---

## Page 1 — Executive Dashboard KPIs

```dax
-- Total Transactions
Total Transactions = COUNTROWS(upi_transactions)

-- Total Volume
Total Volume = SUM(upi_transactions[amount_inr])

-- Average Transaction Value
Avg Transaction Value = AVERAGE(upi_transactions[amount_inr])

-- Success Rate %
Success Rate = 
DIVIDE(
    COUNTROWS(FILTER(upi_transactions, upi_transactions[transaction_status] = "SUCCESS")),
    COUNTROWS(upi_transactions)
) * 100

-- Failure Rate %
Failure Rate = 
DIVIDE(
    COUNTROWS(FILTER(upi_transactions, upi_transactions[transaction_status] = "FAILED")),
    COUNTROWS(upi_transactions)
) * 100

-- Total Fraud Transactions
Fraud Transactions = 
COUNTROWS(FILTER(upi_transactions, upi_transactions[fraud_flag] = 1))
```

---

## Page 2 — Transaction Analytics

```dax
-- P2P Volume
P2P Volume = 
CALCULATE(
    SUM(upi_transactions[amount_inr]),
    upi_transactions[transaction_type] = "P2P"
)

-- P2M Volume
P2M Volume = 
CALCULATE(
    SUM(upi_transactions[amount_inr]),
    upi_transactions[transaction_type] = "P2M"
)

-- Weekend vs Weekday Transactions
Weekend Transactions = 
CALCULATE(
    COUNTROWS(upi_transactions),
    upi_transactions[is_weekend] = 1
)

-- Month-over-Month Growth %
MoM Growth = 
VAR CurrentMonth = SUM(upi_transactions[amount_inr])
VAR PrevMonth = CALCULATE(
    SUM(upi_transactions[amount_inr]),
    DATEADD(upi_transactions[timestamp], -1, MONTH)
)
RETURN DIVIDE(CurrentMonth - PrevMonth, PrevMonth) * 100
```

---

## Page 3 — Operational Analytics

```dax
-- Failure Rate by Bank (use in table visual)
Bank Failure Rate = 
DIVIDE(
    CALCULATE(COUNTROWS(upi_transactions), upi_transactions[transaction_status] = "FAILED"),
    COUNTROWS(upi_transactions)
) * 100

-- High Value Transaction Flag (above 10000)
High Value Txns = 
COUNTROWS(FILTER(upi_transactions, upi_transactions[amount_inr] > 10000))

-- 3G Failure Rate
3G Failure Rate = 
CALCULATE(
    DIVIDE(
        COUNTROWS(FILTER(upi_transactions, upi_transactions[transaction_status] = "FAILED")),
        COUNTROWS(upi_transactions)
    ),
    upi_transactions[network_type] = "3G"
) * 100
```

---

## Dashboard Pages — What to Build

### Page 1 — Executive Dashboard
- Card visuals: Total Transactions, Total Volume, Success Rate %, Failure Rate %
- Donut chart: Transaction Type split (P2P/P2M/Bill/Recharge)
- Bar chart: Top 5 states by volume

### Page 2 — Transaction Analytics
- Line chart: Monthly transaction trend (Jan–Dec 2024)
- Bar chart: Category-wise spend
- Matrix: Day of week vs Hour of day heatmap
- Slicer: Transaction Type, Bank

### Page 3 — Failure & Operational Analytics
- Bar chart: Failure rate by bank
- Line chart: Failure rate by hour
- Bar chart: Failure rate by network type
- Slicer: Month, State

### Page 4 — Insights Summary
- Text boxes with key findings
- KPI cards showing before/after or benchmark comparisons
- Table: Bank performance scorecard
