USE Banking_UPI_Risk_DW;
GO

--Check dimension cardinality
SELECT
    COUNT(DISTINCT transaction_date) AS UniqueDates,
    COUNT(DISTINCT account_type) AS AccountTypes,
    COUNT(DISTINCT state) AS States,
    COUNT(DISTINCT kyc_status) AS KYCStatuses,
    COUNT(DISTINCT loan_type_clean) AS LoanTypes,
    COUNT(DISTINCT transaction_type) AS TransactionTypes,
    COUNT(DISTINCT channel) AS Channels,
    COUNT(DISTINCT transaction_direction) AS Directions,
    COUNT(DISTINCT transaction_status) AS TransactionStatuses,
    COUNT(DISTINCT merchant_category) AS MerchantCategories
FROM staging.BankingTransactions;
GO

--check combination of account-profile produces a number of unique profiles.
SELECT
    COUNT(*) AS TotalTransactions,
    COUNT(DISTINCT CONCAT(
        account_type, '|',
        state, '|',
        kyc_status, '|',
        has_loan, '|',
        loan_type_clean
    )) AS UniqueAccountProfiles
FROM staging.BankingTransactions;
GO

--Create the dimension tables

-- 1. Date Dimension
CREATE TABLE dbo.Dim_Date (
    date_key INT NOT NULL PRIMARY KEY,
    full_date DATE NOT NULL UNIQUE,
    calendar_year SMALLINT NOT NULL,
    quarter_number TINYINT NOT NULL,
    month_number TINYINT NOT NULL,
    month_name VARCHAR(15) NOT NULL,
    day_number TINYINT NOT NULL,
    day_name VARCHAR(15) NOT NULL,
    is_weekend BIT NOT NULL
);
GO

-- 2. Account Profile Dimension
CREATE TABLE dbo.Dim_Account_Profile (
    account_profile_key INT IDENTITY(1,1) PRIMARY KEY,
    account_type VARCHAR(30) NOT NULL,
    state VARCHAR(40) NOT NULL,
    kyc_status VARCHAR(20) NOT NULL,
    has_loan BIT NOT NULL,
    loan_type VARCHAR(30) NOT NULL
);
GO

-- 3. Transaction Context Dimension
CREATE TABLE dbo.Dim_Transaction_Context (
    transaction_context_key INT IDENTITY(1,1) PRIMARY KEY,
    transaction_type VARCHAR(30) NOT NULL,
    channel VARCHAR(25) NOT NULL,
    transaction_direction VARCHAR(15) NOT NULL,
    transaction_status VARCHAR(25) NOT NULL
);
GO

-- 4. Merchant Dimension
CREATE TABLE dbo.Dim_Merchant (
    merchant_key INT IDENTITY(1,1) PRIMARY KEY,
    merchant_category VARCHAR(40) NOT NULL UNIQUE
);
GO

--Populate Dim_Date
INSERT INTO dbo.Dim_Date (
    date_key,
    full_date,
    calendar_year,
    quarter_number,
    month_number,
    month_name,
    day_number,
    day_name,
    is_weekend
)
SELECT DISTINCT
    CONVERT(INT, CONVERT(CHAR(8), transaction_date, 112)),
    transaction_date,
    YEAR(transaction_date),
    DATEPART(QUARTER, transaction_date),
    MONTH(transaction_date),
    DATENAME(MONTH, transaction_date),
    DAY(transaction_date),
    DATENAME(WEEKDAY, transaction_date),
    CASE
        WHEN DATEDIFF(
            DAY, '19000101', transaction_date
        ) % 7 IN (5, 6) THEN 1
        ELSE 0
    END
FROM staging.BankingTransactions;
GO

SELECT COUNT(*) AS TotalDateRecords
FROM dbo.Dim_Date;
GO

--Populate Dim_Account_Profile
INSERT INTO dbo.Dim_Account_Profile (
    account_type,
    state,
    kyc_status,
    has_loan,
    loan_type
)
SELECT DISTINCT
    account_type,
    state,
    kyc_status,
    has_loan,
    loan_type_clean
FROM staging.BankingTransactions;
GO

