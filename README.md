# E-Commerce Data Analytics & Reporting SQL Project

## 📌 Overview
This project contains a comprehensive suite of SQL scripts designed to perform advanced data analytics on an e-commerce or retail database. The queries operate on a "Gold" layer schema (e.g., `gold_fact_sales`, `gold_dim_customers`, `gold_dim_products`), suggesting a structured Medallion architecture or a Star Schema designed for final reporting.

The scripts cover everything from basic aggregated metrics to advanced time-series forecasting, customer segmentation, window-function-based ranking, and the creation of consolidated reporting views.

## 🗄️ Database Structure
The queries rely on the following tables within the `gold` schema:
- `gold_fact_sales`: Transactional data including `sales_amount`, `quantity`, `order_date`, `order_number`, `product_key`, and `customer_key`.
- `gold_dim_customers`: Customer demographics including `customer_key`, `first_name`, `last_name`, `gender`, `country`, and `birthdate`.
- `gold_dim_products`: Product dimensions including `product_key`, `product_name`, `category`, `subcategory`, and `cost`.

## 📊 Analytics Modules Included

### 1. Key Performance Indicators (KPIs) & Aggregations
- Calculates top-level metrics such as Total Sales, Total Items Sold, Total Orders, and Unique Customers.
- Generates a consolidated summary report of all key business metrics.

### 2. Dimensional Analysis & Grouping
- Quantifies data distribution by breaking down customers, products, and revenue by specific dimensions.
- Includes metrics like Revenue by Country, Gender, and Category.
- Calculates Revenue Share percentages.

### 3. Ranking & Benchmarking
- Ranks entities to identify top performers and laggards.
- Uses `DENSE_RANK()` and `ROW_NUMBER()` to find the Top 5 products by revenue, Bottom 5 products, and Top 10 best/worst customers.

### 4. Time-Series Analysis & Trends
- Analyzes sales performance over time using functions like `DATE_TRUNC`.
- Calculates Year-over-Year (YoY) and Month-over-Month (MoM) growth percentages.
- Computes moving averages and rolling 12-month cumulative sales.

### 5. Cumulative Metrics
- Tracks cumulative performance and identifies long-term trends.
- Calculates monthly and yearly running totals for sales and customers.

### 6. Performance Classification & Benchmarking
- Evaluates individual product and category performance against their historical averages.
- Classifies trends dynamically (e.g., "Consistently Growing", "Consistently Declining", or "Volatile") based on historical behavior.

### 7. Customer & Product Segmentation
- **Product Segments:** Categorizes products based on cost tiers (e.g., Below 100, 100-500).
- **Customer Segmentation:** Classifies customers into `VIP`, `Regular`, and `New` tiers based on lifespan and total spending.
- **Loyalty Segments:** Groups buyers into `One-time`, `Occasional`, or `Frequent` shoppers based on order frequency.

### 8. Comparative Analysis
- Evaluates differences and contributions between categories.
- Determines the percentage contribution of specific categories to total overall and regional sales.

### 9. Reporting Data Mart (Views)
Creates dedicated database views meant to be consumed by BI Tools (e.g., Power BI, Tableau):
- `gold.report_customers`: Consolidates customer profiles with KPIs like age group, recency, average order value, and average monthly spend.
- `gold.report_products`: Consolidates product catalogs with metrics like product revenue segmentation (High/Mid/Low performers), lifespan, and average monthly revenue.

## 🛠️ SQL Techniques Utilized
- **Aggregations:** `SUM()`, `AVG()`, `COUNT()`
- **Window Functions:** `LAG()`, `DENSE_RANK()`, `ROW_NUMBER()`, `SUM() OVER()`, `AVG() OVER()`
- **Date Functions:** `DATE_TRUNC()`, `EXTRACT()`, `AGE()`, `TO_CHAR()`
- **Conditional Logic:** `CASE WHEN ... THEN`
- **Common Table Expressions (CTEs):** Used heavily for breaking down complex transformations into readable blocks.

## 🚀 How to Use
1. Ensure your database supports standard ANSI SQL / PostgreSQL syntax (specifically for date functions like `DATE_TRUNC` and `EXTRACT`).
2. Verify that the `gold` schema exists and contains the required Fact and Dimension tables.
3. Run the report creation scripts first to generate the `gold.report_customers` and `gold.report_products` views.
4. Use the analytical queries to build dashboards or extract ad-hoc business insights.