DROP TABLE IF EXISTS Branches;
CREATE TABLE Branches
(
    branch_id INT IDENTITY(1,1) PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    ifsc_code VARCHAR(11) NOT NULL UNIQUE
);

CREATE TABLE Customers
(
    customer_id INT IDENTITY(1,1) PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(15) NOT NULL,
    date_of_birth DATE,
    address VARCHAR(250),
    created_at DATETIME2 DEFAULT SYSDATETIME()
);

SELECT * FROM Customers;

CREATE TABLE Accounts
(
    account_id INT IDENTITY(1,1) PRIMARY KEY,
    account_number VARCHAR(20) NOT NULL UNIQUE,
    account_type VARCHAR(20) NOT NULL,
    balance DECIMAL(18,2) NOT NULL DEFAULT 0,
    branch_id INT NOT NULL,
    account_status VARCHAR(20) NOT NULL DEFAULT 'Active',
    created_at DATETIME2 DEFAULT SYSDATETIME(),

    CONSTRAINT FK_Accounts_Branches
    FOREIGN KEY (branch_id)
    REFERENCES Branches(branch_id),

    CONSTRAINT CK_Accounts_Type
    CHECK (account_type IN ('Savings', 'Current')),

    CONSTRAINT CK_Accounts_Balance
    CHECK (balance >= 0),

    CONSTRAINT CK_Accounts_Status
    CHECK (account_status IN ('Active', 'Inactive', 'Closed'))
);

CREATE TABLE Account_Holders
(
    customer_id INT NOT NULL,
    account_id INT NOT NULL,

    PRIMARY KEY (customer_id, account_id),

    FOREIGN KEY (customer_id)
    REFERENCES Customers(customer_id),

    FOREIGN KEY (account_id)
    REFERENCES Accounts(account_id)
);

SELECT * FROM Account_Holders;

CREATE TABLE Bank_Transactions
(
    transaction_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    from_account_id INT NULL,
    to_account_id INT NULL,
    transaction_type VARCHAR(20) NOT NULL,
    amount DECIMAL(18,2) NOT NULL,
    transaction_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    transaction_date DATETIME2 DEFAULT SYSDATETIME(),

    FOREIGN KEY (from_account_id)
    REFERENCES Accounts(account_id),

    FOREIGN KEY (to_account_id)
    REFERENCES Accounts(account_id),

    CHECK (amount > 0),

    CHECK (transaction_type IN
    ('Deposit', 'Withdrawal', 'Transfer')),

    CHECK (transaction_status IN
    ('Pending', 'Completed', 'Failed'))
);

SELECT * FROM Bank_Transactions;


SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';


INSERT INTO Branches
(branch_name, city, state, ifsc_code)

VALUES
('Mumbai Main Branch', 'Mumbai', 'Maharashtra', 'BANK0000001'),
('Bhubaneswar Branch', 'Bhubaneswar', 'Odisha', 'BANK0000002'),
('Delhi Main Branch', 'Delhi', 'Delhi', 'BANK0000003');


SELECT * FROM Branches;


INSERT INTO Customers
(first_name, last_name, email, phone, date_of_birth, address)

VALUES
('Rahul', 'Sharma', 'rahul@gmail.com', '9876543210', '1998-05-12', 'Mumbai'),
('Amit', 'Kumar', 'amit@gmail.com', '9876543211', '1997-08-15', 'Delhi'),
('Priya', 'Patel', 'priya@gmail.com', '9876543212', '1999-02-20', 'Mumbai'),
('Sneha', 'Das', 'sneha@gmail.com', '9876543213', '2000-06-10', 'Bhubaneswar'),
('Rohit', 'Singh', 'rohit@gmail.com', '9876543214', '1996-11-25', 'Delhi');

SELECT * FROM Customers;


INSERT INTO Accounts
(account_number, account_type, balance, branch_id)

VALUES
('100000000001', 'Savings', 25000.00, 1),
('100000000002', 'Savings', 50000.00, 2),
('100000000003', 'Current', 75000.00, 3),
('100000000004', 'Savings', 15000.00, 1),
('100000000005', 'Savings', 40000.00, 2);


SELECT * FROM Accounts;


