CREATE DATABASE BankManagement;

USE BankManagement;

CREATE TABLE Customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50),
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(15) UNIQUE,
    address VARCHAR(200),
    city VARCHAR(50),
    date_of_birth DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO Customers
(first_name, last_name, email, phone, address, city, date_of_birth)
VALUES
('Prince', 'Namdev', 'prince@gmail.com', '9876543210', 'MP Nagar', 'Bhopal', '2006-01-30'),

('Rahul', 'Sharma', 'rahul@gmail.com', '9876543211', 'Arera Colony', 'Bhopal', '2003-05-15'),

('Amit', 'Verma', 'amit@gmail.com', '9876543212', 'Civil Lines', 'Rewa', '2002-08-20'),

('Rohit', 'Patel', 'rohit@gmail.com', '9876543213', 'Indore Road', 'Indore', '2001-11-10'),

('Neha', 'Singh', 'neha@gmail.com', '9876543214', 'Vijay Nagar', 'Indore', '2004-03-25');

SELECT * FROM Customers;

CREATE TABLE Branches (
    branch_id INT PRIMARY KEY AUTO_INCREMENT,
    branch_name VARCHAR(100) NOT NULL,
    city VARCHAR(50),
    IFSC_code VARCHAR(20) UNIQUE NOT NULL
);

INSERT INTO Branches (branch_name, city, IFSC_code)
VALUES
('SBI Bhopal', 'Bhopal', 'SBIN0001001'),
('SBI Rewa', 'Rewa', 'SBIN0001002'),
('SBI Indore', 'Indore', 'SBIN0001003');

CREATE TABLE Accounts (
    account_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    account_number VARCHAR(20) UNIQUE NOT NULL,
    account_type ENUM('Savings', 'Current') NOT NULL,
    balance DECIMAL(12,2) DEFAULT 0.00,
    status ENUM('Active', 'Inactive', 'Blocked') DEFAULT 'Active',
    opening_date DATE,
    
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
    FOREIGN KEY (branch_id) REFERENCES Branches(branch_id),
    
    CHECK (balance >= 0)
);

INSERT INTO Accounts
(customer_id, branch_id, account_number, account_type, balance, opening_date)
VALUES
(1, 1, '10010001', 'Savings', 25000, '2026-01-01'),
(2, 1, '10010002', 'Savings', 15000, '2026-01-05'),
(3, 2, '10020001', 'Current', 50000, '2026-02-01'),
(4, 3, '10030001', 'Savings', 30000, '2026-02-10'),
(5, 3, '10030002', 'Savings', 40000, '2026-02-15');

SELECT * FROM Accounts;

CREATE TABLE Employees (
    employee_id INT PRIMARY KEY AUTO_INCREMENT,
    employee_name VARCHAR(100) NOT NULL,
    designation VARCHAR(50),
    salary DECIMAL(10,2),
    branch_id INT,
    
    FOREIGN KEY (branch_id) REFERENCES Branches(branch_id)
);

INSERT INTO Employees
(employee_name, designation, salary, branch_id)
VALUES
('Amit Kumar', 'Manager', 60000, 1),
('Ravi Singh', 'Cashier', 30000, 1),
('Ankit Sharma', 'Manager', 65000, 2),
('Priya Verma', 'Cashier', 32000, 3);

CREATE TABLE Transactions (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    account_id INT NOT NULL,
    transaction_type ENUM('Deposit', 'Withdrawal', 'Transfer') NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    description VARCHAR(200),
    
    FOREIGN KEY (account_id) REFERENCES Accounts(account_id),
    
    CHECK (amount > 0)
);

UPDATE Accounts
SET balance = balance + 5000
WHERE account_id = 1;

INSERT INTO Transactions
(account_id, transaction_type, amount, description)
VALUES
(1, 'Deposit', 5000, 'Cash Deposit');

SELECT account_number, balance
FROM Accounts
WHERE account_id = 1;

