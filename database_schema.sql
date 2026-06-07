-- Database Schema for Subscription Trimmer App
-- Database: SQLite

PRAGMA foreign_keys = ON;

-- 1. Table: Users
-- Lưu thông tin người dùng và thông tin đăng nhập
CREATE TABLE IF NOT EXISTS Users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username TEXT NOT NULL UNIQUE,
    password TEXT NOT NULL, -- Nên được hash trước khi lưu
    fullname TEXT,
    email TEXT UNIQUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 2. Table: Cards
-- Lưu thông tin thẻ tín dụng/ATM của từng user
CREATE TABLE IF NOT EXISTS Cards (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    card_name TEXT NOT NULL,           -- Ví dụ: Visa Signature
    bank_name TEXT NOT NULL,           -- Ví dụ: Techcombank, VIB
    statement_day INTEGER NOT NULL,    -- Ngày chốt sao kê hàng tháng (1-31)
    grace_period INTEGER NOT NULL,     -- Số ngày được gia hạn sau ngày chốt (VD: 15, 20, 25 ngày)
    last_4_digits TEXT,                -- Optional: 4 số cuối để người dùng dễ phân biệt
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(id) ON DELETE CASCADE
);

-- 3. Table: Subscriptions
-- Lưu các gói dịch vụ định kỳ
CREATE TABLE IF NOT EXISTS Subscriptions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    card_id INTEGER NOT NULL,
    subscription_name TEXT NOT NULL,    -- Ví dụ: Netflix, Spotify
    amount REAL NOT NULL,               -- Số tiền
    currency TEXT DEFAULT 'VND',
    cycle TEXT NOT NULL,                -- 'MONTHLY' hoặc 'YEARLY'
    billing_day INTEGER NOT NULL,       -- Ngày ứng dụng quét tiền hàng tháng (1-31)
    is_active INTEGER DEFAULT 1,        -- 1: Đang dùng, 0: Đã hủy (Để dừng sinh Transaction)
    category TEXT,                      -- Ví dụ: Entertainment, Work, Education
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (card_id) REFERENCES Cards(id) ON DELETE CASCADE
);

-- 4. Table: Transactions
-- Lưu lịch sử và các khoản dự kiến thu
CREATE TABLE IF NOT EXISTS Transactions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    subscription_id INTEGER NOT NULL,
    amount REAL NOT NULL,
    status TEXT NOT NULL,               -- 'EXPECTED', 'SUCCESS', 'FAILED'
    transaction_date DATETIME NOT NULL, -- Ngày dự kiến/thực tế trừ tiền

    -- Logic bổ sung cho thẻ tín dụng:
    statement_date DATETIME,            -- Ngày chốt sao kê mà giao dịch này lọt vào
    bank_due_date DATETIME,             -- Ngày cuối cùng phải trả tiền cho ngân hàng

    note TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (subscription_id) REFERENCES Subscriptions(id) ON DELETE CASCADE
);

-- Index để query nhanh hơn
CREATE INDEX IF NOT EXISTS idx_transactions_date ON Transactions(transaction_date);
CREATE INDEX IF NOT EXISTS idx_subscriptions_card ON Subscriptions(card_id);
CREATE INDEX IF NOT EXISTS idx_cards_user ON Cards(user_id);