INSERT INTO Account_Holders
(customer_id, account_id)

VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4),
(5, 5);

SELECT * FROM Bank_Transactions;




SELECT
    t.name AS TableName,
    SUM(p.rows) AS TotalRecords
FROM sys.tables t
INNER JOIN sys.partitions p
    ON t.object_id = p.object_id
WHERE p.index_id IN (0, 1)
GROUP BY t.name
ORDER BY t.name;


INSERT INTO Bank_Transactions
(from_account_id, to_account_id, transaction_type, amount, transaction_status)

VALUES
(NULL, 1, 'Deposit', 5000, 'Completed'),
(1, NULL, 'Withdrawal', 2000, 'Completed'),
(1, 2, 'Transfer', 3000, 'Completed');


SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE OBJECTPROPERTY(
    OBJECT_ID(CONSTRAINT_NAME),
    'IsPrimaryKey'
) = 1
ORDER BY TABLE_NAME;

SELECT
    fk.name AS ForeignKeyName,
    tp.name AS ParentTable,
    cp.name AS ParentColumn,
    tr.name AS ReferencedTable,
    cr.name AS ReferencedColumn
FROM sys.foreign_keys fk
INNER JOIN sys.foreign_key_columns fkc
    ON fk.object_id = fkc.constraint_object_id
INNER JOIN sys.tables tp
    ON fkc.parent_object_id = tp.object_id
INNER JOIN sys.columns cp
    ON fkc.parent_object_id = cp.object_id
    AND fkc.parent_column_id = cp.column_id
INNER JOIN sys.tables tr
    ON fkc.referenced_object_id = tr.object_id
INNER JOIN sys.columns cr
    ON fkc.referenced_object_id = cr.object_id
    AND fkc.referenced_column_id = cr.column_id
ORDER BY tp.name;


SELECT
    C.customer_id,
    C.first_name,
    C.last_name,
    AH.account_id,
    A.account_number,
    A.account_type,
    A.balance
FROM Customers C
INNER JOIN Account_Holders AH
    ON C.customer_id = AH.customer_id
INNER JOIN Accounts A
    ON AH.account_id = A.account_id;

    SELECT
    B.branch_name,
    B.city,
    A.account_number,
    A.account_type,
    A.balance
FROM Branches B
INNER JOIN Accounts A
    ON B.branch_id = A.branch_id;


    SELECT
    T.transaction_id,
    T.transaction_type,
    T.amount,
    T.transaction_status,
    FA.account_number AS FromAccount,
    TA.account_number AS ToAccount,
    T.transaction_date
FROM Bank_Transactions T
LEFT JOIN Accounts FA
    ON T.from_account_id = FA.account_id
LEFT JOIN Accounts TA
    ON T.to_account_id = TA.account_id;



    INSERT INTO Accounts
(account_number, account_type, balance, branch_id)
VALUES
('999999999999', 'Savings', 1000, 999);


SELECT
    C.first_name + ' ' + C.last_name AS CustomerName,
    A.account_number,
    B.branch_name,
    A.balance,
    A.account_status
FROM Customers C
INNER JOIN Account_Holders AH
    ON C.customer_id = AH.customer_id
INNER JOIN Accounts A
    ON AH.account_id = A.account_id
INNER JOIN Branches B
    ON A.branch_id = B.branch_id
ORDER BY C.first_name;

SELECT * FROM Customers;

SELECT *
FROM Accounts
WHERE balance > 20000;


SELECT SUM(balance) AS TotalBankBalance
FROM Accounts;

SELECT
    C.customer_id,
    C.first_name,
    C.last_name,
    A.account_number,
    A.account_type,
    A.balance

FROM Customers C


SELECT
    C.customer_id,
    C.first_name,
    C.last_name,
    A.account_number,
    A.account_type,
    A.balance

FROM Customers C

SELECT
    C.customer_id,
    C.first_name,
    C.last_name,
    A.account_number,
    A.account_type,
    A.balance

FROM Customers C

INNER JOIN Account_Holders AH
    ON C.customer_id = AH.customer_id

INNER JOIN Accounts A
    ON AH.account_id = A.account_id;


    SELECT
    C.customer_id,
    C.first_name,
    C.last_name,
    AH.account_id

