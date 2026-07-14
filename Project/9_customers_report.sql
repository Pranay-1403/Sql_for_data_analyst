/*

Purpose:
    - This report consolidates key customer metrics and behaviors

Highlights:
    1. Gathers essential fields such as names, ages, and transaction details.
	2. Segments customers into categories (VIP, Regular, New) and age groups.
    3. Aggregates customer-level metrics:
	   - total orders
	   - total sales
	   - total quantity purchased
	   - total products
	   - lifespan (in months)
    4. Calculates valuable KPIs:
	    - recency (months since last order)
		- average order value
		- average monthly spend
*/

-- Create Report: gold.report_customers

CREATE SCHEMA gold;


DROP VIEW IF EXISTS gold.report_customers;

CREATE VIEW gold.report_customers AS
WITH base_query AS (
    SELECT
        fa.order_number,
        fa.product_key,
        fa.order_date,
        fa.sales_amount,
        fa.quantity,
        gc.customer_key,
        gc.customer_number,
        CONCAT(gc.first_name, ' ', gc.last_name) AS customer_name,
        EXTRACT(YEAR FROM AGE(CURRENT_DATE, gc.birthdate)) AS age
    FROM gold_fact_sales fa
    LEFT JOIN gold_dim_customers gc
        ON gc.customer_key = fa.customer_key
    WHERE fa.order_date IS NOT NULL
),
customer_aggregation AS (
    SELECT 
        customer_key,
        customer_number,
        customer_name,
        age,
        COUNT(DISTINCT order_number) AS total_orders,
        SUM(sales_amount) AS total_sales,
        SUM(quantity) AS total_quantity,
        COUNT(DISTINCT product_key) AS total_products,
        MAX(order_date) AS last_order_date,
        EXTRACT(YEAR FROM AGE(MAX(order_date), MIN(order_date))) * 12
          + EXTRACT(MONTH FROM AGE(MAX(order_date), MIN(order_date))) AS lifespan
    FROM base_query
    GROUP BY 
        customer_key,
        customer_number,
        customer_name,
        age
)
SELECT
    customer_key,
    customer_number,
    customer_name,
    age,
    CASE 
        WHEN age < 20 THEN 'Under 20'
        WHEN age BETWEEN 20 AND 29 THEN '20-29'
        WHEN age BETWEEN 30 AND 39 THEN '30-39'
        WHEN age BETWEEN 40 AND 49 THEN '40-49'
        ELSE '50 and above'
    END AS age_group,
    CASE 
        WHEN lifespan >= 12 AND total_sales > 5000 THEN 'VIP'
        WHEN lifespan >= 12 AND total_sales <= 5000 THEN 'Regular'
        ELSE 'New'
    END AS customer_segment,
    last_order_date,
    EXTRACT(MONTH FROM AGE(CURRENT_DATE, last_order_date)) AS recency,
    total_orders,
    total_sales,
    total_quantity,
    total_products,
    lifespan,
    CASE WHEN total_orders = 0 THEN 0
         ELSE total_sales / total_orders
    END AS avg_order_value,
    CASE WHEN lifespan = 0 THEN total_sales
         ELSE total_sales / lifespan
    END AS avg_monthly_spend
FROM customer_aggregation;





SELECT *
FROM gold.report_customers;


-- Example use case
SELECT 
age_group,
COUNT(customer_number) AS Total_Customers,
SUM(total_sales) AS Total_Sales
FROM gold.report_customers
GROUP BY  age_group;

SELECT 
customer_segment,
COUNT(customer_number) AS Total_Customers,
SUM(total_sales) AS Total_Sales
FROM gold.report_customers
GROUP BY  customer_segment;


-- CUSTOMER YEAR-OVER-YEAR GROWTH

WITH yearly_customer_sales AS (
    SELECT
        gc.customer_key,
        EXTRACT(YEAR FROM fa.order_date) AS order_year,
        SUM(fa.sales_amount) AS yearly_sales
    FROM gold_fact_sales fa
    LEFT JOIN gold_dim_customers gc
        ON fa.customer_key = gc.customer_key
    WHERE fa.order_date IS NOT NULL
    GROUP BY gc.customer_key, EXTRACT(YEAR FROM fa.order_date)
)
SELECT
    customer_key,
    order_year,
    yearly_sales,
    LAG(yearly_sales) OVER (PARTITION BY customer_key ORDER BY order_year) AS prev_year_sales,
    yearly_sales - LAG(yearly_sales) OVER (PARTITION BY customer_key ORDER BY order_year) AS diff_py,
    ROUND(
        (yearly_sales - LAG(yearly_sales) OVER (PARTITION BY customer_key ORDER BY order_year)) 
        * 100.0 / NULLIF(LAG(yearly_sales) OVER (PARTITION BY customer_key ORDER BY order_year), 0), 2
    ) AS yoy_growth_percentage,
    CASE 
        WHEN yearly_sales - LAG(yearly_sales) OVER (PARTITION BY customer_key ORDER BY order_year) > 0 THEN 'Increase'
        WHEN yearly_sales - LAG(yearly_sales) OVER (PARTITION BY customer_key ORDER BY order_year) < 0 THEN 'Decrease'
        ELSE 'No Change'
    END AS yoy_trend
FROM yearly_customer_sales
ORDER BY customer_key, order_year;




