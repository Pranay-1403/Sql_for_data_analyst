/*
Purpose:
    - To rank items (e.g., products, customers) based on performance or other metrics.
    - To identify top performers or laggards.

SQL Functions Used:
    - Window Ranking Functions: DENSE_RANK(), ROW_NUMBER()
    - Clauses: GROUP BY, ORDER BY
*/

-- PRODUCT RANKINGS

-- Top 5 products generating the highest revenue (simple LIMIT)

SELECT
    pro.product_name,
    SUM(fa.sales_amount) AS total_revenue
FROM gold_fact_sales fa
LEFT JOIN gold_dim_products pro
    ON fa.product_key = pro.product_key
GROUP BY pro.product_name
ORDER BY total_revenue DESC
LIMIT 5;

-- Top 5 products using DENSE_RANK (handles ties fairly)

SELECT *
FROM (
    SELECT
        pro.product_name,
        SUM(fa.sales_amount) AS total_revenue,
        DENSE_RANK() OVER (ORDER BY SUM(fa.sales_amount) DESC) AS rank_products
    FROM gold_fact_sales fa
    LEFT JOIN gold_dim_products pro
        ON pro.product_key = fa.product_key
    GROUP BY pro.product_name
) AS ranked_products
WHERE rank_products <= 5
ORDER BY rank_products, total_revenue DESC;

-- Bottom 5 products (worst performers by revenue)
SELECT 
    pro.product_name,
    SUM(fa.sales_amount) AS total_revenue
FROM gold_fact_sales fa
LEFT JOIN gold_dim_products pro
    ON fa.product_key = pro.product_key
GROUP BY pro.product_name
ORDER BY total_revenue ASC
LIMIT 5;

-- CUSTOMER RANKINGS

-- Top 10 customers by revenue

SELECT 
    gc.customer_key,
    gc.first_name,
    gc.last_name,
    SUM(fa.sales_amount) AS total_revenue
FROM gold_fact_sales fa
LEFT JOIN gold_dim_customers gc
    ON fa.customer_key = gc.customer_key
GROUP BY gc.customer_key, gc.first_name, gc.last_name
ORDER BY total_revenue DESC
LIMIT 10;

-- 3 customers with the fewest orders (ROW_NUMBER ASC)

SELECT *
FROM (
    SELECT
        gc.customer_key,
        gc.first_name,
        gc.last_name,
        COUNT(DISTINCT fa.order_number) AS total_orders,
        ROW_NUMBER() OVER (ORDER BY COUNT(DISTINCT fa.order_number) ASC) AS row_num
    FROM gold_fact_sales fa
    LEFT JOIN gold_dim_customers gc
        ON gc.customer_key = fa.customer_key
    GROUP BY gc.customer_key, gc.first_name, gc.last_name
) AS ranked_customers
WHERE row_num <= 3
ORDER BY row_num;

-- Top 10 customers with the most orders (ROW_NUMBER DESC)

SELECT *
FROM (
    SELECT
        gc.customer_key,
        gc.first_name,
        gc.last_name,
        COUNT(DISTINCT fa.order_number) AS total_orders,
        ROW_NUMBER() OVER (ORDER BY COUNT(DISTINCT fa.order_number) DESC) AS row_num
    FROM gold_fact_sales fa
    LEFT JOIN gold_dim_customers gc
        ON gc.customer_key = fa.customer_key
    GROUP BY gc.customer_key, gc.first_name, gc.last_name
) AS ranked_customers
WHERE row_num <= 10
ORDER BY row_num;


-- CATEGORY RANKINGS

-- Top product categories by revenue using DENSE_RANK

SELECT *
FROM (
    SELECT
        gdp.category,
        SUM(fa.sales_amount) AS total_revenue,
        DENSE_RANK() OVER (ORDER BY SUM(fa.sales_amount) DESC) AS rank_categories
    FROM gold_fact_sales fa
    LEFT JOIN gold_dim_products gdp
        ON fa.product_key = gdp.product_key
    WHERE gdp.category IS NOT NULL
    GROUP BY gdp.category
) AS ranked_categories
WHERE rank_categories <= 5
ORDER BY rank_categories, total_revenue DESC;
