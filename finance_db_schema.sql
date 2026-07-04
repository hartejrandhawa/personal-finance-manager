-- Personal Finance Manager Database Schema for DuckDB
-- CS4470 Capstone Project - Fall 2025

-- ============================================================================
-- USER PROFILES
-- ============================================================================
-- Stores user profile information for authentication and profile management
CREATE TABLE profiles (
    profile_id INTEGER PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,  -- Store hashed passwords, never plain text
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_login TIMESTAMP,
    CONSTRAINT username_min_length CHECK (LENGTH(username) >= 3)
);

-- ============================================================================
-- ACCOUNTS
-- ============================================================================
-- Stores bank accounts and cash accounts for each profile
-- account_type: 'debit', 'credit', 'cash'
CREATE TABLE accounts (
    account_id INTEGER PRIMARY KEY,
    profile_id INTEGER NOT NULL,
    account_name VARCHAR(100) NOT NULL,
    account_type VARCHAR(20) NOT NULL,
    account_number_last4 VARCHAR(4),  -- Last 4 digits for identification
    current_balance DECIMAL(15, 2) DEFAULT 0.00,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (profile_id) REFERENCES profiles(profile_id) ON DELETE CASCADE,
    CONSTRAINT valid_account_type CHECK (account_type IN ('debit', 'credit', 'cash')),
    CONSTRAINT unique_account_per_profile UNIQUE (profile_id, account_name)
);

-- ============================================================================
-- TRANSACTION CATEGORIES
-- ============================================================================
-- Predefined and custom categories for transaction classification
CREATE TABLE categories (
    category_id INTEGER PRIMARY KEY,
    profile_id INTEGER,  -- NULL for system categories, profile_id for custom categories
    category_name VARCHAR(50) NOT NULL,
    category_type VARCHAR(20) DEFAULT 'expense',  -- 'expense', 'income', 'transfer'
    FOREIGN KEY (profile_id) REFERENCES profiles(profile_id) ON DELETE CASCADE,
    CONSTRAINT unique_category UNIQUE (profile_id, category_name)
);

