# UPI Fraud Detection & Transaction Risk Analytics — Notebook

This folder contains the Python notebook used for data inspection, cleaning, validation, exploratory data analysis (EDA), and visual analysis for the **UPI Fraud Detection & Transaction Risk Analytics** project.

## Notebook

- **[UPI_Fraud_Detection_EDA.ipynb](UPI_Fraud_Detection_EDA.ipynb)** — combines the data-cleaning workflow and exploratory analysis in a single notebook.

## Tools & Libraries

- Python
- Pandas
- NumPy
- Matplotlib
- Seaborn
- Google Colab

## Dataset

The analysis uses the Indian Banking Transactions (2019–2024) dataset from Kaggle:

[Indian Banking Transactions (2019–2024)](https://www.kaggle.com/datasets/belbino/indian-banking-transactions-20192024)

The source dataset contains 550,000 transaction records and includes multiple transaction types, such as UPI, NEFT, RTGS, and IMPS. The notebook uses the dataset-provided `is_fraud` field for fraud-label analysis.

**Important:** The dataset is not limited to UPI transactions. UPI is analysed as a key payment segment and compared with other transaction types.

## How to Run

The notebook is configured for **Google Colab**.

1. Download the original CSV dataset from Kaggle.
2. Open `UPI_Fraud_Detection_EDA.ipynb` in Google Colab.
3. Run the notebook cells in order.
4. When prompted by the upload cell, select the downloaded `indian_banking_transactions.csv` file.
5. Continue running the cells to reproduce the cleaning, validation, analysis, and visualizations.

If you run the notebook outside Google Colab, replace the `google.colab.files.upload()` input step with a local file path to the CSV.

## Notebook Workflow

1. Import libraries and load the dataset
2. Inspect the dataset structure and data types
3. Clean and prepare the transaction data
4. Validate data quality, including duplicates, missing values, amounts, and timestamps
5. Analyse fraud labels across transaction types, channels, states, time periods, merchant categories, transaction amounts, and transaction status
6. Create visualizations to communicate the findings

The cleaning workflow creates fields used in later analysis, including a combined transaction timestamp, a cleaned loan-type field, and a descriptive fraud-outcome field.

## Key Areas of Analysis

- Fraud-label rate and transaction volume by transaction type
- Fraud-label patterns across banking channels and states
- Monthly and hourly patterns
- Merchant-category and transaction-amount analysis
- Transaction status and fraud-outcome distribution
- Comparison of transaction volume with fraud-label rate

## Related Project Files

- [Dataset notes and data dictionary](../data/README.md)
- [Business Requirements Document (BRD)](../data/UPI_Fraud_Detection_BRD.docx)
- [SQL staging script](../sql/01_Database_Staging.sql)
- [SQL data warehouse script](../sql/02_Data_Warehouse.sql)
- [Power BI dashboard screenshots](../powerbi/dashboard_screenshots/)

## Interpretation Notes

The fraud indicators in this project are labels supplied by the dataset. They have not been independently verified. A fraud-labelled transaction amount should therefore be interpreted as **fraud-labelled transaction value**, not confirmed financial loss. The analysis is exploratory and does not represent a deployed fraud-detection model or a production risk system.
