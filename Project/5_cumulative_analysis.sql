/*
Purpose:
    - To calculate running totals or moving averages for key metrics.
    - To track performance over time cumulatively.
    - Useful for growth analysis or identifying long-term trends.

SQL Functions Used:
    - Window Functions: SUM() OVER(), AVG() OVER()
*/

-- Calculate the total sales per month 
-- and the running total of sales over time 
-- Yearly Running Totals
SELECT
    order_year,
    total_sales,
    SUM(total_sales) OVER (ORDER BY order_year) AS running_total_sales,
    AVG(avg_price) OVER (ORDER BY order_year) AS moving_average_price
FROM (
    SELECT 
        DATE_TRUNC('year', order_date) AS order_year,
        SUM(sales_amount) AS total_sales,
        AVG(price) AS avg_price
    FROM gold_fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY DATE_TRUNC('year', order_date)
) AS yearly_sales
ORDER BY order_year;

-- Monthly Running Totals + Moving Average

SELECT
    order_month,
    total_sales,
    SUM(total_sales) OVER (ORDER BY order_month) AS running_total_sales,
    ROUND(
        AVG(total_sales) OVER (
            ORDER BY order_month
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ), 2
    ) AS moving_avg_sales
FROM (
    SELECT 
        DATE_TRUNC('month', order_date) AS order_month,
        SUM(sales_amount) AS total_sales
    FROM gold_fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY DATE_TRUNC('month', order_date)
) AS monthly_sales
ORDER BY order_month;

-- DUAL RUNNING TOTALS (Sales + Customers)

SELECT
    DATE_TRUNC('month', order_date) AS order_month,
    SUM(sales_amount) AS monthly_sales,
    COUNT(DISTINCT customer_key) AS monthly_customers,
    SUM(SUM(sales_amount)) OVER (
        ORDER BY DATE_TRUNC('month', order_date)
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total_sales,
    SUM(COUNT(DISTINCT customer_key)) OVER (
        ORDER BY DATE_TRUNC('month', order_date)
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total_customers
FROM gold_fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY order_month;


-- DUAL MOVING AVERAGE (Sales + Customers)

SELECT
    DATE_TRUNC('month', order_date) AS order_month,
    SUM(sales_amount) AS monthly_sales,
    COUNT(DISTINCT customer_key) AS monthly_customers,
    ROUND(
        AVG(SUM(sales_amount)) OVER (
            ORDER BY DATE_TRUNC('month', order_date)
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ), 2
    ) AS moving_avg_sales,
    ROUND(
        AVG(COUNT(DISTINCT customer_key)) OVER (
            ORDER BY DATE_TRUNC('month', order_date)
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ), 2
    ) AS moving_avg_customers
FROM gold_fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY order_month;






