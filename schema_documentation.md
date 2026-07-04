# Personal Finance Manager - Database Schema Documentation
## CS4470 Capstone Project - Fall 2025

---

## Table of Contents
1. [Tables](#tables)
2. [Views](#views)
3. [Indexes](#indexes)
4. [Design Rationale](#design-rationale)

---

## TABLES

### 1. PROFILES TABLE
**Purpose:** Stores user profile information for authentication and profile management

| Attribute | Type | Description |
|-----------|------|-------------|
| `profile_id` | INTEGER (PK) | Unique identifier for each user profile. Auto-increments when new profiles are created. |
| `username` | VARCHAR(50) | User's chosen username for login. Must be unique across all profiles and at least 3 characters long. Used for authentication. |
| `password_hash` | VARCHAR(255) | Encrypted password stored using a hashing algorithm (e.g., bcrypt). **Never stores plain text passwords** for security. The hash allows verification without storing the actual password. |
| `created_at` | TIMESTAMP | Timestamp when the profile was first created. Auto-populated by the database. Used for tracking account age. |
| `last_login` | TIMESTAMP | Timestamp of the user's most recent login. Updated each time the user successfully authenticates. Can be used to identify inactive accounts. |

**Constraints:**
- `username_min_length`: Ensures username is at least 3 characters long
- `UNIQUE` on username: Prevents duplicate usernames

---

### 2. ACCOUNTS TABLE
**Purpose:** Stores bank accounts and cash accounts for each profile

| Attribute | Type | Description |
|-----------|------|-------------|
| `account_id` | INTEGER (PK) | Unique identifier for each account. Auto-increments when new accounts are added. |
| `profile_id` | INTEGER (FK) | Links this account to a specific user profile. When a profile is deleted, all associated accounts are automatically deleted (CASCADE). |
| `account_name` | VARCHAR(100) | User-friendly name for the account (e.g., "TD Chequing", "RBC Visa", "My Wallet"). Must be unique within a profile. |
| `account_type` | VARCHAR(20) | Type of account - must be 'debit', 'credit', or 'cash'. Determines which features are available (e.g., debit/credit support statement imports, cash requires manual entry). |
| `account_number_last4` | VARCHAR(4) | Last 4 digits of the account number for identification. Extracted from bank statements to help match transactions to the correct account. NULL for cash accounts since they don't have account numbers. |
| `current_balance` | DECIMAL(15,2) | Running balance of the account in dollars and cents. Updated automatically as transactions are added/modified. Can store up to $999,999,999,999.99. |
| `created_at` | TIMESTAMP | Timestamp when the account was added to the app. Auto-populated. |
| `is_active` | BOOLEAN | Whether the account is currently in use. Set to FALSE if account is closed/archived but kept for historical data. Inactive accounts don't show in main views. |

**Constraints:**
- `valid_account_type`: Ensures account_type is 'debit', 'credit', or 'cash'
- `unique_account_per_profile`: Prevents duplicate account names within the same profile
- `CASCADE DELETE`: When profile deleted, all accounts deleted

**Why this design?**
- Supports the three account types required in section 3.1.4
- `account_number_last4` helps with automatic account detection during statement import
- `is_active` allows soft deletion - keeping history while hiding closed accounts

---

### 3. CATEGORIES TABLE
**Purpose:** Stores transaction categories for classification (both system-wide defaults and user-custom)

| Attribute | Type | Description |
|-----------|------|-------------|
| `category_id` | INTEGER (PK) | Unique identifier for each category. Auto-increments. |
| `profile_id` | INTEGER (FK, nullable) | Links to user profile for custom categories. **NULL means this is a system-wide category** available to all users (like "Food", "Transportation"). Non-NULL means this is a custom category created by a specific user. |
| `category_name` | VARCHAR(50) | Display name of the category (e.g., "Food & Dining", "Groceries", "My Custom Category"). Must be unique within a profile (or globally for system categories). |
| `category_type` | VARCHAR(20) | Whether this category is for 'expense' (spending), 'income' (money received), or 'transfer' (inter-account movements). Helps with reporting and budget calculations. Defaults to 'expense'. |

**Constraints:**
- `unique_category`: Prevents duplicate category names within the same profile
- `CASCADE DELETE`: Custom categories deleted when profile deleted

**Why this design?**
- Supports requirement 3.1.8 for transaction classification
- System categories ensure everyone has basic categories like "Food"
- User categories allow personalization (e.g., "Dog Expenses", "Gym Membership")

---

### 4. TRANSACTIONS TABLE
**Purpose:** Core transaction table storing all financial transactions

| Attribute | Type | Description |
|-----------|------|-------------|
| `transaction_id` | INTEGER (PK) | Unique identifier for each transaction. Auto-increments. |
| `account_id` | INTEGER (FK) | Links this transaction to a specific account. When account is deleted, all transactions are deleted (CASCADE). |
| `transaction_date` | DATE | The date when the transaction **actually occurred** (not when it was entered into the app). Used for filtering, sorting, and monthly reports. Format: YYYY-MM-DD. |
| `transaction_name` | VARCHAR(200) | Description or merchant name (e.g., "Starbucks", "Salary Deposit", "ATM Withdrawal"). Extracted from statements/receipts or entered manually. |
| `amount` | DECIMAL(15,2) | Dollar amount of the transaction. **Always positive** - the direction is indicated by `transaction_type`. Can store up to $999,999,999,999.99 with 2 decimal places for cents. |
| `transaction_type` | VARCHAR(20) | Direction/nature of money movement: 'debit' (money out/spending), 'credit' (money in/income/refunds), 'withdrawal' (taking cash out), 'deposit' (putting cash in), 'transfer' (moving between accounts). |
| `category_id` | INTEGER (FK, nullable) | Links to category for classification (e.g., "Food", "Entertainment"). NULL if uncategorized. If category is deleted, this becomes NULL (SET NULL). |
| `description` | TEXT | Additional notes or details about the transaction (optional). User can add context beyond the transaction name (e.g., "Lunch with Sarah" or "Quarterly bonus"). |
| `source_type` | VARCHAR(20, nullable) | How this transaction was entered: 'statement' (imported from PDF), 'receipt' (scanned via OCR), 'manual' (user typed it), 'cash' (cash transaction entry). NULL for older transactions before this was tracked. |
| `is_inter_account` | BOOLEAN | TRUE if this transaction involves two accounts in the same profile (e.g., credit card payment, cash withdrawal, transfers). **These are excluded from spending reports** to avoid double-counting. See requirement 3.1.10. |
| `linked_transaction_id` | INTEGER (FK, nullable) | Points to the matching transaction in another account. For example, a $50 withdrawal from debit links to a $50 deposit in cash account. NULL if this is not part of an inter-account pair. |
| `created_at` | TIMESTAMP | Timestamp when this transaction was first entered into the app. Auto-populated. |
| `updated_at` | TIMESTAMP | Timestamp of last modification. Updated when transaction is edited. |

**Constraints:**
- `valid_transaction_type`: Must be 'debit', 'credit', 'withdrawal', 'deposit', or 'transfer'
- `valid_source_type`: Must be 'statement', 'receipt', 'manual', 'cash', or NULL
- `CASCADE DELETE`: Transactions deleted when account deleted
- `SET NULL`: Category removed if category deleted

**Why this design?**
- `is_inter_account` + `linked_transaction_id` implement requirement 3.1.10 for tracking transfers
- Separate `transaction_date` vs `created_at` allows backdating transactions
- `source_type` helps with auditing and understanding data quality
- Positive `amount` + `transaction_type` is clearer than signed numbers

---

### 5. UPLOADED_STATEMENTS TABLE
**Purpose:** Tracks PDF statements that have been uploaded and processed

| Attribute | Type | Description |
|-----------|------|-------------|
| `statement_id` | INTEGER (PK) | Unique identifier for each uploaded statement. Auto-increments. |
| `account_id` | INTEGER (FK) | Links statement to the account it belongs to. One account can have multiple statements over time (monthly statements). |
| `file_name` | VARCHAR(255) | Original name of the uploaded PDF file (e.g., "statement_nov_2025.pdf"). Helps users identify which statement was uploaded. |
| `upload_date` | TIMESTAMP | Timestamp when the statement was uploaded to the app. Auto-populated. |
| `statement_period_start` | DATE | First date covered by this statement (e.g., Nov 1, 2025). Extracted from PDF or entered by user. |
| `statement_period_end` | DATE | Last date covered by this statement (e.g., Nov 30, 2025). Used to prevent duplicate imports and track coverage. |
| `total_transactions` | INTEGER | Count of transactions that were imported from this statement. Useful for validation and auditing. |
| `status` | VARCHAR(20) | Processing status: 'pending' (uploaded but not yet processed), 'processed' (successfully parsed and imported), 'error' (processing failed - see error_message). |
| `error_message` | TEXT | Description of what went wrong if status is 'error'. NULL if processing was successful. Displayed to user so they can fix the issue (e.g., "Could not find account number in PDF"). |

**Constraints:**
- `CASCADE DELETE`: Statements deleted when account deleted

**Why this design?**
- Supports requirement 3.1.6 for e-statement extraction
- Prevents duplicate imports by tracking statement periods
- `error_message` provides actionable feedback per requirement 3.2.12
- Audit trail for troubleshooting and data validation

---

### 6. RECEIPTS TABLE
**Purpose:** Tracks scanned receipts processed via OCR

| Attribute | Type | Description |
|-----------|------|-------------|
| `receipt_id` | INTEGER (PK) | Unique identifier for each scanned receipt. Auto-increments. |
| `transaction_id` | INTEGER (FK, nullable) | Links receipt to the transaction it created. One receipt creates one transaction. NULL if receipt hasn't been confirmed/imported yet (user still reviewing). |
| `image_path` | VARCHAR(500) | File path or storage location of the receipt photo on the device (e.g., "/receipts/2025/11/receipt_123.jpg"). Stored locally. Used for user reference if they want to view the original receipt. |
| `ocr_raw_text` | TEXT | Complete text extracted from the receipt by ML Kit OCR. Stored for debugging and allowing users to review what was scanned. Contains all text even if not used (dates, items, totals, tax, etc.). |
| `scan_date` | TIMESTAMP | Timestamp when the receipt was scanned. Auto-populated. |

**Constraints:**
- `CASCADE DELETE`: Receipt deleted when transaction deleted

**Why this design?**
- Supports requirement 3.1.7 for receipt OCR
- Keeping `ocr_raw_text` allows users to see what was extracted
- `confidence_score` helps identify unreliable scans
- `image_path` allows viewing original receipt for verification

---

### 7. SAVINGS_GOALS TABLE
**Purpose:** User-defined savings goals with progress tracking

| Attribute | Type | Description |
|-----------|------|-------------|
| `goal_id` | INTEGER (PK) | Unique identifier for each savings goal. Auto-increments. |
| `profile_id` | INTEGER (FK) | Links goal to the user who created it. One user can have multiple savings goals (e.g., "Emergency Fund", "Vacation", "New Laptop"). |
| `goal_name` | VARCHAR(100) | User-friendly name for the goal. Helps motivate and organize multiple goals. |
| `target_amount` | DECIMAL(15,2) | The dollar amount the user wants to save. Must be positive (enforced by constraint). Can store up to $999,999,999,999.99. |
| `current_amount` | DECIMAL(15,2) | How much has been saved toward this goal so far. Updated as user contributes money. Starts at 0.00 when goal is created. |
| `deadline` | DATE | Target date to reach the goal (optional). NULL if no specific deadline set. Used to calculate progress rate and send alerts (e.g., "You need to save $200/month to reach your goal by the deadline"). |
| `created_at` | TIMESTAMP | Timestamp when the goal was created. Auto-populated. |
| `is_active` | BOOLEAN | Whether user is still working on this goal. FALSE if goal is completed or abandoned. Allows filtering active vs. archived goals. |

**Constraints:**
- `positive_target`: Ensures target_amount > 0
- `CASCADE DELETE`: Goals deleted when profile deleted

**Why this design?**
- Mentioned in project objectives for encouraging financial responsibility
- `deadline` enables time-based alerts and progress tracking
- `is_active` allows keeping history of completed goals without cluttering active view

---

### 8. BUDGET_LIMITS TABLE
**Purpose:** Monthly budget limits by category for spending tracking

| Attribute | Type | Description |
|-----------|------|-------------|
| `budget_id` | INTEGER (PK) | Unique identifier for each budget limit. Auto-increments. |
| `profile_id` | INTEGER (FK) | Links budget to the user who set it. |
| `category_id` | INTEGER (FK) | Links budget to a specific spending category (e.g., $200/month budget for "Food & Dining"). |
| `month_year` | VARCHAR(7) | The month this budget applies to, in 'YYYY-MM' format (e.g., '2025-11' for November 2025). Allows different budgets for different months (can increase budget in December for holidays). |
| `limit_amount` | DECIMAL(15,2) | Maximum amount user wants to spend in this category this month. Must be positive. Used to trigger alerts when approaching/exceeding. |
| `current_spending` | DECIMAL(15,2) | Running total of spending in this category for this month. Updated automatically as transactions are added/modified. Compared to limit_amount to show progress (e.g., "$150 of $200 spent") and warnings (e.g., "Over budget by $25"). |

**Constraints:**
- `unique_budget_period`: Each category can only have one budget per month per user
- `positive_limit`: Ensures limit_amount > 0
- `CASCADE DELETE`: Budgets deleted when profile or category deleted

**Why this design?**
- Supports requirement 3.1.11 for over-budget warnings
- `month_year` format allows monthly budgets that can vary
- `current_spending` stored rather than calculated improves dashboard performance
- Unique constraint prevents conflicting budgets

---

## VIEWS

### 1. ACCOUNT_SUMMARY VIEW
**Purpose:** Provides a quick overview of each account's financial status for dashboard display

**Columns:**

| Column | Description |
|--------|-------------|
| `account_id` | Unique identifier from accounts table |
| `profile_id` | User who owns this account (for filtering) |
| `account_name` | Display name of the account |
| `account_type` | Type (debit/credit/cash) |
| `current_balance` | Current balance from accounts table |
| `total_transactions` | COUNT of all transactions linked to this account. Shows how actively the account is used. |
| `total_income` | SUM of all money coming IN to this account. Includes 'credit' transactions (refunds, income) and 'deposit' transactions (cash deposits). Returns 0 if no transactions found. |
| `total_expenses` | SUM of all money going OUT of this account. Includes 'debit' transactions (spending) and 'withdrawal' transactions (cash withdrawals). Returns 0 if no transactions found. |

**How it works:**
- LEFT JOIN means accounts show even if they have no transactions
- COALESCE returns 0 instead of NULL for accounts with no income/expenses
- WHERE clause filters to only active accounts
- GROUP BY aggregates per account

**Why use a view?**
- Dashboard needs this data frequently - calculating on-the-fly would be slow
- View is like a saved query - simpler code in the app
- Automatically updates when underlying data changes
- Used for requirement 3.1.2 dashboard display

---

### 2. MONTHLY_CATEGORY_SPENDING VIEW
**Purpose:** Aggregates spending by category and month for budget tracking and spending reports

**Columns:**

| Column | Description |
|--------|-------------|
| `account_id` | Which account the spending came from |
| `profile_id` | User who owns the account (for filtering user-specific data) |
| `category_name` | Name of the spending category (e.g., "Food & Dining"). NULL for uncategorized transactions. |
| `month_year` | Month of spending in 'YYYY-MM' format (e.g., '2025-11'). Extracted from transaction_date using STRFTIME. Allows grouping transactions by month. |
| `total_spent` | SUM of all spending amounts in this category for this month. Used to compare against budget limits. |
| `transaction_count` | COUNT of transactions in this category for this month. Shows spending frequency (many small purchases vs. few large ones). |

**How it works:**
- JOIN ensures we have account and category info
- WHERE filters to only spending transactions (debit/withdrawal)
- WHERE excludes inter-account transfers to avoid double-counting per requirement 3.1.10D
- STRFTIME extracts month-year from date
- GROUP BY aggregates per account, category, and month

**Why use a view?**
- Powers budget tracking and spending visualizations (requirement 3.1.11)
- Comparing to budget_limits table shows if over/under budget
- Simplifies queries for fl_chart visualizations
- Automatically recalculates when new transactions added

---

## INDEXES

### 1. idx_transactions_account_date
**Applied to:** transactions(account_id, transaction_date DESC)

**Purpose:** Speeds up queries that filter transactions by account and sort by date

**Use cases:**
- Loading transaction history for a specific account
- Generating monthly/yearly reports for an account
- Finding recent transactions (DESC means newest first)
- Dashboard "Recent Transactions" widget

**How it works:**
Without index: Database scans all transactions, filters by account, sorts by date = SLOW
With index: Database maintains a sorted structure, jumps directly to the account's transactions = FAST

**Example query that benefits:**
```sql
SELECT * FROM transactions 
WHERE account_id = 5 
ORDER BY transaction_date DESC 
LIMIT 20;
```

---

### 2. idx_transactions_category
**Applied to:** transactions(category_id)

**Purpose:** Speeds up queries that filter or group transactions by category

**Use cases:**
- Calculating total spending per category
- Filtering "Show all Food transactions"
- Generating category-based reports and charts
- Finding uncategorized transactions (category_id IS NULL)

**How it works:**
Index creates a lookup structure where database can instantly find all transactions with a specific category_id

**Example query that benefits:**
```sql
SELECT SUM(amount) 
FROM transactions 
WHERE category_id = 3 AND transaction_type = 'debit';
```

---

### 3. idx_accounts_profile
**Applied to:** accounts(profile_id, is_active)

**Purpose:** Speeds up queries that find all accounts for a specific user

**Use cases:**
- Loading user's account list on dashboard
- Filtering only active accounts (hiding closed ones)
- Account management screens
- Any profile-specific account lookup

**How it works:**
Composite index on both columns allows efficient filtering by profile and active status together

**Example query that benefits:**
```sql
SELECT * FROM accounts 
WHERE profile_id = 10 AND is_active = TRUE;
```

---

### 4. idx_budget_profile_month
**Applied to:** budget_limits(profile_id, month_year)

**Purpose:** Speeds up queries for user's budgets in a specific month

**Use cases:**
- Loading current month's budgets for dashboard
- Checking if spending exceeds budget limits
- Monthly budget reports and alerts
- Comparing actual spending to budgeted amounts

**How it works:**
Composite index allows instant lookup of all budgets for a user in a given month (common query pattern)

**Example query that benefits:**
```sql
SELECT * FROM budget_limits 
WHERE profile_id = 10 AND month_year = '2025-11';
```

---

### 5. idx_transactions_inter_account
**Applied to:** transactions(is_inter_account, linked_transaction_id)

**Purpose:** Speeds up queries involving inter-account transfers

**Use cases:**
- Finding paired transactions (withdrawal + deposit)
- Excluding inter-account transfers from spending reports (requirement 3.1.10D)
- Validating transfer consistency (ensuring both sides exist)
- Account reconciliation

**How it works:**
Composite index allows fast filtering of inter-account transactions and finding linked pairs

**Example queries that benefit:**
```sql
-- Exclude inter-account transfers from report
SELECT * FROM transactions 
WHERE is_inter_account = FALSE;

-- Find the matching transaction
SELECT * FROM transactions 
WHERE linked_transaction_id = 123;
```

---

## DESIGN RATIONALE

### Key Design Decisions

**1. Why separate profiles and accounts?**
- Requirement 3.1.4 distinguishes "profile" (app account) from "account" (bank account)
- One user can have multiple bank accounts
- Clean separation of authentication vs financial data

**2. Why is_inter_account + linked_transaction_id?**
- Requirement 3.1.10 requires automated inter-account transaction tracking
- Credit card payments, cash withdrawals create TWO transactions
- `is_inter_account` flag allows quick exclusion from spending reports
- `linked_transaction_id` pairs the two sides of the transfer
- Example: $100 withdrawal from debit:
  - Transaction 1: debit account, -$100, is_inter_account=TRUE, linked_transaction_id=2
  - Transaction 2: cash account, +$100, is_inter_account=TRUE, linked_transaction_id=1

**3. Why store current_balance in accounts table?**
- Could calculate from transactions each time, but that's slow
- Denormalization trade-off: slight redundancy for major performance gain
- Updated via triggers or application code when transactions added

**4. Why both system and custom categories?**
- System categories ensure all users have basic structure
- Custom categories allow personalization without breaking the app
- `is_system_category` prevents users from deleting essential categories

**5. Why store OCR raw text?**
- Debugging: see what OCR extracted vs what was imported
- User verification: user can compare to actual receipt
- Reprocessing: if extraction logic improves, can reparse without rescanning

**6. Why separate uploaded_statements table?**
- Audit trail: know what was imported when
- Prevent duplicates: check statement_period before importing
- Error tracking: show user what failed and why
- Data lineage: trace transactions back to source documents

**7. Why DECIMAL instead of FLOAT for money?**
- FLOAT has rounding errors: 0.1 + 0.2 ≠ 0.3 exactly
- DECIMAL stores exact values: perfect for currency
- DECIMAL(15,2) = 15 total digits, 2 after decimal point

**8. Why views instead of complex queries?**
- Simplify application code
- Reusable across different parts of the app
- Self-documenting: view name explains what it does
- Can be optimized by database independently

**9. Why these specific indexes?**
- Based on expected query patterns from requirements
- Dashboard queries (most frequent) get priority
- Trade-off: indexes speed reads but slow writes (acceptable for this use case)
- Could add more later based on performance profiling

### Data Integrity Features

**Cascading Deletes:**
- When profile deleted → all accounts, categories, goals, budgets deleted
- When account deleted → all transactions, statements deleted
- Prevents orphaned data

**SET NULL:**
- When category deleted → transactions keep history but lose category
- When parent category deleted → subcategories become top-level
- Preserves data while allowing cleanup

**Constraints:**
- CHECK constraints enforce business rules (positive amounts, valid types)
- UNIQUE constraints prevent duplicates
- NOT NULL ensures required data is present

### Scalability Considerations

**Current design supports:**
- Thousands of transactions per account
- Dozens of accounts per user
- Years of historical data

**Potential bottlenecks:**
- Large transaction table (millions of rows)
- Mitigation: indexes, partitioning by date if needed

**Future enhancements:**
- Add `archived` flag to transactions for long-term storage
- Partition transactions table by year
- Add summary tables for historical periods