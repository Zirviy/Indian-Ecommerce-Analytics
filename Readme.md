# 🛒 Indian E-Commerce Customer Behaviour & Sales Analysis

## End-to-End SQL + Power BI Portfolio Project

---

## 📌 Project Overview

This project analyzes an Indian e-commerce customer behavior dataset to uncover insights related to sales performance, customer engagement, product trends, and marketing effectiveness.

The project follows a complete analytics workflow:

* Data acquisition from Kaggle
* Data cleaning and validation using MySQL
* Business analysis using SQL
* Advanced analytics using CTEs and Window Functions
* Interactive dashboard development in Power BI

**Dataset Source:**
Indian E-Commerce Customer Behavior and Purchase Dataset (Kaggle)

**Tools Used:**

* MySQL 8.0
* MySQL Workbench
* Power BI Desktop
* DAX

---

## 🚀 Key Highlights

* Analyzed over 25,000 e-commerce sessions
* Wrote 28 business-focused SQL queries
* Applied CASE statements, CTEs, Window Functions, NTILE segmentation, and ranking functions
* Built a 3-page interactive Power BI dashboard
* Created KPI measures using DAX
* Generated insights on customer behavior, conversion funnels, marketing channels, and product performance

---

## 🎯 Project Objectives

* Analyze customer purchase behavior
* Identify revenue-driving products and channels
* Measure conversion and cart abandonment rates
* Segment customers based on engagement and recency
* Build stakeholder-focused dashboards for decision-making

---

## 📊 Dashboard Previews

### Dashboard 1 — Executive Sales Overview

#### KPIs

* Total Revenue: ₹399.36K
* Total Customers: 936
* Total Purchases: 212
* Conversion Rate: 21.20%
* Cart Abandonment Rate: 42.20%

#### Visuals

* Revenue by Product Category
* Revenue by Payment Method
* Revenue by Marketing Channel
* Monthly Revenue Trend
* Revenue by Device Type
* Customer Rating Distribution

---

### Dashboard 2 — Customer Analytics

#### KPIs

* Active Customers: 936
* Average Rating: 3.94
* Discount Usage Rate: 61.00%

#### Visuals

* Customer Engagement Distribution
* Customer Spend Bucket Distribution
* Conversion Rate by Engagement Level
* Customer Conversion Funnel
* Revenue Contribution by Customer Segment

---

### Dashboard 3 — Product & Sales Analytics

#### KPIs

* Total Revenue: ₹399.36K
* Average Rating: 3.94
* Average Basket Size: 2.49

#### Visuals

* Average Rating by Product Category
* Top Product Revenue by Category
* Category Revenue Pareto Analysis
* Top Category by Device Type
* Best Marketing Channel by Product Category
* Top Revenue Combinations (Channel × Category × Device)

---

## 🔧 How to Reproduce This Project

### Step 1: Create Database

```sql
CREATE DATABASE ecommerce_db;
USE ecommerce_db;
```

Import the dataset into a table named:

```sql
ecommerce
```

---

### Step 2: Execute SQL Scripts

Run the following files in sequence:

```text
data_cleaning.sql
basic_business_analysis.sql
advanced_business_analysis.sql
```

---

### Step 3: Connect Power BI

1. Install MySQL ODBC Connector (64-bit)
2. Open Power BI Desktop
3. Select Get Data → MySQL Database
4. Connect to:

```text
Server: localhost
Database: ecommerce_db
```

5. Load the ecommerce table

---

## 🔍 SQL Concepts Demonstrated

### Beginner

* SELECT
* WHERE
* GROUP BY
* ORDER BY
* HAVING
* COUNT()
* SUM()
* AVG()
* DISTINCT

### Intermediate

* CASE WHEN
* Multi-column GROUP BY
* Subqueries
* NULLIF()
* ROUND()

### Advanced

* Common Table Expressions (CTEs)
* ROW_NUMBER()
* RANK()
* DENSE_RANK()
* NTILE()
* PARTITION BY
* SUM() OVER()

---

## 📈 Key Business Insights

* Overall conversion rate is approximately 21%
* Cart abandonment rate exceeds 42%, indicating significant drop-off opportunities
* More than 60% of orders involve discounts, suggesting strong price sensitivity
* Highly engaged users generate the majority of sessions and revenue
* Active customers contribute nearly twice the revenue of churned customers
* Device-level performance varies significantly, highlighting optimization opportunities
* Revenue is distributed across multiple marketing channels rather than relying on a single source

---

## 📐 DAX Measures Used

```DAX
Total Revenue =
SUM(ecommerce[revenue])

Total Customers =
DISTINCTCOUNT(ecommerce[customer_id])

Total Purchases =
SUM(ecommerce[purchased])

Conversion Rate % =
DIVIDE([Total Purchases], COUNTROWS(ecommerce), 0) * 100

Cart Abandonment % =
DIVIDE(
    CALCULATE(COUNTROWS(ecommerce), ecommerce[cart_abandoned] = 1),
    CALCULATE(COUNTROWS(ecommerce), ecommerce[added_to_cart] = 1),
    0
) * 100

Average Rating =
AVERAGE(ecommerce[rating])

Discount Usage Rate =
DIVIDE(
    CALCULATE(COUNTROWS(ecommerce), ecommerce[discount_percent] > 0),
    COUNTROWS(ecommerce),
    0
) * 100

Avg Basket Size =
AVERAGE(ecommerce[quantity])

Revenue per Customer =
DIVIDE([Total Revenue], [Total Customers], 0)