SELECT COUNT(*) AS TotalAccountProfiles
FROM dbo.Dim_Account_Profile;
GO

--Populate Dim_Transaction_Context
INSERT INTO dbo.Dim_Transaction_Context (
    transaction_type,
    channel,
    transaction_direction,
    transaction_status
)
SELECT DISTINCT
    transaction_type,
    channel,
    transaction_direction,
    transaction_status
FROM staging.BankingTransactions;
GO

SELECT COUNT(*) AS TotalTransactionContexts
FROM dbo.Dim_Transaction_Context;
GO

--Populate Dim_Merchant
INSERT INTO dbo.Dim_Merchant (
    merchant_category
)
SELECT DISTINCT
    merchant_category
FROM staging.BankingTransactions;
GO

SELECT COUNT(*) AS TotalMerchantCategories
FROM dbo.Dim_Merchant;
GO

--Validate all dimension tables
SELECT 'Dim_Date' AS TableName,
       COUNT(*) AS TotalRecords
FROM dbo.Dim_Date

UNION ALL

SELECT 'Dim_Account_Profile',
       COUNT(*)
FROM dbo.Dim_Account_Profile

UNION ALL

SELECT 'Dim_Transaction_Context',
       COUNT(*)
FROM dbo.Dim_Transaction_Context

UNION ALL

SELECT 'Dim_Merchant',
       COUNT(*)
FROM dbo.Dim_Merchant;
GO

--Create the central Fact table
CREATE TABLE dbo.Fact_Transactions (
    transaction_id VARCHAR(25) NOT NULL PRIMARY KEY,
    customer_id VARCHAR(25) NOT NULL,

    date_key INT NOT NULL,
    account_profile_key INT NOT NULL,
    transaction_context_key INT NOT NULL,
    merchant_key INT NOT NULL,

    txn_timestamp DATETIME2(0) NOT NULL,
    transaction_hour TINYINT NOT NULL,

    transaction_amount DECIMAL(18,2) NOT NULL,
    account_balance DECIMAL(18,2) NOT NULL,
    credit_score SMALLINT NOT NULL,
    emi_amount DECIMAL(18,2) NOT NULL,

    is_fraud BIT NOT NULL,

    CONSTRAINT FK_Fact_Date
        FOREIGN KEY (date_key)
        REFERENCES dbo.Dim_Date(date_key),

    CONSTRAINT FK_Fact_AccountProfile
        FOREIGN KEY (account_profile_key)
        REFERENCES dbo.Dim_Account_Profile(account_profile_key),

    CONSTRAINT FK_Fact_TransactionContext
        FOREIGN KEY (transaction_context_key)
        REFERENCES dbo.Dim_Transaction_Context(transaction_context_key),

    CONSTRAINT FK_Fact_Merchant
        FOREIGN KEY (merchant_key)
        REFERENCES dbo.Dim_Merchant(merchant_key)
);
GO

--Check dimension-key matching
SELECT
    COUNT(*) AS TotalStagingRows,

    SUM(CASE WHEN d.date_key IS NULL
        THEN 1 ELSE 0 END) AS MissingDateMatches,

    SUM(CASE WHEN a.account_profile_key IS NULL
        THEN 1 ELSE 0 END) AS MissingProfileMatches,

    SUM(CASE WHEN c.transaction_context_key IS NULL
        THEN 1 ELSE 0 END) AS MissingContextMatches,

    SUM(CASE WHEN m.merchant_key IS NULL
        THEN 1 ELSE 0 END) AS MissingMerchantMatches

FROM staging.BankingTransactions s

LEFT JOIN dbo.Dim_Date d
    ON s.transaction_date = d.full_date

LEFT JOIN dbo.Dim_Account_Profile a
    ON s.account_type = a.account_type
    AND s.state = a.state
    AND s.kyc_status = a.kyc_status
    AND s.has_loan = a.has_loan
    AND s.loan_type_clean = a.loan_type

LEFT JOIN dbo.Dim_Transaction_Context c
    ON s.transaction_type = c.transaction_type
    AND s.channel = c.channel
    AND s.transaction_direction = c.transaction_direction
    AND s.transaction_status = c.transaction_status