FROM Customers C

LEFT JOIN Account_Holders AH
    ON C.customer_id = AH.customer_id;


    SELECT
    A.account_id,
    A.account_number,
    A.balance,
    AH.customer_id

FROM Account_Holders AH

RIGHT JOIN Accounts A
    ON AH.account_id = A.account_id;


    SELECT
    C.customer_id,
    C.first_name,
    AH.account_id

FROM Customers C

FULL OUTER JOIN Account_Holders AH
    ON C.customer_id = AH.customer_id;



    SELECT
    A.first_name AS Customer1,
    B.first_name AS Customer2,
    A.address

FROM Customers A

INNER JOIN Customers B
    ON A.address = B.address
    AND A.customer_id < B.customer_id;




    SELECT
    C.customer_id,
    C.first_name,
    C.last_name,
    A.account_number,
    A.account_type,
    B.branch_name,
    B.city,
    A.balance

FROM Customers C

INNER JOIN Account_Holders AH
    ON C.customer_id = AH.customer_id

INNER JOIN Accounts A
    ON AH.account_id = A.account_id

INNER JOIN Branches B
    ON A.branch_id = B.branch_id;



    SELECT
    B.branch_name,
    COUNT(DISTINCT AH.customer_id) AS TotalCustomers

FROM Branches B

INNER JOIN Accounts A
    ON B.branch_id = A.branch_id

INNER JOIN Account_Holders AH
    ON A.account_id = AH.account_id

GROUP BY B.branch_name;



SELECT
    B.branch_name,
    SUM(A.balance) AS TotalBalance

FROM Branches B

INNER JOIN Accounts A
    ON B.branch_id = A.branch_id

GROUP BY B.branch_name;






SELECT
    C.first_name,
    C.last_name,
    A.account_number,
    T.transaction_type,
    T.amount,
    T.transaction_status

FROM Customers C

INNER JOIN Account_Holders AH
    ON C.customer_id = AH.customer_id

INNER JOIN Accounts A
    ON AH.account_id = A.account_id

INNER JOIN Bank_Transactions T
    ON A.account_id = T.from_account_id
    OR A.account_id = T.to_account_id;




    CREATE OR ALTER PROCEDURE sp_DepositMoney
    @AccountID INT,
    @Amount DECIMAL(18,2)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Balance DECIMAL(18,2);
    DECLARE @Status VARCHAR(20);

    IF @Amount IS NULL OR @Amount <= 0
        THROW 50001, 'Deposit amount must be greater than zero.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT
            @Balance = balance,
            @Status = account_status
        FROM Accounts WITH (UPDLOCK, HOLDLOCK)
        WHERE account_id = @AccountID;

        IF @Balance IS NULL
            THROW 50002, 'Account not found.', 1;

        IF @Status <> 'Active'
            THROW 50003, 'Account is not active.', 1;

        -- Update account balance
        UPDATE Accounts
        SET balance = balance + @Amount
        WHERE account_id = @AccountID;

        -- Save transaction history
        INSERT INTO Bank_Transactions
        (
            from_account_id,
            to_account_id,
            transaction_type,
            amount,
            transaction_status,
            transaction_date
        )
        VALUES
        (
            NULL,
            @AccountID,
            'Deposit',
            @Amount,
            'Completed',
            SYSDATETIME()
        );

        COMMIT TRANSACTION;

        SELECT
            'Deposit Successful' AS Message,
            @AccountID AS AccountID,
            @Amount AS DepositedAmount,
            balance AS UpdatedBalance
        FROM Accounts
        WHERE account_id = @AccountID;
    END TRY

    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO


EXEC sp_DepositMoney
    @AccountID = 1,
    @Amount = 1000;

