-- TASK 1: Branch average balance
SELECT
    b.branch_name,
    COUNT(a.account_id) AS account_count,
    ROUND(AVG(a.balance), 2) AS average_balance,
    SUM(a.balance) AS total_balance
FROM branches b
LEFT JOIN accounts a ON b.branch_id = a.branch_id
GROUP BY b.branch_id, b.branch_name
ORDER BY average_balance DESC;

-- TASK 2: Overdue loans
SELECT
    c.first_name,
    c.last_name,
    l.loan_amount,
    l.due_date,
    l.loan_status
FROM loans l
JOIN clients c ON l.client_id = c.client_id
WHERE l.due_date < date('now')
  AND l.loan_status <> 'Paid'
ORDER BY l.due_date;

-- TASK 3: Transactions by branch
SELECT
    b.branch_name,
    COUNT(t.transaction_id) AS transaction_count,
    COALESCE(SUM(t.amount), 0) AS total_amount,
    ROUND(COALESCE(AVG(t.amount), 0), 2) AS average_amount
FROM branches b
LEFT JOIN accounts a ON b.branch_id = a.branch_id
LEFT JOIN transactions t
    ON a.account_id = t.account_id
   AND t.transaction_status = 'Completed'
GROUP BY b.branch_id, b.branch_name
ORDER BY total_amount DESC;

-- TASK 4: Most active branches
SELECT
    b.branch_name,
    COUNT(t.transaction_id) AS transaction_count
FROM branches b
JOIN accounts a ON b.branch_id = a.branch_id
JOIN transactions t ON a.account_id = t.account_id
WHERE t.transaction_status = 'Completed'
GROUP BY b.branch_id, b.branch_name
ORDER BY transaction_count DESC;

-- TASK 5: Client account balances
SELECT
    c.first_name,
    c.last_name,
    COUNT(a.account_id) AS account_count,
    COALESCE(SUM(a.balance), 0) AS total_balance
FROM clients c
LEFT JOIN accounts a ON c.client_id = a.client_id
GROUP BY c.client_id, c.first_name, c.last_name
ORDER BY total_balance DESC;

-- TASK 6: Loan remaining amount
SELECT
    l.loan_id,
    c.first_name,
    c.last_name,
    l.loan_amount,
    COALESCE(SUM(lp.payment_amount), 0) AS paid_amount,
    MAX(
        l.loan_amount - COALESCE(SUM(lp.payment_amount), 0),
        0
    ) AS remaining_amount
FROM loans l
JOIN clients c ON l.client_id = c.client_id
LEFT JOIN loan_payments lp ON l.loan_id = lp.loan_id
GROUP BY l.loan_id, c.first_name, c.last_name, l.loan_amount
ORDER BY remaining_amount DESC;

-- TASK 7: Transaction type statistics
SELECT
    tt.type_name,
    COUNT(t.transaction_id) AS transaction_count,
    COALESCE(SUM(t.amount), 0) AS total_amount,
    ROUND(COALESCE(AVG(t.amount), 0), 2) AS average_amount
FROM transaction_types tt
LEFT JOIN transactions t
    ON tt.transaction_type_id = t.transaction_type_id
GROUP BY tt.transaction_type_id, tt.type_name
ORDER BY total_amount DESC;

-- TASK 8: Active deposits and annual interest
SELECT
    c.first_name,
    c.last_name,
    d.principal_amount,
    dt.type_name,
    dt.annual_rate,
    ROUND(d.principal_amount * dt.annual_rate / 100, 2)
        AS annual_interest
FROM deposits d
JOIN clients c ON d.client_id = c.client_id
JOIN deposit_types dt ON d.deposit_type_id = dt.deposit_type_id
WHERE d.deposit_status = 'Active'
ORDER BY annual_interest DESC;

-- TASK 9: Client count by branch
SELECT
    b.branch_name,
    COUNT(c.client_id) AS client_count
FROM branches b
LEFT JOIN clients c ON b.branch_id = c.branch_id
GROUP BY b.branch_id, b.branch_name
ORDER BY client_count DESC;

-- TASK 10: Fee payment statistics
SELECT
    f.fee_name,
    COUNT(p.payment_id) AS payment_count,
    COALESCE(SUM(p.payment_amount), 0) AS total_collected
FROM fees f
LEFT JOIN payments p ON f.fee_id = p.fee_id
GROUP BY f.fee_id, f.fee_name
ORDER BY total_collected DESC;

-- TASK 11: Transaction history
SELECT
    c.first_name,
    c.last_name,
    a.account_number,
    tt.type_name,
    t.amount,
    t.transaction_date,
    t.transaction_status
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id
JOIN clients c ON a.client_id = c.client_id
JOIN transaction_types tt
    ON t.transaction_type_id = tt.transaction_type_id
ORDER BY t.transaction_date DESC;

-- =====================================
-- 4. CHECK ALL TABLES
-- =====================================

SELECT 'branches' AS table_name, COUNT(*) AS total_rows FROM branches
UNION ALL
SELECT 'clients', COUNT(*) FROM clients
UNION ALL
SELECT 'accounts', COUNT(*) FROM accounts
UNION ALL
SELECT 'cards', COUNT(*) FROM cards
UNION ALL
SELECT 'transactions', COUNT(*) FROM transactions
UNION ALL
SELECT 'transfers', COUNT(*) FROM transfers
UNION ALL
SELECT 'loans', COUNT(*) FROM loans
UNION ALL
SELECT 'loan_payments', COUNT(*) FROM loan_payments
UNION ALL
SELECT 'deposits', COUNT(*) FROM deposits
UNION ALL
SELECT 'fees', COUNT(*) FROM fees
UNION ALL
SELECT 'payments', COUNT(*) FROM payments;