LEFT JOIN dbo.Dim_Merchant m
    ON s.merchant_category = m.merchant_category;
GO

--Load Fact_Transactions
INSERT INTO dbo.Fact_Transactions (
    transaction_id,
    customer_id,
    date_key,
    account_profile_key,
    transaction_context_key,
    merchant_key,
    txn_timestamp,
    transaction_hour,
    transaction_amount,
    account_balance,
    credit_score,
    emi_amount,
    is_fraud
)
SELECT
    s.transaction_id,
    s.customer_id,
    d.date_key,
    a.account_profile_key,
    c.transaction_context_key,
    m.merchant_key,
    s.txn_timestamp,
    s.transaction_hour,
    s.transaction_amount,
    s.account_balance,
    s.credit_score,
    s.emi_amount,
    s.is_fraud

FROM staging.BankingTransactions s

INNER JOIN dbo.Dim_Date d
    ON s.transaction_date = d.full_date

INNER JOIN dbo.Dim_Account_Profile a
    ON s.account_type = a.account_type
    AND s.state = a.state
    AND s.kyc_status = a.kyc_status
    AND s.has_loan = a.has_loan
    AND s.loan_type_clean = a.loan_type

INNER JOIN dbo.Dim_Transaction_Context c
    ON s.transaction_type = c.transaction_type
    AND s.channel = c.channel
    AND s.transaction_direction = c.transaction_direction
    AND s.transaction_status = c.transaction_status

INNER JOIN dbo.Dim_Merchant m
    ON s.merchant_category = m.merchant_category;
GO

SELECT COUNT(*) AS TotalFactRecords
FROM dbo.Fact_Transactions;
GO

--Final warehouse validation
SELECT
    COUNT(*) AS TotalFactRows,
    COUNT(DISTINCT transaction_id) AS UniqueTransactions,

    SUM(CASE WHEN d.date_key IS NULL
        THEN 1 ELSE 0 END) AS InvalidDateKeys,

    SUM(CASE WHEN a.account_profile_key IS NULL
        THEN 1 ELSE 0 END) AS InvalidProfileKeys,

    SUM(CASE WHEN c.transaction_context_key IS NULL
        THEN 1 ELSE 0 END) AS InvalidContextKeys,

    SUM(CASE WHEN m.merchant_key IS NULL
        THEN 1 ELSE 0 END) AS InvalidMerchantKeys,

    SUM(CASE WHEN is_fraud = 1
        THEN 1 ELSE 0 END) AS FraudLabelledTransactions

FROM dbo.Fact_Transactions f

LEFT JOIN dbo.Dim_Date d
    ON f.date_key = d.date_key

LEFT JOIN dbo.Dim_Account_Profile a
    ON f.account_profile_key = a.account_profile_key

LEFT JOIN dbo.Dim_Transaction_Context c
    ON f.transaction_context_key = c.transaction_context_key

LEFT JOIN dbo.Dim_Merchant m
    ON f.merchant_key = m.merchant_key;
GO

--inspect the star schema visually
EXEC sp_help 'dbo.Fact_Transactions';
GO

SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS FactTable,
    COL_NAME(
        fkc.parent_object_id,
        fkc.parent_column_id
    ) AS FactColumn,
    OBJECT_NAME(fk.referenced_object_id) AS DimensionTable,
    COL_NAME(
        fkc.referenced_object_id,
        fkc.referenced_column_id
    ) AS DimensionColumn
FROM sys.foreign_keys fk
INNER JOIN sys.foreign_key_columns fkc
    ON fk.object_id = fkc.constraint_object_id
WHERE fk.parent_object_id =
    OBJECT_ID('dbo.Fact_Transactions');
GO

SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS FactTable,
    COL_NAME(fkc.parent_object_id, fkc.parent_column_id) AS FactColumn,
    OBJECT_NAME(fk.referenced_object_id) AS DimensionTable,
    COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id) AS DimensionColumn
FROM sys.foreign_keys fk
INNER JOIN sys.foreign_key_columns fkc
    ON fk.object_id = fkc.constraint_object_id
WHERE fk.parent_object_id =
    OBJECT_ID('dbo.Fact_Transactions');
GO