CREATE OR ALTER PROCEDURE sp_WithdrawMoney
    @AccountID INT,
    @Amount DECIMAL(18,2)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Balance DECIMAL(18,2);
    DECLARE @Status VARCHAR(20);

    IF @Amount IS NULL OR @Amount <= 0
        THROW 50004, 'Withdrawal amount must be greater than zero.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT
            @Balance = balance,
            @Status = account_status
        FROM Accounts WITH (UPDLOCK, HOLDLOCK)
        WHERE account_id = @AccountID;

        IF @Balance IS NULL
            THROW 50005, 'Account not found.', 1;

        IF @Status <> 'Active'
            THROW 50006, 'Account is not active.', 1;

        IF @Balance < @Amount
            THROW 50007, 'Insufficient balance.', 1;

        -- Deduct amount from account
        UPDATE Accounts
        SET balance = balance - @Amount
        WHERE account_id = @AccountID;

        -- Save transaction history
        INSERT INTO Bank_Transactions
        (
            from_account_id,
            to_account_id,
            transaction_type,
            amount,
            transaction_status,
            transaction_date
        )
        VALUES
        (
            @AccountID,
            NULL,
            'Withdrawal',
            @Amount,
            'Completed',
            SYSDATETIME()
        );

        COMMIT TRANSACTION;

        SELECT
            'Withdrawal Successful' AS Message,
            @AccountID AS AccountID,
            @Amount AS WithdrawnAmount,
            balance AS UpdatedBalance
        FROM Accounts
        WHERE account_id = @AccountID;
    END TRY

    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO

EXEC sp_WithdrawMoney
    @AccountID = 1,
    @Amount = 500;


    SELECT
    account_id,
    account_number,
    account_type,
    balance,
    account_status
FROM Accounts
WHERE account_id = 1;


SELECT
    transaction_id,
    from_account_id,
    to_account_id,
    transaction_type,
    amount,
    transaction_status,
    transaction_date
FROM Bank_Transactions
WHERE from_account_id = 1
   OR to_account_id = 1
ORDER BY transaction_date DESC;

EXEC sp_WithdrawMoney
    @AccountID = 1,
    @Amount = 999999;





