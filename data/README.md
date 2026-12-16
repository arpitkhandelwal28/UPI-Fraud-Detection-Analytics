# Dataset Information

## Project Dataset

**Dataset Name:** Indian Banking Transactions (2019–2024)

**Source:** Kaggle – belbino

**Dataset Link:** [Indian Banking Transactions 2019–2024](https://www.kaggle.com/datasets/belbino/indian-banking-transactions-20192024)

## Dataset Overview

The dataset contains Indian banking transaction records covering the period from 2019 to 2024. It includes multiple payment methods and transaction-related attributes that can be used to analyze transaction patterns and identify fraud-labelled activity.

| Attribute | Details |
|---|---|
| Total Records | 550,000 |
| Original Columns | 20 |
| Unique Customers | 79,916 |
| Date Range | 2019–2024 |
| Payment Methods | UPI, NEFT, RTGS, IMPS, and others |
| Fraud Indicator | `is_fraud` |

## Dataset Usage

The dataset was used for:
- Transaction data cleaning and preprocessing.
- Exploratory Data Analysis (EDA).
- UPI transaction and fraud-label analysis.
- SQL-based data warehousing and analysis.
- Power BI dashboard development.

## Data Preparation

The original dataset was cleaned and transformed before loading into SQL Server.

Key preparation steps included:
- Creating a combined transaction timestamp.
- Standardizing loan-type values.
- Creating a fraud outcome classification.
- Validating duplicate transaction IDs, missing values, timestamps, and transaction amounts.

The cleaned dataset contains **550,000 records and 22 columns**.

## Important Notes and Limitations

- The dataset is sourced from Kaggle and its underlying provenance has not been independently verified.
- Fraud indicators are dataset-provided labels and have not been independently verified.
- Fraud-labelled transaction value should not be interpreted as confirmed financial loss.
- The analysis identifies patterns and associations; it does not establish causation.
- This project is an analytical portfolio project, not a production fraud-detection system.

## Dataset Access

Download the original dataset directly from Kaggle:

[Download Indian Banking Transactions Dataset](https://www.kaggle.com/datasets/belbino/indian-banking-transactions-20192024)

Refer to the Business Requirements Document (`UPI_Fraud_Detection_BRD.docx`) in this folder for project objectives, scope, KPIs, requirements, and assumptions.
