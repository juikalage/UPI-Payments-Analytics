-- ============================================================
-- UPI Payments Analytics | Schema
-- Author: Jui Kalage
-- Description: Table definition for UPI transactions dataset
-- ============================================================

CREATE TABLE IF NOT EXISTS upi_transactions (
    transaction_id       VARCHAR(20)     PRIMARY KEY,
    timestamp            DATETIME        NOT NULL,
    transaction_type     VARCHAR(20),    -- P2P, P2M, Bill Payment, Recharge
    merchant_category    VARCHAR(30),    -- Food, Grocery, Fuel, etc.
    amount_inr           DECIMAL(10,2),
    transaction_status   VARCHAR(10),    -- SUCCESS, FAILED
    sender_age_group     VARCHAR(10),
    receiver_age_group   VARCHAR(10),
    sender_state         VARCHAR(30),
    sender_bank          VARCHAR(20),
    receiver_bank        VARCHAR(20),
    device_type          VARCHAR(10),    -- Android, iOS, Web
    network_type         VARCHAR(5),     -- 4G, 5G, WiFi, 3G
    fraud_flag           INT,            -- 0 = clean, 1 = fraud
    hour_of_day          INT,
    day_of_week          VARCHAR(10),
    is_weekend           INT             -- 0 = weekday, 1 = weekend
);

-- Index for faster filtering
CREATE INDEX IF NOT EXISTS idx_status   ON upi_transactions(transaction_status);
CREATE INDEX IF NOT EXISTS idx_bank     ON upi_transactions(sender_bank);
CREATE INDEX IF NOT EXISTS idx_date     ON upi_transactions(timestamp);
CREATE INDEX IF NOT EXISTS idx_category ON upi_transactions(merchant_category);