-- ============================================================================
-- TRANSACTIONS
-- ============================================================================
-- Core transaction table storing all financial transactions
CREATE TABLE transactions (
    transaction_id INTEGER PRIMARY KEY,
    account_id INTEGER NOT NULL,
    transaction_date DATE NOT NULL,
    transaction_name VARCHAR(200) NOT NULL,
    amount DECIMAL(15, 2) NOT NULL,
    transaction_type VARCHAR(20) NOT NULL,  -- 'debit', 'credit', 'withdrawal', 'deposit'
    category_id INTEGER,
    description TEXT,
    source_type VARCHAR(20),  -- 'statement', 'receipt', 'manual', 'cash'
    is_inter_account BOOLEAN DEFAULT FALSE,  -- Flag for inter-account transactions
    linked_transaction_id INTEGER,  -- Links paired transactions (e.g., withdrawal + deposit)
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (account_id) REFERENCES accounts(account_id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE SET NULL,
    FOREIGN KEY (linked_transaction_id) REFERENCES transactions(transaction_id) ON DELETE SET NULL,
    CONSTRAINT valid_transaction_type CHECK (transaction_type IN ('debit', 'credit', 'withdrawal', 'deposit', 'transfer')),
    CONSTRAINT valid_source_type CHECK (source_type IN ('statement', 'receipt', 'manual', 'cash', NULL))
);

-- ============================================================================
-- UPLOADED STATEMENTS
-- ============================================================================
-- Tracks PDF statements that have been uploaded and processed
CREATE TABLE uploaded_statements (
    statement_id INTEGER PRIMARY KEY,
    account_id INTEGER NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    upload_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    statement_period_start DATE,
    statement_period_end DATE,
    total_transactions INTEGER DEFAULT 0,
    status VARCHAR(20) DEFAULT 'processed',  -- 'pending', 'processed', 'error'
    error_message TEXT,
    FOREIGN KEY (account_id) REFERENCES accounts(account_id) ON DELETE CASCADE
);

-- ============================================================================
-- RECEIPTS
-- ============================================================================
-- Tracks scanned receipts processed via OCR
CREATE TABLE receipts (
    receipt_id INTEGER PRIMARY KEY,
    transaction_id INTEGER,
    image_path VARCHAR(500),  -- Path to stored receipt image
    ocr_raw_text TEXT,  -- Raw OCR output for reference
    scan_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    confidence_score DECIMAL(5, 2),  -- OCR confidence (0-100)
    FOREIGN KEY (transaction_id) REFERENCES transactions(transaction_id) ON DELETE CASCADE
);

-- ============================================================================
-- SAVINGS GOALS
-- ============================================================================
-- User-defined savings goals with progress tracking
CREATE TABLE savings_goals (
    goal_id INTEGER PRIMARY KEY,
    profile_id INTEGER NOT NULL,
    goal_name VARCHAR(100) NOT NULL,
    target_amount DECIMAL(15, 2) NOT NULL,
    current_amount DECIMAL(15, 2) DEFAULT 0.00,
    deadline DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (profile_id) REFERENCES profiles(profile_id) ON DELETE CASCADE,
    CONSTRAINT positive_target CHECK (target_amount > 0)
);

-- ============================================================================
-- BUDGET LIMITS
-- ============================================================================
-- Monthly budget limits by category for spending tracking
CREATE TABLE budget_limits (
    budget_id INTEGER PRIMARY KEY,
    profile_id INTEGER NOT NULL,
    category_id INTEGER NOT NULL,
    month_year VARCHAR(7) NOT NULL,  -- Format: 'YYYY-MM'
    limit_amount DECIMAL(15, 2) NOT NULL,
    current_spending DECIMAL(15, 2) DEFAULT 0.00,
    FOREIGN KEY (profile_id) REFERENCES profiles(profile_id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE CASCADE,
    CONSTRAINT unique_budget_period UNIQUE (profile_id, category_id, month_year),
    CONSTRAINT positive_limit CHECK (limit_amount > 0)
);

-- ============================================================================
-- USEFUL VIEWS
-- ============================================================================

-- View: Account Summary with Transaction Counts
CREATE VIEW account_summary AS
SELECT 
    a.account_id,
    a.profile_id,
    a.account_name,
    a.account_type,
    a.current_balance,
    COUNT(t.transaction_id) as total_transactions,
    COALESCE(SUM(CASE WHEN t.transaction_type IN ('credit', 'deposit') THEN t.amount ELSE 0 END), 0) as total_income,
    COALESCE(SUM(CASE WHEN t.transaction_type IN ('debit', 'withdrawal') THEN t.amount ELSE 0 END), 0) as total_expenses
FROM accounts a
LEFT JOIN transactions t ON a.account_id = t.account_id
WHERE a.is_active = TRUE
GROUP BY a.account_id, a.profile_id, a.account_name, a.account_type, a.current_balance;

-- View: Monthly Spending by Category
CREATE VIEW monthly_category_spending AS
SELECT 
    t.account_id,
    a.profile_id,
    c.category_name,
    STRFTIME(t.transaction_date, '%Y-%m') as month_year,
    SUM(t.amount) as total_spent,
    COUNT(t.transaction_id) as transaction_count
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id
LEFT JOIN categories c ON t.category_id = c.category_id
WHERE t.transaction_type IN ('debit', 'withdrawal') 
  AND t.is_inter_account = FALSE
GROUP BY t.account_id, a.profile_id, c.category_name, month_year;

-- ============================================================================
-- INDEXES FOR PERFORMANCE
-- ============================================================================

-- Index for transaction queries by account and date
CREATE INDEX idx_transactions_account_date ON transactions(account_id, transaction_date DESC);

-- Index for filtering transactions by category
CREATE INDEX idx_transactions_category ON transactions(category_id);

-- Index for profile-specific account lookups
CREATE INDEX idx_accounts_profile ON accounts(profile_id, is_active);

-- Index for monthly budget queries
CREATE INDEX idx_budget_profile_month ON budget_limits(profile_id, month_year);

-- Index for inter-account transaction queries
CREATE INDEX idx_transactions_inter_account ON transactions(is_inter_account, linked_transaction_id);

-- ============================================================================
-- SAMPLE SYSTEM CATEGORIES (Insert on initialization)
-- ============================================================================

-- Uncomment to insert default categories:
/*
INSERT INTO categories (category_id, profile_id, category_name, category_type, is_system_category) VALUES
(1, NULL, 'Food & Dining', 'expense', TRUE),
(2, NULL, 'Entertainment', 'expense', TRUE),
(3, NULL, 'Transportation', 'expense', TRUE),
(4, NULL, 'Shopping', 'expense', TRUE),
(5, NULL, 'Bills & Utilities', 'expense', TRUE),
(6, NULL, 'Healthcare', 'expense', TRUE),
(7, NULL, 'Education', 'expense', TRUE),
(8, NULL, 'Salary', 'income', TRUE),
(9, NULL, 'Other Income', 'income', TRUE),
(10, NULL, 'Transfer', 'transfer', TRUE);
*/