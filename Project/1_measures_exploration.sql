/*

Purpose:
    - To calculate aggregated metrics (e.g., totals, averages) for quick insights.
    - To identify overall trends or spot anomalies.

SQL Functions Used:
    - COUNT(), SUM(), AVG()

*/

-- Find the Total Sales

SELECT SUM(sales_amount) AS Total_sales
FROM gold_fact_sales;

-- Find how many items are sold

SELECT  SUM(quantity) AS Total_items_sold
FROM gold_fact_sales;

-- Find the Total number of Orders

SELECT COUNT(order_number) AS Total_Num_Of_Orders
FROM gold_fact_sales;

-- Find the Total number of Products

SELECT COUNT(product_number) AS Total_Num_of_Products
FROM gold_dim_products;

-- Find the Total number of Customers

SELECT COUNT(customer_key) AS Total_Customers
FROM gold_dim_customers;

-- Find the Total number of Customers that has placed an Order
SELECT COUNT(DISTINCT customer_key) AS Total_Customers
FROM gold_fact_sales;

-- TO Generate a Report that shows all key metrics of the Business

SELECT 'Total Sales' AS measure_name, SUM(sales_amount) AS measure_value FROM gold_fact_sales
UNION ALL
SELECT 'Total Quantity', SUM(quantity) FROM gold_fact_sales
UNION ALL
SELECT 'Average Price', AVG(price) FROM gold_fact_sales
UNION ALL
SELECT 'Total Orders', COUNT(DISTINCT order_number) FROM gold_fact_sales
UNION ALL
SELECT 'Total Products', COUNT(DISTINCT product_number) FROM gold_dim_products
UNION ALL
SELECT 'Total Customers', COUNT(customer_key) FROM gold_dim_customers
UNION ALL
SELECT 'Active Customers', COUNT(DISTINCT customer_key) FROM gold_fact_sales
UNION ALL
SELECT 'Customer Activity Ratio', 
       CAST(COUNT(DISTINCT customer_key) AS FLOAT) / 
       (SELECT COUNT(customer_key) FROM gold_dim_customers) 
FROM gold_fact_sales
UNION ALL
SELECT 'Average Order Value', 
       SUM(sales_amount) / COUNT(DISTINCT order_number) 
FROM gold_fact_sales;





