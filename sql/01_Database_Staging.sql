IF DB_ID('Banking_UPI_Risk_DW') IS NULL
BEGIN
    CREATE DATABASE Banking_UPI_Risk_DW;
END;
GO

USE Banking_UPI_Risk_DW;
GO

IF SCHEMA_ID('staging') IS NULL
BEGIN
    EXEC('CREATE SCHEMA staging');
END;
GO

SELECT
    DB_NAME() AS CurrentDatabase,
    SCHEMA_NAME() AS StagingSchema;
GO

USE Banking_UPI_Risk_DW;
GO

CREATE TABLE staging.BankingTransactions (
    transaction_id        VARCHAR(25) NOT NULL,
    customer_id           VARCHAR(25) NOT NULL,
    transaction_date      DATE NOT NULL,
    transaction_time      TIME(0) NOT NULL,
    account_type          VARCHAR(30) NOT NULL,
    transaction_type      VARCHAR(30) NOT NULL,
    transaction_amount    DECIMAL(18,2) NOT NULL,
    transaction_direction VARCHAR(15) NOT NULL,
    account_balance       DECIMAL(18,2) NOT NULL,
    merchant_category     VARCHAR(40) NOT NULL,
    state                 VARCHAR(40) NOT NULL,
    credit_score          SMALLINT NOT NULL,
    has_loan              BIT NOT NULL,
    emi_amount            DECIMAL(18,2) NOT NULL,
    transaction_status    VARCHAR(25) NOT NULL,
    channel               VARCHAR(25) NOT NULL,
    kyc_status            VARCHAR(20) NOT NULL,
    is_fraud              BIT NOT NULL,
    transaction_hour      TINYINT NOT NULL,
    loan_type_clean       VARCHAR(30) NOT NULL,
    txn_timestamp         DATETIME2(0) NOT NULL,
    fraud_outcome         VARCHAR(40) NOT NULL,

    CONSTRAINT PK_BankingTransactions
        PRIMARY KEY (transaction_id)
);
GO

SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME = 'BankingTransactions';

USE Banking_UPI_Risk_DW;
GO

SELECT
    s.name AS SchemaName,
    t.name AS TableName,
    SUM(p.rows) AS TotalRows
FROM sys.tables t
JOIN sys.schemas s
    ON t.schema_id = s.schema_id
LEFT JOIN sys.partitions p
    ON t.object_id = p.object_id
    AND p.index_id IN (0,1)
GROUP BY s.name, t.name
ORDER BY t.name;

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    NUMERIC_PRECISION,
    NUMERIC_SCALE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'staging'
  AND TABLE_NAME = 'banking_transactions_cleaned'
ORDER BY ORDINAL_POSITION;

SELECT
    COUNT(*) AS TotalRows,

    SUM(CASE
        WHEN transaction_amount <> ROUND(transaction_amount, 2)
        THEN 1 ELSE 0
    END) AS AmountMoreThan2Decimals,

    SUM(CASE
        WHEN account_balance <> ROUND(account_balance, 2)
        THEN 1 ELSE 0
    END) AS BalanceMoreThan2Decimals,

    SUM(CASE
        WHEN emi_amount <> ROUND(emi_amount, 2)
        THEN 1 ELSE 0
    END) AS EMIMoreThan2Decimals,

    SUM(CASE
        WHEN txn_timestamp <> CAST(txn_timestamp AS DATETIME2(0))
        THEN 1 ELSE 0
    END) AS TimestampHasFractionalSeconds

FROM staging.banking_transactions_cleaned;
GO

SELECT
    COUNT(*) AS TotalRows,

    SUM(CASE
        WHEN CAST(account_balance AS DECIMAL(18,6))
           <> CAST(account_balance AS DECIMAL(18,2))
        THEN 1 ELSE 0
    END) AS BalanceDiffRows,

    SUM(CASE
        WHEN CAST(emi_amount AS DECIMAL(18,6))
           <> CAST(emi_amount AS DECIMAL(18,2))
        THEN 1 ELSE 0
    END) AS EMIDiffRows,

    SUM(CASE
        WHEN CAST(transaction_amount AS DECIMAL(18,6))
           <> CAST(transaction_amount AS DECIMAL(18,2))
        THEN 1 ELSE 0
    END) AS AmountDiffRows

FROM staging.banking_transactions_cleaned;
GO

SELECT TOP 20
    transaction_id,

    account_balance AS OriginalBalance,
    CAST(account_balance AS DECIMAL(18,2)) AS RoundedBalance,

    emi_amount AS OriginalEMI,
    CAST(emi_amount AS DECIMAL(18,2)) AS RoundedEMI

FROM staging.banking_transactions_cleaned
ORDER BY transaction_id;
GO


SELECT
    (SELECT COUNT(*)
     FROM staging.banking_transactions_cleaned) AS SourceRows,

    (SELECT COUNT(*)
     FROM staging.BankingTransactions) AS TargetRows;
GO

INSERT INTO staging.BankingTransactions (
    transaction_id,
    customer_id,
    transaction_date,
    transaction_time,
    account_type,
    transaction_type,
    transaction_amount,
    transaction_direction,
    account_balance,
    merchant_category,
    state,
    credit_score,
    has_loan,
    emi_amount,
    transaction_status,
    channel,
    kyc_status,
    is_fraud,
    transaction_hour,
    loan_type_clean,
    txn_timestamp,
    fraud_outcome
)
SELECT
    transaction_id,
    customer_id,
    transaction_date,
    transaction_time,
    account_type,
    transaction_type,
    CAST(transaction_amount AS DECIMAL(18,2)),
    transaction_direction,
    CAST(account_balance AS DECIMAL(18,2)),
    merchant_category,
    state,
    credit_score,
    has_loan,
    CAST(emi_amount AS DECIMAL(18,2)),
    transaction_status,
    channel,
    kyc_status,
    is_fraud,
    transaction_hour,
    loan_type_clean,
    txn_timestamp,
    fraud_outcome
FROM staging.banking_transactions_cleaned;
GO

SELECT
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT transaction_id) AS UniqueTransactions,
    MIN(transaction_date) AS FirstDate,
    MAX(transaction_date) AS LastDate
FROM staging.BankingTransactions;
GO

SELECT
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT transaction_id) AS UniqueTransactions,

    SUM(CASE WHEN transaction_id IS NULL THEN 1 ELSE 0 END) AS NullTransactionIDs,

    SUM(CASE WHEN transaction_amount <= 0 THEN 1 ELSE 0 END) AS InvalidAmounts,

    SUM(CASE WHEN account_balance < 0 THEN 1 ELSE 0 END) AS NegativeBalances,

    SUM(CASE WHEN emi_amount < 0 THEN 1 ELSE 0 END) AS NegativeEMI,

    SUM(CASE WHEN is_fraud NOT IN (0,1) THEN 1 ELSE 0 END) AS InvalidFraudLabels

FROM staging.BankingTransactions;
GO

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    NUMERIC_PRECISION,
    NUMERIC_SCALE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'staging'
  AND TABLE_NAME = 'BankingTransactions'
  AND COLUMN_NAME IN (
      'transaction_amount',
      'account_balance',
      'emi_amount'
  );
GO

EXEC sp_help 'staging.BankingTransactions';
GO