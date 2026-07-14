/*
Purpose:
    - To group data into meaningful categories for targeted insights.
    - For customer segmentation, product categorization, or regional analysis.

SQL Functions Used:
    - CASE: Defines custom segmentation logic.
    - GROUP BY: Groups data into segments.
*/

-- Segment products into cost ranges and count how many products fall into each segment


WITH product_segments AS (
    SELECT
        product_key,
        product_name,
        cost,
        CASE 
            WHEN cost < 100 THEN 'Below 100'
            WHEN cost BETWEEN 100 AND 500 THEN '100-500'
            WHEN cost BETWEEN 500 AND 1000 THEN '500-1000'
            ELSE 'Above 1000'
        END AS cost_range
    FROM gold_dim_products
)
SELECT 
    cost_range,
    COUNT(product_key) AS total_products
FROM product_segments
GROUP BY cost_range
ORDER BY total_products DESC;

/*Group customers into three segments based on their spending behavior:
	- VIP: Customers with at least 12 months of history and spending more than €5,000.
	- Regular: Customers with at least 12 months of history but spending €5,000 or less.
	- New: Customers with a lifespan less than 12 months.
And find the total number of customers by each group
*/


WITH customer_spending AS (
    SELECT
        gc.customer_key,
        SUM(fa.sales_amount) AS total_spending,
        MIN(fa.order_date) AS first_order,
        MAX(fa.order_date) AS last_order,
        EXTRACT(YEAR FROM AGE(MAX(fa.order_date), MIN(fa.order_date))) * 12
          + EXTRACT(MONTH FROM AGE(MAX(fa.order_date), MIN(fa.order_date))) AS lifespan
    FROM gold_fact_sales fa
    LEFT JOIN gold_dim_customers gc
        ON fa.customer_key = gc.customer_key
    GROUP BY gc.customer_key
)
SELECT 
    customer_segment,
    COUNT(customer_key) AS total_customers
FROM (
    SELECT 
        customer_key,
        CASE 
            WHEN lifespan >= 12 AND total_spending > 5000 THEN 'VIP'
            WHEN lifespan >= 12 AND total_spending <= 5000 THEN 'Regular'
            ELSE 'New'
        END AS customer_segment
    FROM customer_spending
) AS segmented_customers
GROUP BY customer_segment
ORDER BY total_customers DESC;


-- REGIONAL SEGMENTATION (Customers by Region)

WITH region_sales AS (
    SELECT
        gc.country,
        gc.customer_key,
        SUM(fa.sales_amount) AS total_spending
    FROM gold_fact_sales fa
    LEFT JOIN gold_dim_customers gc
        ON fa.customer_key = gc.customer_key
    WHERE gc.country IS NOT NULL
    GROUP BY gc.country, gc.customer_key
)
SELECT
    country,
    COUNT(DISTINCT customer_key) AS total_customers,
    SUM(total_spending) AS total_sales,
    ROUND(AVG(total_spending), 2) AS avg_spending_per_customer
FROM region_sales
GROUP BY country
ORDER BY total_sales DESC;

-- CUSTOMER LOYALTY SEGMENTATION

WITH customer_orders AS (
    SELECT
        gc.customer_key,
        COUNT(DISTINCT fa.order_date) AS total_orders
    FROM gold_fact_sales fa
    LEFT JOIN gold_dim_customers gc
        ON fa.customer_key = gc.customer_key
    GROUP BY gc.customer_key
)
SELECT
    loyalty_segment,
    COUNT(customer_key) AS total_customers
FROM (
    SELECT
        customer_key,
        CASE
            WHEN total_orders = 1 THEN 'One-time'
            WHEN total_orders BETWEEN 2 AND 5 THEN 'Occasional'
            ELSE 'Frequent'
        END AS loyalty_segment
    FROM customer_orders
) AS segmented_loyalty
GROUP BY loyalty_segment
ORDER BY total_customers DESC;
