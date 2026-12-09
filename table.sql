PRAGMA foreign_keys = OFF;

DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS fees;
DROP TABLE IF EXISTS deposits;
DROP TABLE IF EXISTS loan_payments;
DROP TABLE IF EXISTS loans;
DROP TABLE IF EXISTS transfers;
DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS cards;
DROP TABLE IF EXISTS accounts;
DROP TABLE IF EXISTS clients;
DROP TABLE IF EXISTS deposit_types;
DROP TABLE IF EXISTS transaction_types;
DROP TABLE IF EXISTS account_types;
DROP TABLE IF EXISTS currencies;
DROP TABLE IF EXISTS branches;

PRAGMA foreign_keys = ON;

-- =====================================
-- 1. CREATE TABLES
-- =====================================

CREATE TABLE branches (
    branch_id INTEGER PRIMARY KEY,
    branch_name TEXT NOT NULL,
    city TEXT NOT NULL
);

CREATE TABLE currencies (
    currency_id INTEGER PRIMARY KEY,
    currency_code TEXT NOT NULL UNIQUE,
    currency_name TEXT NOT NULL,
    exchange_rate REAL NOT NULL
);

CREATE TABLE account_types (
    account_type_id INTEGER PRIMARY KEY,
    type_name TEXT NOT NULL
);

CREATE TABLE transaction_types (
    transaction_type_id INTEGER PRIMARY KEY,
    type_name TEXT NOT NULL
);

CREATE TABLE deposit_types (
    deposit_type_id INTEGER PRIMARY KEY,
    type_name TEXT NOT NULL,
    annual_rate REAL NOT NULL
);

CREATE TABLE clients (
    client_id INTEGER PRIMARY KEY,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    phone TEXT,
    email TEXT,
    branch_id INTEGER,
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);

CREATE TABLE accounts (
    account_id INTEGER PRIMARY KEY,
    account_number TEXT NOT NULL UNIQUE,
    client_id INTEGER NOT NULL,
    branch_id INTEGER NOT NULL,
    account_type_id INTEGER NOT NULL,
    currency_id INTEGER NOT NULL,
    balance REAL NOT NULL DEFAULT 0,
    open_date TEXT,
    account_status TEXT DEFAULT 'Active',
    FOREIGN KEY (client_id) REFERENCES clients(client_id),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id),
    FOREIGN KEY (account_type_id) REFERENCES account_types(account_type_id),
    FOREIGN KEY (currency_id) REFERENCES currencies(currency_id)
);

CREATE TABLE cards (
    card_id INTEGER PRIMARY KEY,
    account_id INTEGER NOT NULL,
    card_number TEXT NOT NULL UNIQUE,
    card_type TEXT NOT NULL,
    expiry_date TEXT,
    card_status TEXT DEFAULT 'Active',
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);

CREATE TABLE transactions (
    transaction_id INTEGER PRIMARY KEY,
    account_id INTEGER NOT NULL,
    transaction_type_id INTEGER NOT NULL,
    amount REAL NOT NULL,
    transaction_date TEXT NOT NULL,
    transaction_status TEXT DEFAULT 'Completed',
    description TEXT,
    FOREIGN KEY (account_id) REFERENCES accounts(account_id),
    FOREIGN KEY (transaction_type_id)
        REFERENCES transaction_types(transaction_type_id)
);

CREATE TABLE transfers (
    transfer_id INTEGER PRIMARY KEY,
    from_account_id INTEGER NOT NULL,
    to_account_id INTEGER NOT NULL,
    amount REAL NOT NULL,
    transfer_date TEXT NOT NULL,
    transfer_status TEXT DEFAULT 'Completed',
    FOREIGN KEY (from_account_id) REFERENCES accounts(account_id),
    FOREIGN KEY (to_account_id) REFERENCES accounts(account_id)
);

CREATE TABLE loans (
    loan_id INTEGER PRIMARY KEY,
    client_id INTEGER NOT NULL,
    loan_amount REAL NOT NULL,
    interest_rate REAL NOT NULL,
    issue_date TEXT NOT NULL,
    due_date TEXT NOT NULL,
    loan_status TEXT DEFAULT 'Active',
    FOREIGN KEY (client_id) REFERENCES clients(client_id)
);

CREATE TABLE loan_payments (
    payment_id INTEGER PRIMARY KEY,
    loan_id INTEGER NOT NULL,
    payment_amount REAL NOT NULL,
    payment_date TEXT NOT NULL,
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
);

CREATE TABLE deposits (
    deposit_id INTEGER PRIMARY KEY,
    client_id INTEGER NOT NULL,
    deposit_type_id INTEGER NOT NULL,
    principal_amount REAL NOT NULL,
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    deposit_status TEXT DEFAULT 'Active',
    FOREIGN KEY (client_id) REFERENCES clients(client_id),
    FOREIGN KEY (deposit_type_id)
        REFERENCES deposit_types(deposit_type_id)
);

CREATE TABLE fees (
    fee_id INTEGER PRIMARY KEY,
    fee_name TEXT NOT NULL,
    fee_amount REAL NOT NULL
);

