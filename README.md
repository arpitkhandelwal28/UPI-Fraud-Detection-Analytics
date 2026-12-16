# UPI Fraud Detection & Transaction Risk Analytics

An end-to-end banking transaction analytics project focused on UPI fraud-labelled activity, transaction risk patterns, and business insights using **Python, SQL Server, and Power BI**.

## Project Overview

This project analyzes 550,000 Indian banking transaction records from 2019–2024. It combines data cleaning, exploratory data analysis, SQL-based dimensional modelling, and an interactive three-page Power BI report.

Although UPI is the primary focus, the source dataset contains multiple payment methods. Other transaction types are included for comparison and context.

## Objectives

- Clean and validate transaction-level data.
- Explore fraud-labelled patterns across payment methods, channels, states, merchants, transaction amounts, and time.
- Build a SQL Server data warehouse using a star schema.
- Develop an interactive Power BI report for business-oriented analysis.
- Communicate findings with clear caveats about the source data.

## Tools & Technologies

| Area | Tools |
|---|---|
| Data cleaning & EDA | Python, Pandas, NumPy |
| Data visualization | Matplotlib, Seaborn |
| Data warehouse | Microsoft SQL Server, SSMS |
| BI & reporting | Power BI |
| Documentation & version control | Jupyter Notebook, Git, GitHub |

## Dataset

**Indian Banking Transactions (2019–2024)** — sourced from Kaggle.

- Records: 550,000
- Original columns: 20
- Unique customers: 79,916
- Date range: 2019–2024
- Payment methods include UPI, NEFT, RTGS, and IMPS.
- Fraud indicator: `is_fraud`

**Dataset:** [View and download the dataset on Kaggle](https://www.kaggle.com/datasets/belbino/indian-banking-transactions-20192024)

For dataset details, preparation notes, and limitations, see [data/README.md](data/README.md). The raw dataset is not included in this repository.

## Project Workflow

1. **Data preparation:** inspected, cleaned, standardized, and validated the source data.
2. **Exploratory analysis:** examined transaction volumes and fraud-label rates across key business dimensions.
3. **SQL data warehouse:** loaded 550,000 cleaned records into staging and built a dimensional model.
4. **Power BI reporting:** created a three-page interactive report for executive, UPI, customer, and channel analysis.

## Key Findings

- The dataset contains 4,873 fraud-labelled transactions, approximately 0.89% of all records.
- UPI accounts for 153,986 transactions and 1,211 fraud-labelled transactions, with a fraud-label rate of approximately 0.79%.
- RTGS has the highest fraud-label rate among the compared transaction types at approximately 1.85%.
- Transactions in the ₹1 lakh and above amount band have a fraud-label rate of approximately 2.10%, around 2.4 times the overall rate.
- The highest observed rates vary across channels, states, merchant categories, and time periods.

These are descriptive findings from this dataset, not evidence of causation or independently confirmed fraud.

## Power BI Dashboard

The Power BI report contains three pages:

1. **Executive Overview** — overall transaction and fraud-label KPIs.
2. **UPI Intelligence** — UPI-focused transaction and fraud-label analysis.
3. **Customer & Channel Risk** — comparisons across customer, channel, and related dimensions.

### Dashboard Screenshots

**Executive Overview**

![Executive Overview](powerbi/dashboard_screenshots/1.Overview.png)

**UPI Intelligence**

![UPI Intelligence](powerbi/dashboard_screenshots/2.UPI_Intelligence.png)

**Customer & Channel Risk**

![Customer & Channel Risk](powerbi/dashboard_screenshots/3.Customer%26Channel_Risk.png)

### Download the Interactive Power BI Report

[View or download the Power BI dashboard (.pbix)](https://drive.google.com/file/d/1Zlfvngm-5UL0cU1kynh-kMWFBGOLEvok/view?usp=sharing)

Download the file and open it using Power BI Desktop.

## SQL Data Warehouse

The SQL Server warehouse contains a staging table, four dimension tables, and one fact table.

- `Fact_Transactions`
- `Dim_Date`
- `Dim_Account_Profile`
- `Dim_Transaction_Context`
- `Dim_Merchant`

The model uses a star-schema structure to support reporting and analytical queries.

![SQL Star Schema](powerbi/dashboard_screenshots/Starschema.png)

SQL scripts are available in the [sql](sql/) folder.

## Repository Structure

```text
UPI-Fraud-Detection-Analytics/
├── data/
│   ├── README.md
│   └── UPI_Fraud_Detection_BRD.docx
├── notebooks/
│   └── UPI_Fraud_Detection_EDA.ipynb
├── sql/
│   ├── 01_Database_Staging.sql
│   └── 02_Data_Warehouse.sql
├── powerbi/
│   └── dashboard_screenshots/
│       ├── 1.Overview.png
│       ├── 2.UPI_Intelligence.png
│       ├── 3.Customer&Channel_Risk.png
│       └── Starschema.png
└── README.md
```

## Project Documentation

The [Business Requirements Document](data/UPI_Fraud_Detection_BRD.docx) describes the project objectives, scope, KPIs, requirements, assumptions, and acceptance criteria.

## How to Explore This Project

1. Read the [dataset notes](data/README.md) and review the source dataset on Kaggle.
2. Explore the end-to-end analysis in `notebooks/UPI_Fraud_Detection_EDA.ipynb`.
3. Review and execute the SQL scripts in sequence: staging first, then the data warehouse.
4. View the dashboard screenshots or download the PBIX report to explore the interactive report in Power BI Desktop.

## Limitations & Responsible Interpretation

- The dataset is a third-party Kaggle dataset; its underlying provenance and representativeness have not been independently verified.
- The `is_fraud` values are dataset-provided labels and have not been independently validated.
- Fraud-labelled transaction value is not necessarily confirmed financial loss or unrecovered loss.
- The analysis is descriptive and identifies associations, not causal relationships.
- This is an analytics portfolio project, not a deployed or production-ready fraud detection system.

## Author

**Arpit Khandelwal**

- [LinkedIn](https://linkedin.com/in/arpitkhandelwal28)
- [GitHub](https://github.com/arpitkhandelwal28)

