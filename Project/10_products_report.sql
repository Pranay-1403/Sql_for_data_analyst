/*

Purpose:
    - This report consolidates key product metrics and behaviors.

Highlights:
    1. Gathers essential fields such as product name, category, subcategory, and cost.
    2. Segments products by revenue to identify High-Performers, Mid-Range, or Low-Performers.
    3. Aggregates product-level metrics:
       - total orders
       - total sales
       - total quantity sold
       - total customers (unique)
       - lifespan (in months)
    4. Calculates valuable KPIs:
       - recency (months since last sale)
       - average order revenue (AOR)
       - average monthly revenue
*/


-- Create Report: gold.report_products

DROP VIEW IF EXISTS gold.report_products;

CREATE VIEW gold.report_products AS
WITH base_query AS (
    SELECT
        fa.order_number,
        fa.order_date,
        fa.sales_amount,
        fa.quantity,
        gp.product_key,
        gp.product_name,
        gp.category,
        gp.subcategory,
        gp.cost,
        fa.customer_key
    FROM gold_fact_sales fa
    LEFT JOIN gold_dim_products gp
        ON fa.product_key = gp.product_key
    WHERE fa.order_date IS NOT NULL
),
product_aggregations AS (
    SELECT
        product_key,
        product_name,
        category,
        subcategory,
        cost,
        EXTRACT(YEAR FROM AGE(MAX(order_date), MIN(order_date))) * 12
          + EXTRACT(MONTH FROM AGE(MAX(order_date), MIN(order_date))) AS lifespan,
        MAX(order_date) AS last_sale_date,
        COUNT(DISTINCT order_number) AS total_orders,
        COUNT(DISTINCT customer_key) AS total_customers,
        SUM(sales_amount) AS total_sales,
        SUM(quantity) AS total_quantity,
        ROUND(AVG(sales_amount::NUMERIC / NULLIF(quantity, 0)), 1) AS avg_selling_price
    FROM base_query
    GROUP BY
        product_key,
        product_name,
        category,
        subcategory,
        cost
)
SELECT 
    product_key,
    product_name,
    category,
    subcategory,
    cost,
    last_sale_date,
    EXTRACT(MONTH FROM AGE(CURRENT_DATE, last_sale_date)) AS recency_in_months,
    CASE
        WHEN total_sales > 50000 THEN 'High-Performer'
        WHEN total_sales >= 10000 THEN 'Mid-Range'
        ELSE 'Low-Performer'
    END AS product_segment,
    lifespan,
    total_orders,
    total_sales,
    total_quantity,
    total_customers,
    avg_selling_price,
    CASE 
        WHEN total_orders = 0 THEN 0
        ELSE total_sales / total_orders
    END AS avg_order_revenue,
    CASE
        WHEN lifespan = 0 THEN total_sales
        ELSE total_sales / lifespan
    END AS avg_monthly_revenue
FROM product_aggregations;


SELECT *
FROM gold.report_products


-- PRODUCT YEAR-OVER-YEAR GROWTH

WITH yearly_product_sales AS (
    SELECT
        gp.product_key,
        gp.product_name,
        EXTRACT(YEAR FROM fa.order_date) AS order_year,
        SUM(fa.sales_amount) AS yearly_sales
    FROM gold_fact_sales fa
    LEFT JOIN gold_dim_products gp
        ON fa.product_key = gp.product_key
    WHERE fa.order_date IS NOT NULL
    GROUP BY gp.product_key, gp.product_name, EXTRACT(YEAR FROM fa.order_date)
)
SELECT
    product_key,
    product_name,
    order_year,
    yearly_sales,
    LAG(yearly_sales) OVER (PARTITION BY product_key ORDER BY order_year) AS prev_year_sales,
    yearly_sales - LAG(yearly_sales) OVER (PARTITION BY product_key ORDER BY order_year) AS diff_py,
    ROUND(
        (yearly_sales - LAG(yearly_sales) OVER (PARTITION BY product_key ORDER BY order_year)) 
        * 100.0 / NULLIF(LAG(yearly_sales) OVER (PARTITION BY product_key ORDER BY order_year), 0), 2
    ) AS yoy_growth_percentage,
    CASE 
        WHEN yearly_sales - LAG(yearly_sales) OVER (PARTITION BY product_key ORDER BY order_year) > 0 THEN 'Increase'
        WHEN yearly_sales - LAG(yearly_sales) OVER (PARTITION BY product_key ORDER BY order_year) < 0 THEN 'Decrease'
        ELSE 'No Change'
    END AS yoy_trend
FROM yearly_product_sales
ORDER BY product_name, order_year;