UPDATE Accounts
SET balance = balance - 2000
WHERE account_id = 1
AND balance >= 2000;

INSERT INTO Transactions
(account_id, transaction_type, amount, description)
VALUES
(1, 'Withdrawal', 2000, 'ATM Withdrawal');

SELECT * FROM Customers;

SELECT * FROM Customers
WHERE city = 'Bhopal';

SELECT * FROM Customers
WHERE first_name LIKE 'P%';

SELECT * FROM Accounts
WHERE balance > 20000;

SELECT SUM(balance) AS Total_Bank_Balance
FROM Accounts;

SELECT AVG(balance) AS Average_Balance
FROM Accounts;

SELECT MAX(balance) AS Highest_Balance
FROM Accounts;

SELECT MIN(balance) AS Lowest_Balance
FROM Accounts;

SELECT COUNT(*) AS Total_Customers
FROM Customers;

SELECT city, COUNT(*) AS Total_Customers
FROM Customers
GROUP BY city;

SELECT
    Customers.customer_id,
    Customers.first_name,
    Customers.last_name,
    Accounts.account_number,
    Accounts.account_type,
    Accounts.balance
FROM Customers
INNER JOIN Accounts
ON Customers.customer_id = Accounts.customer_id;

SELECT
    Accounts.account_number,
    Accounts.balance,
    Branches.branch_name,
    Branches.city
FROM Accounts
INNER JOIN Branches
ON Accounts.branch_id = Branches.branch_id;

SELECT
    C.first_name,
    C.last_name,
    A.account_number,
    A.account_type,
    A.balance,
    B.branch_name
FROM Customers C
INNER JOIN Accounts A
ON C.customer_id = A.customer_id
INNER JOIN Branches B
ON A.branch_id = B.branch_id;

CREATE VIEW Customer_Account_Details AS
SELECT
    C.customer_id,
    C.first_name,
    C.last_name,
    A.account_number,
    A.account_type,
    A.balance
FROM Customers C
INNER JOIN Accounts A
ON C.customer_id = A.customer_id;

SELECT * FROM Customer_Account_Details;

DELIMITER //

CREATE PROCEDURE DepositMoney(
    IN acc_id INT,
    IN deposit_amount DECIMAL(12,2)
)
BEGIN

    UPDATE Accounts
    SET balance = balance + deposit_amount
    WHERE account_id = acc_id
    AND status = 'Active';

    INSERT INTO Transactions
    (account_id, transaction_type, amount, description)
    VALUES
    (acc_id, 'Deposit', deposit_amount, 'Money Deposited');

END //

DELIMITER ;

CALL DepositMoney(1, 5000);

CREATE TABLE Transaction_Log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    transaction_id INT,
    message VARCHAR(200),
    log_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //




CREATE TRIGGER After_Transaction_Insert
AFTER INSERT ON Transactions
FOR EACH ROW
BEGIN

    INSERT INTO Transaction_Log
    (transaction_id, message)
    VALUES
    (NEW.transaction_id, 'New Transaction Created');

END //

DELIMITER ;

INSERT INTO Transactions
(account_id, transaction_type, amount, description)
VALUES
(1, 'Deposit', 1000, 'Test Deposit');

SELECT * FROM Transaction_Log;

DELIMITER //

CREATE PROCEDURE ShowAllAccounts()
BEGIN

    DECLARE done INT DEFAULT 0;
    DECLARE acc_num VARCHAR(20);
    DECLARE acc_balance DECIMAL(12,2);

    DECLARE account_cursor CURSOR FOR
    SELECT account_number, balance FROM Accounts;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
    SET done = 1;

    OPEN account_cursor;

    read_loop: LOOP

        FETCH account_cursor
        INTO acc_num, acc_balance;

        IF done = 1 THEN
            LEAVE read_loop;
        END IF;

        SELECT acc_num, acc_balance;

    END LOOP;

    CLOSE account_cursor;

END //

DELIMITER ;

CALL ShowAllAccounts();