CREATE TABLE payments (
    payment_id INTEGER PRIMARY KEY,
    client_id INTEGER NOT NULL,
    fee_id INTEGER NOT NULL,
    payment_amount REAL NOT NULL,
    payment_date TEXT NOT NULL,
    payment_status TEXT DEFAULT 'Completed',
    FOREIGN KEY (client_id) REFERENCES clients(client_id),
    FOREIGN KEY (fee_id) REFERENCES fees(fee_id)
);

-- =====================================
-- 2. INSERT DATA
-- =====================================

INSERT INTO branches VALUES
(1, 'Almaty Central Branch', 'Almaty'),
(2, 'Astana Branch', 'Astana'),
(3, 'Shymkent Branch', 'Shymkent');

INSERT INTO currencies VALUES
(1, 'KZT', 'Kazakhstani Tenge', 1),
(2, 'USD', 'US Dollar', 500),
(3, 'EUR', 'Euro', 540);

INSERT INTO account_types VALUES
(1, 'Current'),
(2, 'Savings'),
(3, 'Card');

INSERT INTO transaction_types VALUES
(1, 'Deposit'),
(2, 'Withdrawal'),
(3, 'Transfer'),
(4, 'Purchase');

INSERT INTO deposit_types VALUES
(1, 'Standard Deposit', 10),
(2, 'Savings Deposit', 12.5),
(3, 'Flexible Deposit', 8);

INSERT INTO clients VALUES
(1, 'Nurzhan', 'Zhorukbay', '+77010000001', 'nurzhan@mail.com', 1),
(2, 'Aidana', 'Serik', '+77010000002', 'aidana@mail.com', 2),
(3, 'Ali', 'Murat', '+77010000003', 'ali@mail.com', 1),
(4, 'Dana', 'Ermek', '+77010000004', 'dana@mail.com', 3),
(5, 'Arman', 'Kasym', '+77010000005', 'arman@mail.com', 2);

INSERT INTO accounts VALUES
(1, 'KZ001', 1, 1, 1, 1, 850000, '2025-01-01', 'Active'),
(2, 'KZ002', 1, 1, 2, 1, 1200000, '2025-01-05', 'Active'),
(3, 'KZ003', 2, 2, 1, 1, 430000, '2025-02-01', 'Active'),
(4, 'KZ004', 3, 1, 3, 1, 250000, '2025-02-10', 'Active'),
(5, 'KZ005', 4, 3, 1, 1, 670000, '2025-03-01', 'Active'),
(6, 'KZ006', 5, 2, 2, 1, 1500000, '2025-03-10', 'Active');

INSERT INTO cards VALUES
(1, 1, '4000000000000001', 'Visa', '2028-01-01', 'Active'),
(2, 3, '5000000000000002', 'Mastercard', '2028-02-01', 'Active'),
(3, 4, '4000000000000003', 'Visa', '2028-03-01', 'Active'),
(4, 5, '5000000000000004', 'Mastercard', '2028-04-01', 'Active');

INSERT INTO transactions VALUES
(1, 1, 1, 300000, '2026-01-05', 'Completed', 'Cash deposit'),
(2, 1, 4, 50000, '2026-01-06', 'Completed', 'Shop purchase'),
(3, 2, 1, 200000, '2026-01-07', 'Completed', 'Cash deposit'),
(4, 3, 2, 70000, '2026-01-08', 'Completed', 'Cash withdrawal'),
(5, 4, 4, 25000, '2026-01-09', 'Completed', 'Card purchase'),
(6, 5, 1, 400000, '2026-01-10', 'Completed', 'Cash deposit'),
(7, 6, 2, 100000, '2026-01-11', 'Pending', 'Cash withdrawal'),
(8, 3, 4, 15000, '2026-01-12', 'Completed', 'Online purchase');

INSERT INTO transfers VALUES
(1, 1, 3, 50000, '2026-01-13', 'Completed'),
(2, 2, 6, 100000, '2026-01-14', 'Completed'),
(3, 5, 1, 75000, '2026-01-15', 'Pending');

INSERT INTO loans VALUES
(1, 1, 2000000, 18.5, '2025-01-01', '2027-01-01', 'Active'),
(2, 2, 1500000, 16, '2024-01-01', '2025-12-01', 'Overdue'),
(3, 3, 800000, 20, '2025-06-01', '2026-06-01', 'Active'),
(4, 5, 3000000, 15.5, '2023-01-01', '2025-01-01', 'Overdue');

INSERT INTO loan_payments VALUES
(1, 1, 200000, '2025-06-01'),
(2, 1, 200000, '2025-12-01'),
(3, 2, 100000, '2025-05-01'),
(4, 3, 150000, '2025-12-01'),
(5, 4, 250000, '2024-06-01');

INSERT INTO deposits VALUES
(1, 1, 2, 1000000, '2025-01-01', '2027-01-01', 'Active'),
(2, 2, 1, 300000, '2025-02-01', '2027-02-01', 'Active'),
(3, 5, 2, 1200000, '2025-03-01', '2027-03-01', 'Active');

INSERT INTO fees VALUES
(1, 'Card Service', 3000),
(2, 'Transfer Fee', 500),
(3, 'Account Service', 1000);

INSERT INTO payments VALUES
(1, 1, 1, 3000, '2026-01-05', 'Completed'),
(2, 2, 2, 500, '2026-01-06', 'Completed'),
(3, 3, 3, 1000, '2026-01-07', 'Completed'),
(4, 5, 1, 3000, '2026-01-08', 'Completed');