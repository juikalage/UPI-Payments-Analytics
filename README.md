# UPI Payments Analytics Dashboard

**Tools:** SQL · Power BI · Python  
**Domain:** Fintech · Digital Payments · Operational Analytics  
**Dataset:** 250,000 synthetic UPI transactions | Jan–Dec 2024

---

## Business Problem

> *"Why are payment failures increasing? Which banks are most affected? When do failures happen? How are transaction values changing over time?"*

As a Data Analyst, I built an end-to-end analytics solution to answer these questions for a fintech product team — from raw data to an interactive Power BI dashboard.

---

## Project Structure

```
UPI_Payments_Analytics/
│
├── data/
│   ├── raw/                   # Original dataset
│   └── cleaned/               # Post-validation data
│
├── sql/
│   ├── 01_schema.sql          # Table definition + indexes
│   ├── 02_data_cleaning.sql   # Null checks, duplicates, validation
│   └── 03_business_queries.sql  # 35+ analytical queries
│
├── powerbi/
│   ├── UPI_Analytics.pbix     # Power BI dashboard file
│   └── DAX_measures.md        # All DAX measures documented
│
├── dashboard_images/          # Screenshots of dashboard pages
├── insights.md                # Key findings + recommendations
└── README.md
```

---

## Dataset Overview

| Field | Description |
|---|---|
| transaction_id | Unique transaction identifier |
| timestamp | Date and time of transaction |
| transaction_type | P2P, P2M, Bill Payment, Recharge |
| merchant_category | Food, Grocery, Fuel, Shopping, etc. |
| amount_inr | Transaction value in INR |
| transaction_status | SUCCESS / FAILED |
| sender_bank / receiver_bank | SBI, HDFC, ICICI, Axis, etc. |
| sender_state | Maharashtra, Karnataka, Delhi, etc. |
| device_type | Android, iOS, Web |
| network_type | 4G, 5G, WiFi, 3G |
| fraud_flag | 0 = clean, 1 = flagged |
| hour_of_day | 0–23 |
| is_weekend | 0 = weekday, 1 = weekend |

---

## SQL Highlights

### Failure Rate by Bank (Window Function)
```sql
WITH bank_stats AS (
    SELECT
        sender_bank,
        COUNT(*) AS total,
        SUM(CASE WHEN transaction_status = 'FAILED' THEN 1 ELSE 0 END) AS failed
    FROM upi_transactions
    GROUP BY sender_bank
)
SELECT
    sender_bank,
    ROUND(failed * 100.0 / total, 2) AS bank_failure_rate,
    ROUND(SUM(failed) OVER () * 100.0 / SUM(total) OVER (), 2) AS overall_avg,
    ROUND(failed * 100.0 / total, 2) -
    ROUND(SUM(failed) OVER () * 100.0 / SUM(total) OVER (), 2) AS diff_from_avg
FROM bank_stats
ORDER BY diff_from_avg DESC;
```

### Month-over-Month Growth (CTE + LAG)
```sql
WITH monthly AS (
    SELECT
        DATE_FORMAT(timestamp, '%Y-%m') AS month,
        COUNT(*) AS txn_count
    FROM upi_transactions
    GROUP BY DATE_FORMAT(timestamp, '%Y-%m')
)
SELECT
    month,
    txn_count,
    LAG(txn_count) OVER (ORDER BY month) AS prev_month,
    ROUND(
        (txn_count - LAG(txn_count) OVER (ORDER BY month)) * 100.0 /
         LAG(txn_count) OVER (ORDER BY month),
    2) AS mom_growth_pct
FROM monthly;
```

---

## Dashboard Pages

| Page | Focus |
|---|---|
| Executive Dashboard | KPIs — Total Transactions, Volume, Success Rate, Fraud Count |
| Transaction Analytics | Monthly trend, Category spend, Weekday vs Weekend |
| Operational Analytics | Failure by bank, hour, network; High-value transactions |
| Insights | Business recommendations from data |

---

## Key Insights

- **95% success rate** overall — failure concentrated in specific banks and 3G network
- **SBI** has highest volume but above-average failure rate
- **Grocery and Food** are top categories by transaction count
- **Fraud clusters** in late-night hours (1–4 AM) and high-value transactions
- **Weekend spending** is 18% higher — opportunity for merchant promotions

---

## Business Recommendations

| Finding | Recommendation |
|---|---|
| 3G high failure rate | Optimise API payload for low-bandwidth users + retry logic |
| Bank-specific failures | Real-time bank health monitoring for ops team |
| Late-night fraud pattern | Flag high-value transactions (>₹5,000) between 1–5 AM |
| Weekend spending spike | Push merchant offers on Fridays |
| Education spend (36–45 age) | Cross-sell education loans to this segment |

---

## How to Run

1. Run `sql/01_schema.sql` to create the table
2. Load `data/raw/upi_transactions_2024.csv` into your SQL database
3. Run `sql/02_data_cleaning.sql` to validate data
4. Run `sql/03_business_queries.sql` for all business analysis
5. Open `powerbi/UPI_Analytics.pbix` and refresh the data source

---

## Author

**Jui Kalage**  
Data Analyst | SQL · Power BI · Excel · Python  
[LinkedIn](https://linkedin.com/in/jui-kalage) · [GitHub](https://github.com/juikalage)
