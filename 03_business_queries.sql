-- ============================================================
-- UPI Payments Analytics | Business Queries
-- Author: Jui Kalage
-- Description: 35+ queries answering real business questions
-- ============================================================


-- ════════════════════════════════════════════════════════════
-- SECTION A — OVERVIEW KPIs
-- ════════════════════════════════════════════════════════════

-- A1. Total transactions, volume, and success rate
SELECT
    COUNT(*)                                              AS total_transactions,
    SUM(amount_inr)                                       AS total_volume_inr,
    ROUND(AVG(amount_inr), 2)                             AS avg_transaction_value,
    SUM(CASE WHEN transaction_status = 'SUCCESS' THEN 1 ELSE 0 END) AS successful_txns,
    SUM(CASE WHEN transaction_status = 'FAILED'  THEN 1 ELSE 0 END) AS failed_txns,
    ROUND(
        SUM(CASE WHEN transaction_status = 'SUCCESS' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
    2) AS success_rate_pct
FROM upi_transactions;

-- A2. Net cash flow (total credits vs debits proxy)
SELECT
    SUM(CASE WHEN transaction_type = 'P2P' THEN amount_inr ELSE 0 END) AS p2p_volume,
    SUM(CASE WHEN transaction_type = 'P2M' THEN amount_inr ELSE 0 END) AS p2m_volume,
    SUM(CASE WHEN transaction_type = 'Bill Payment' THEN amount_inr ELSE 0 END) AS bill_volume,
    SUM(CASE WHEN transaction_type = 'Recharge'     THEN amount_inr ELSE 0 END) AS recharge_volume,
    SUM(amount_inr) AS total_volume
FROM upi_transactions
WHERE transaction_status = 'SUCCESS';


-- ════════════════════════════════════════════════════════════
-- SECTION B — FAILURE ANALYSIS  (most important for Navi!)
-- ════════════════════════════════════════════════════════════

-- B1. Overall failure rate
SELECT
    ROUND(
        SUM(CASE WHEN transaction_status = 'FAILED' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
    2) AS failure_rate_pct
FROM upi_transactions;

-- B2. Failure rate by sender bank — which bank causes most failures?
SELECT
    sender_bank,
    COUNT(*)                                                               AS total_txns,
    SUM(CASE WHEN transaction_status = 'FAILED' THEN 1 ELSE 0 END)        AS failed_txns,
    ROUND(
        SUM(CASE WHEN transaction_status = 'FAILED' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
    2) AS failure_rate_pct
FROM upi_transactions
GROUP BY sender_bank
ORDER BY failure_rate_pct DESC;

-- B3. Failure rate by transaction type
SELECT
    transaction_type,
    COUNT(*)                                                               AS total,
    SUM(CASE WHEN transaction_status = 'FAILED' THEN 1 ELSE 0 END)        AS failed,
    ROUND(
        SUM(CASE WHEN transaction_status = 'FAILED' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
    2) AS failure_rate_pct
FROM upi_transactions
GROUP BY transaction_type
ORDER BY failure_rate_pct DESC;

-- B4. Failure rate by network type — is 3G causing failures?
SELECT
    network_type,
    COUNT(*)                                                               AS total,
    SUM(CASE WHEN transaction_status = 'FAILED' THEN 1 ELSE 0 END)        AS failed,
    ROUND(
        SUM(CASE WHEN transaction_status = 'FAILED' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
    2) AS failure_rate_pct
FROM upi_transactions
GROUP BY network_type
ORDER BY failure_rate_pct DESC;

-- B5. Failure rate by device type
SELECT
    device_type,
    COUNT(*)                                                               AS total,
    SUM(CASE WHEN transaction_status = 'FAILED' THEN 1 ELSE 0 END)        AS failed,
    ROUND(
        SUM(CASE WHEN transaction_status = 'FAILED' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
    2) AS failure_rate_pct
FROM upi_transactions
GROUP BY device_type
ORDER BY failure_rate_pct DESC;

-- B6. Failure rate by hour of day — peak failure hours?
SELECT
    hour_of_day,
    COUNT(*)                                                               AS total,
    SUM(CASE WHEN transaction_status = 'FAILED' THEN 1 ELSE 0 END)        AS failed,
    ROUND(
        SUM(CASE WHEN transaction_status = 'FAILED' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
    2) AS failure_rate_pct
FROM upi_transactions
GROUP BY hour_of_day
ORDER BY hour_of_day;


-- ════════════════════════════════════════════════════════════
-- SECTION C — TRANSACTION TRENDS
-- ════════════════════════════════════════════════════════════

-- C1. Monthly transaction volume trend
SELECT
    DATE_FORMAT(timestamp, '%Y-%m')   AS month,
    COUNT(*)                          AS total_txns,
    SUM(amount_inr)                   AS total_volume,
    ROUND(AVG(amount_inr), 2)         AS avg_ticket_size,
    SUM(CASE WHEN transaction_status = 'SUCCESS' THEN 1 ELSE 0 END) AS successful
FROM upi_transactions
GROUP BY DATE_FORMAT(timestamp, '%Y-%m')
ORDER BY month;

-- C2. Daily transaction count
SELECT
    DATE(timestamp)   AS txn_date,
    COUNT(*)          AS daily_txns,
    SUM(amount_inr)   AS daily_volume
FROM upi_transactions
GROUP BY DATE(timestamp)
ORDER BY txn_date;

-- C3. Weekday vs weekend comparison
SELECT
    CASE WHEN is_weekend = 1 THEN 'Weekend' ELSE 'Weekday' END AS day_type,
    COUNT(*)                  AS total_txns,
    ROUND(AVG(amount_inr), 2) AS avg_amount,
    SUM(amount_inr)           AS total_volume
FROM upi_transactions
GROUP BY is_weekend;

-- C4. Day of week pattern — which day has highest volume?
SELECT
    day_of_week,
    COUNT(*)                  AS total_txns,
    ROUND(AVG(amount_inr), 2) AS avg_amount
FROM upi_transactions
GROUP BY day_of_week
ORDER BY total_txns DESC;

-- C5. Peak hour analysis — when are transactions highest?
SELECT
    hour_of_day,
    COUNT(*)          AS txn_count,
    SUM(amount_inr)   AS volume
FROM upi_transactions
GROUP BY hour_of_day
ORDER BY txn_count DESC
LIMIT 5;


-- ════════════════════════════════════════════════════════════
-- SECTION D — MERCHANT & CATEGORY ANALYSIS
-- ════════════════════════════════════════════════════════════

-- D1. Category-wise spend breakdown
SELECT
    merchant_category,
    COUNT(*)                  AS total_txns,
    SUM(amount_inr)           AS total_spend,
    ROUND(AVG(amount_inr), 2) AS avg_spend,
    ROUND(SUM(amount_inr) * 100.0 / SUM(SUM(amount_inr)) OVER (), 2) AS pct_of_total
FROM upi_transactions
WHERE transaction_status = 'SUCCESS'
GROUP BY merchant_category
ORDER BY total_spend DESC;

-- D2. Top 3 categories by transaction count
SELECT
    merchant_category,
    COUNT(*) AS txn_count
FROM upi_transactions
GROUP BY merchant_category
ORDER BY txn_count DESC
LIMIT 3;

-- D3. High-value transactions (above 10,000)
SELECT
    transaction_id,
    timestamp,
    merchant_category,
    amount_inr,
    sender_bank,
    transaction_status
FROM upi_transactions
WHERE amount_inr > 10000
ORDER BY amount_inr DESC
LIMIT 20;

-- D4. Average transaction value by category and age group
SELECT
    merchant_category,
    sender_age_group,
    ROUND(AVG(amount_inr), 2) AS avg_spend
FROM upi_transactions
WHERE transaction_status = 'SUCCESS'
GROUP BY merchant_category, sender_age_group
ORDER BY merchant_category, avg_spend DESC;


-- ════════════════════════════════════════════════════════════
-- SECTION E — BANK & STATE ANALYSIS
-- ════════════════════════════════════════════════════════════

-- E1. Transaction volume by sender bank
SELECT
    sender_bank,
    COUNT(*)          AS total_txns,
    SUM(amount_inr)   AS total_volume,
    ROUND(SUM(amount_inr) * 100.0 / SUM(SUM(amount_inr)) OVER (), 2) AS pct_share
FROM upi_transactions
GROUP BY sender_bank
ORDER BY total_volume DESC;

-- E2. State-wise transaction volume
SELECT
    sender_state,
    COUNT(*)          AS total_txns,
    SUM(amount_inr)   AS total_volume,
    ROUND(AVG(amount_inr), 2) AS avg_txn
FROM upi_transactions
WHERE transaction_status = 'SUCCESS'
GROUP BY sender_state
ORDER BY total_volume DESC;

-- E3. Most common sender-receiver bank pairs
SELECT
    sender_bank,
    receiver_bank,
    COUNT(*) AS txn_count
FROM upi_transactions
GROUP BY sender_bank, receiver_bank
ORDER BY txn_count DESC
LIMIT 10;


-- ════════════════════════════════════════════════════════════
-- SECTION F — WINDOW FUNCTIONS (interview favourite!)
-- ════════════════════════════════════════════════════════════

-- F1. Running total of transactions by month
SELECT
    DATE_FORMAT(timestamp, '%Y-%m') AS month,
    COUNT(*)                        AS monthly_txns,
    SUM(COUNT(*)) OVER (
        ORDER BY DATE_FORMAT(timestamp, '%Y-%m')
    )                               AS running_total_txns
FROM upi_transactions
GROUP BY DATE_FORMAT(timestamp, '%Y-%m');

-- F2. Rank banks by transaction volume
SELECT
    sender_bank,
    SUM(amount_inr) AS total_volume,
    RANK() OVER (ORDER BY SUM(amount_inr) DESC) AS volume_rank
FROM upi_transactions
GROUP BY sender_bank;

-- F3. Month-over-month growth in transaction count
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
    LAG(txn_count) OVER (ORDER BY month)  AS prev_month_count,
    ROUND(
        (txn_count - LAG(txn_count) OVER (ORDER BY month)) * 100.0 /
         LAG(txn_count) OVER (ORDER BY month),
    2) AS mom_growth_pct
FROM monthly;

-- F4. Each bank's failure rate vs overall average (comparison)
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
    ROUND(failed * 100.0 / total, 2)                            AS bank_failure_rate,
    ROUND(SUM(failed) OVER () * 100.0 / SUM(total) OVER (), 2) AS overall_failure_rate,
    ROUND(failed * 100.0 / total, 2) -
    ROUND(SUM(failed) OVER () * 100.0 / SUM(total) OVER (), 2) AS diff_from_avg
FROM bank_stats
ORDER BY diff_from_avg DESC;

-- F5. Top category per state (using RANK)
WITH category_state AS (
    SELECT
        sender_state,
        merchant_category,
        SUM(amount_inr) AS spend,
        RANK() OVER (PARTITION BY sender_state ORDER BY SUM(amount_inr) DESC) AS rnk
    FROM upi_transactions
    WHERE transaction_status = 'SUCCESS'
    GROUP BY sender_state, merchant_category
)
SELECT sender_state, merchant_category, spend
FROM category_state
WHERE rnk = 1;


-- ════════════════════════════════════════════════════════════
-- SECTION G — FRAUD DETECTION
-- ════════════════════════════════════════════════════════════

-- G1. Fraud transaction summary
SELECT
    COUNT(*)          AS total_fraud_txns,
    SUM(amount_inr)   AS total_fraud_amount,
    ROUND(AVG(amount_inr), 2) AS avg_fraud_amount
FROM upi_transactions
WHERE fraud_flag = 1;

-- G2. Fraud by bank
SELECT
    sender_bank,
    COUNT(*) AS fraud_count,
    SUM(amount_inr) AS fraud_amount
FROM upi_transactions
WHERE fraud_flag = 1
GROUP BY sender_bank
ORDER BY fraud_count DESC;

-- G3. Fraud by hour — do frauds happen at night?
SELECT
    hour_of_day,
    COUNT(*) AS fraud_count
FROM upi_transactions
WHERE fraud_flag = 1
GROUP BY hour_of_day
ORDER BY fraud_count DESC;
