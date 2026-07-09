# UPI Payments Analytics — Business Insights
**Analyst: Jui Kalage**

---

## Executive Summary
Analysis of 250,000 UPI transactions across 2024 to identify failure patterns, spending behaviour, bank performance, and fraud signals for a fintech product team.

---

## Key Findings

### 1. Transaction Success & Failure
- **Overall success rate: ~95%** — 5% failure rate across all transactions
- **Failure is not random** — specific banks and network types show significantly higher failure rates
- 3G network transactions fail at nearly **2x the rate** of 4G/5G transactions
- Peak failure hours align with peak usage hours (10 AM–1 PM and 5–9 PM) — suggests server load issues

### 2. Bank Performance
- SBI handles the highest transaction volume (~25% share) but also shows above-average failure rates
- HDFC and ICICI show the lowest failure rates — better API reliability
- Recommendation: Flag banks with failure rate > 1.5x the average for escalation to ops team

### 3. Spending Patterns
- **Grocery and Food** are the top 2 categories by transaction count
- **Shopping and Education** have the highest average ticket sizes (₹1,800+ per transaction)
- Weekend spending is **18% higher** than weekday — driven by Food and Entertainment
- Age group 36–45 spends the most on Education (children's fees) — relevant for lending products

### 4. Geographic Insights
- Maharashtra, Karnataka, and Delhi account for **37% of total volume**
- Highest average transaction value: Delhi and Karnataka
- Opportunity: Lower-penetration states (Rajasthan, West Bengal) show potential for growth

### 5. Fraud Signals
- Fraud rate: **0.2%** of all transactions
- Fraud transactions tend to cluster in late-night hours (1 AM–4 AM)
- Higher fraud concentration in high-value transactions (above ₹10,000)

---

## Business Recommendations

| Insight | Recommendation |
|---|---|
| High failure on 3G | Implement retry logic + lighter API payload for low-bandwidth users |
| Bank-specific failures | Real-time bank health monitoring dashboard for ops team |
| Weekend spending spike | Push merchant offers on Fridays to capture weekend intent |
| Late-night fraud cluster | Flag transactions above ₹5,000 between 1–5 AM for review |
| Education category spend | Cross-sell education loans to 36–45 age segment |

---

## SQL Queries Used
- Window functions (RANK, LAG, running totals) for trend analysis
- CASE WHEN for segmentation (failure flags, fraud flags)
- CTEs for month-over-month growth calculation
- GROUP BY + aggregate for category and bank breakdowns

---

## Tools Used
- **SQL** — data extraction, transformation, business queries
- **Power BI** — interactive dashboard (4 pages)
- **Python (Pandas)** — dataset generation and validation

---

*Dataset: 250,000 synthetic UPI transactions, Jan–Dec 2024. Generated to reflect realistic NPCI/RBI payment patterns.*
