-- ============================================================
-- UPI Payments Analytics | Data Cleaning
-- Author: Jui Kalage
-- Description: Validate, inspect, and clean raw data
-- ============================================================

-- ── 1. ROW COUNT ─────────────────────────────────────────────
SELECT COUNT(*) AS total_records
FROM upi_transactions;

-- ── 2. NULL CHECK — find missing values in key columns ───────
SELECT
    SUM(CASE WHEN transaction_id     IS NULL THEN 1 ELSE 0 END) AS null_txn_id,
    SUM(CASE WHEN timestamp          IS NULL THEN 1 ELSE 0 END) AS null_timestamp,
    SUM(CASE WHEN amount_inr         IS NULL THEN 1 ELSE 0 END) AS null_amount,
    SUM(CASE WHEN transaction_status IS NULL THEN 1 ELSE 0 END) AS null_status,
    SUM(CASE WHEN sender_bank        IS NULL THEN 1 ELSE 0 END) AS null_sender_bank
FROM upi_transactions;

-- ── 3. DUPLICATE CHECK ───────────────────────────────────────
SELECT transaction_id, COUNT(*) AS occurrences
FROM upi_transactions
GROUP BY transaction_id
HAVING COUNT(*) > 1;

-- ── 4. AMOUNT RANGE CHECK — catch outliers ───────────────────
SELECT
    MIN(amount_inr)  AS min_amount,
    MAX(amount_inr)  AS max_amount,
    AVG(amount_inr)  AS avg_amount,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY amount_inr) AS median_amount
FROM upi_transactions;

-- Transactions above UPI limit (should not exist)
SELECT COUNT(*) AS above_limit
FROM upi_transactions
WHERE amount_inr > 100000;

-- ── 5. STATUS DISTRIBUTION ───────────────────────────────────
SELECT
    transaction_status,
    COUNT(*)                              AS count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct
FROM upi_transactions
GROUP BY transaction_status;

-- ── 6. DATE RANGE CHECK ──────────────────────────────────────
SELECT
    MIN(timestamp) AS earliest_txn,
    MAX(timestamp) AS latest_txn
FROM upi_transactions;

-- ── 7. DISTINCT VALUES — categorical columns ─────────────────
SELECT DISTINCT transaction_type  FROM upi_transactions;
SELECT DISTINCT merchant_category FROM upi_transactions;
SELECT DISTINCT sender_bank       FROM upi_transactions;
SELECT DISTINCT device_type       FROM upi_transactions;
SELECT DISTINCT network_type      FROM upi_transactions;
