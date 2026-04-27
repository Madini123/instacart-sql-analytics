# Advanced Retail & Supply Chain Analytics (PostgreSQL)

## Project Overview
This repository contains an end-to-end Data Analytics and Decision Science SQL project utilizing the **Instacart Market Basket Analysis** dataset. The goal of this project is to model a realistic enterprise Consumer Goods / Retail environment, ingest over 3 million rows (spanning ~700MB of data) into a PostgreSQL database, and execute complex business intelligence queries.

This project bridges the gap between raw data and actionable retail insights utilizing advanced SQL techniques.

## Why This Project?
Data Analysts and Decision Scientists in the Fast-Moving Consumer Goods (FMCG) sector require robust database querying skills to extract KPIs. This project specifically demonstrates proficiency in:
*   **Database Administration:** Schema design, DDL scripts, and high-performance data ingestion (`COPY` utilizing `psycopg2`).
*   **Relational Data Modeling:** Implementing a Star Schema architecture combining Fact tables (`orders`, `order_products`) and Dimension tables (`products`, `departments`, `aisles`).
*   **Advanced SQL Operations:** `JOIN`s, Common Table Expressions (CTEs), Window Functions, Subqueries, and complex `CASE` statements.

## Project Structure
```text
├── data/                                 # Raw CSV data (excluded from GitHub via .gitignore)
├── scripts/
│   ├── 01_setup/
│   │   ├── create_tables.sql             # DDL to define the Star Schema
│   │   └── import_data.py                # Python loader for blazing-fast COPY ingestion
│   └── 02_analysis/
│       ├── 00_exploratory_data_analysis.sql  # Data quality, row counts, and missing value checks
│       ├── 01_core_metrics.sql           # Group By, Joins, Aggregations
│       └── 02_advanced_queries.sql       # CTEs, Window Functions, RFM Analysis 
└── README-project.md                     # You are reading this
```

## Key Business Questions Answered
The analytical queries in `scripts/02_analysis/` focus on solving real-world retail problems:

### 1. Operations & Logistics
*What is the busiest day and hour for grocery orders?* 
We used `GROUP BY` and standard aggregation on the `orders` table to pinpoint peak server and delivery loads.

### 2. Market Basket Analysis
*Which items are frequently purchased together?*
Using a **Self-Join** on the `order_products` table, we identified associated products within the same cart to power recommendation engines (e.g., Bananas and Milk).

### 3. Customer Retention (RFM Segmentation)
*Who are our most valuable customers?*
Leveraging a **CTE** alongside `CASE` statements, we categorized users into 'Champions', 'Loyal Customers', and 'At Risk' based on their Recency and Frequency metrics.

### 4. Supply Chain Forecasting (Running Totals)
*What is the cumulative product demand across different departments?*
By employing **Window Functions** (`SUM() OVER (PARTITION BY ...)`), we calculated the hourly cumulative sales trajectory per department.

## How to Replicate
1. Download the Dataset from [Kaggle](https://www.kaggle.com/c/instacart-market-basket-analysis/data).
2. Start your local PostgreSQL server.
3. Run `py scripts/01_setup/import_data.py` to construct tables and load data.
4. Execute the `.sql` analysis files connected to your local instance.