CREATE OR ALTER PROCEDURE sp_TransferMoney
    @FromAccountID INT,
    @ToAccountID INT,
    @Amount DECIMAL(18,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @SenderBalance DECIMAL(18,2);
    DECLARE @SenderStatus VARCHAR(20);
    DECLARE @ReceiverBalance DECIMAL(18,2);
    DECLARE @ReceiverStatus VARCHAR(20);

    -- Validate amount
    IF @Amount IS NULL OR @Amount <= 0
        THROW 50010, 'Transfer amount must be greater than zero.', 1;

    -- Prevent same account transfer
    IF @FromAccountID = @ToAccountID
        THROW 50011, 'Cannot transfer to the same account.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Lock and check both accounts
        SELECT
            @SenderBalance = balance,
            @SenderStatus = account_status
        FROM Accounts WITH (UPDLOCK, HOLDLOCK)
        WHERE account_id = @FromAccountID;

        SELECT
            @ReceiverBalance = balance,
            @ReceiverStatus = account_status
        FROM Accounts WITH (UPDLOCK, HOLDLOCK)
        WHERE account_id = @ToAccountID;

        -- Check sender
        IF @SenderBalance IS NULL
            THROW 50012, 'Sender account not found.', 1;

        IF @SenderStatus <> 'Active'
            THROW 50013, 'Sender account is not active.', 1;

        -- Check receiver
        IF @ReceiverBalance IS NULL
            THROW 50014, 'Receiver account not found.', 1;

        IF @ReceiverStatus <> 'Active'
            THROW 50015, 'Receiver account is not active.', 1;

        -- Check sufficient balance
        IF @SenderBalance < @Amount
            THROW 50016, 'Insufficient balance.', 1;

        -- Deduct from sender
        UPDATE Accounts
        SET balance = balance - @Amount
        WHERE account_id = @FromAccountID;

        -- Add to receiver
        UPDATE Accounts
        SET balance = balance + @Amount
        WHERE account_id = @ToAccountID;

        -- Record sender transaction
        INSERT INTO Bank_Transactions
        (
            from_account_id,
            to_account_id,
            transaction_type,
            amount,
            transaction_status,
            transaction_date
        )
        VALUES
        (
            @FromAccountID,
            @ToAccountID,
            'Transfer',
            @Amount,
            'Completed',
            SYSDATETIME()
        );

        COMMIT TRANSACTION;

        -- Show successful result
        SELECT
            'Transfer Successful' AS Message,
            @FromAccountID AS SenderAccount,
            @ToAccountID AS ReceiverAccount,
            @Amount AS TransferAmount,
            balance AS UpdatedSenderBalance
        FROM Accounts
        WHERE account_id = @FromAccountID;

        SELECT
            account_id,
            balance AS UpdatedReceiverBalance
        FROM Accounts
        WHERE account_id = @ToAccountID;

    END TRY

    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH
END;
GO


SELECT
    account_id,
    account_number,
    account_type,
    balance,
    account_status
FROM Accounts
WHERE account_id IN (1, 2)
ORDER BY account_id;



SELECT
    transaction_id,
    from_account_id,
    to_account_id,
    transaction_type,
    amount,
    transaction_status,
    transaction_date
FROM Bank_Transactions
WHERE from_account_id = 1
   OR to_account_id = 1
ORDER BY transaction_date DESC;



EXEC sp_TransferMoney
    @FromAccountID = 1,
    @ToAccountID = 2,
    @Amount = 999999;


    EXEC sp_TransferMoney
    @FromAccountID = 1,
    @ToAccountID = 999,
    @Amount = 1000;


    EXEC sp_TransferMoney
    @FromAccountID = 1,
    @ToAccountID = 1,
    @Amount = 1000;


    SELECT
    C.customer_id,
    C.first_name,
    C.last_name,
    A.account_number,
    A.account_type,
    B.branch_name,
    B.city,
    A.balance,
    A.account_status
FROM Customers C
INNER JOIN Account_Holders AH
    ON C.customer_id = AH.customer_id
INNER JOIN Accounts A
    ON AH.account_id = A.account_id
INNER JOIN Branches B
    ON A.branch_id = B.branch_id
ORDER BY C.customer_id;



SELECT
    B.branch_id,
    B.branch_name,
    B.city,
    COUNT(A.account_id) AS Total_Accounts,
    SUM(A.balance) AS Total_Balance,
    AVG(A.balance) AS Average_Balance
FROM Branches B
LEFT JOIN Accounts A
    ON B.branch_id = A.branch_id
GROUP BY
    B.branch_id,
    B.branch_name,
    B.city
ORDER BY Total_Balance DESC;


SELECT
    C.first_name,
    C.last_name,
    A.account_number,
    T.transaction_id,
    T.transaction_type,
    T.amount,
    T.transaction_status,
    T.transaction_date
FROM Customers C
INNER JOIN Account_Holders AH
    ON C.customer_id = AH.customer_id
INNER JOIN Accounts A
    ON AH.account_id = A.account_id
INNER JOIN Bank_Transactions T
    ON A.account_id = T.from_account_id
    OR A.account_id = T.to_account_id
ORDER BY T.transaction_date DESC;



CREATE OR ALTER VIEW vw_CustomerAccountSummary
AS
SELECT
    C.customer_id,
    C.first_name,
    C.last_name,
    A.account_id,
    A.account_number,
    A.account_type,
    B.branch_name,
    B.city,
    A.balance,
    A.account_status
FROM Customers C
INNER JOIN Account_Holders AH
    ON C.customer_id = AH.customer_id
INNER JOIN Accounts A
    ON AH.account_id = A.account_id
INNER JOIN Branches B
    ON A.branch_id = B.branch_id;
GO


SELECT *
FROM vw_CustomerAccountSummary;



CREATE OR ALTER VIEW vw_BranchSummary
AS
SELECT
    B.branch_id,
    B.branch_name,
    B.city,
    COUNT(A.account_id) AS Total_Accounts,
    COALESCE(SUM(A.balance), 0) AS Total_Balance,
    COALESCE(AVG(A.balance), 0) AS Average_Balance
FROM Branches B
LEFT JOIN Accounts A
    ON B.branch_id = A.branch_id
GROUP BY
    B.branch_id,
    B.branch_name,
    B.city;
GO



SELECT *
FROM vw_BranchSummary
ORDER BY Total_Balance DESC;


CREATE OR ALTER VIEW vw_TransactionHistory
AS
SELECT
    T.transaction_id,
    T.from_account_id,
    T.to_account_id,
    T.transaction_type,
    T.amount,
    T.transaction_status,
    T.transaction_date
FROM Bank_Transactions T;
GO

SELECT *
FROM vw_TransactionHistory
ORDER BY transaction_date DESC;


SELECT TOP 3
    A.account_id,
    A.account_number,
    A.account_type,
    C.first_name,
    C.last_name,
    A.balance
FROM Accounts A
INNER JOIN Account_Holders AH
    ON A.account_id = AH.account_id
INNER JOIN Customers C
    ON AH.customer_id = C.customer_id
ORDER BY A.balance DESC;


SELECT
    COUNT(*) AS Total_Accounts,

    SUM(CASE
        WHEN account_status = 'Active'
        THEN 1 ELSE 0
    END) AS Active_Accounts,

    SUM(CASE
        WHEN account_status <> 'Active'
        THEN 1 ELSE 0
    END) AS Inactive_Accounts,

    SUM(balance) AS Total_Bank_Balance,

    AVG(balance) AS Average_Account_Balance,

    MAX(balance) AS Highest_Balance,

    MIN(balance) AS Lowest_Balance

FROM Accounts;

SELECT
    account_id,
    account_number,
    balance
FROM Accounts
WHERE balance > 20000;


WITH HighBalanceAccounts AS
(
    SELECT
        account_id,
        account_number,
        balance
    FROM Accounts
    WHERE balance > 20000
)
SELECT *
FROM HighBalanceAccounts;



WITH CustomerBalances AS
(
    SELECT
        C.customer_id,
        C.first_name,
        C.last_name,
        A.account_number,
        A.balance
    FROM Customers C
    INNER JOIN Account_Holders AH
        ON C.customer_id = AH.customer_id
    INNER JOIN Accounts A
        ON AH.account_id = A.account_id
)
SELECT *
FROM CustomerBalances
WHERE balance > 20000;


SELECT
    account_id,
    account_number,
    balance,

    SUM(balance) OVER() AS Total_Bank_Balance,

    AVG(balance) OVER() AS Average_Balance

FROM Accounts;


SELECT
    account_id,
    account_number,
    balance,

    ROW_NUMBER() OVER
    (
        ORDER BY balance DESC, account_id
    ) AS RowNumber

FROM Accounts;


SELECT
    account_id,
    account_number,
    balance,

    RANK() OVER
    (
        ORDER BY balance DESC
    ) AS AccountRank

FROM Accounts;

SELECT
    account_id,
    account_number,
    balance,

    RANK() OVER
    (
        ORDER BY balance DESC
    ) AS AccountRank

FROM Accounts;



SELECT
    account_id,
    account_number,
    balance,

    DENSE_RANK() OVER
    (
        ORDER BY balance DESC
    ) AS DenseRank

FROM Accounts;


SELECT
    A.account_id,
    A.account_number,
    B.branch_name,
    A.balance,

    ROW_NUMBER() OVER
    (
        PARTITION BY A.branch_id
        ORDER BY A.balance DESC, A.account_id
    ) AS BranchRank

FROM Accounts A
INNER JOIN Branches B
    ON A.branch_id = B.branch_id;



    SELECT
    account_id,
    account_number,
    balance,

    CASE
        WHEN balance >= 50000
            THEN 'High Balance'

        WHEN balance >= 20000
            THEN 'Medium Balance'

        ELSE 'Low Balance'
    END AS Balance_Category

FROM Accounts;



SELECT
    CASE
        WHEN balance >= 50000
            THEN 'High Balance'
        WHEN balance >= 20000
            THEN 'Medium Balance'
        ELSE 'Low Balance'
    END AS Balance_Category,

    COUNT(*) AS Total_Accounts,
    SUM(balance) AS Total_Balance

FROM Accounts

GROUP BY
    CASE
        WHEN balance >= 50000
            THEN 'High Balance'
        WHEN balance >= 20000
            THEN 'Medium Balance'
        ELSE 'Low Balance'
    END;


    SELECT *
FROM Accounts
WHERE account_number = '100000000001';


CREATE NONCLUSTERED INDEX IX_Accounts_AccountNumber
ON Accounts(account_number);


SELECT *
FROM Accounts 
WHERE account_number = '100000000001';


USE BankingManagementSystem


