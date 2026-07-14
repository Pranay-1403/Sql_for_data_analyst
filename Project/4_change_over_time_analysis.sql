/*
Purpose:
    - To track trends, growth, and changes in key metrics over time.
    - For time-series analysis and identifying seasonality.
    - To measure growth or decline over specific periods.

SQL Functions Used:
    - Date Functions: DATEPART(), DATETRUNC(), FORMAT()
    - Aggregate Functions: SUM(), COUNT(), AVG()

*/

-- Analyse sales performance over time
-- DATE_TRUNC()
-- Quarterly performance
SELECT
    DATE_TRUNC('quarter', order_date) AS order_quarter,
    SUM(sales_amount) AS total_sales,
    COUNT(DISTINCT customer_key) AS total_customers,
    SUM(quantity) AS total_quantity
FROM gold_fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATE_TRUNC('quarter', order_date)
ORDER BY order_quarter;

-- Year-over-Year growth

SELECT
    DATE_TRUNC('year', order_date) AS order_year,
    SUM(sales_amount) AS total_sales,
    LAG(SUM(sales_amount)) OVER (ORDER BY DATE_TRUNC('year', order_date)) AS prev_year_sales,
    ROUND(
        (SUM(sales_amount) - LAG(SUM(sales_amount)) OVER (ORDER BY DATE_TRUNC('year', order_date))) 
        * 100.0 / LAG(SUM(sales_amount)) OVER (ORDER BY DATE_TRUNC('year', order_date)), 2
    ) AS yoy_growth_percentage
FROM gold_fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATE_TRUNC('year', order_date)
ORDER BY order_year;

-- To_CHAR()

SELECT
    TO_CHAR(order_date, 'YYYY-Mon') AS order_month,
    SUM(sales_amount) AS total_sales,
    COUNT(DISTINCT customer_key) AS total_customers,
    SUM(quantity) AS total_quantity
FROM gold_fact_sales
WHERE order_date IS NOT NULL
GROUP BY TO_CHAR(order_date, 'YYYY-Mon')
ORDER BY TO_CHAR(order_date, 'YYYY-Mon');


-- COMBINED MOVING AVERAGE TREND (Sales + Customers)


SELECT
    DATE_TRUNC('month', order_date) AS order_month,
    SUM(sales_amount) AS total_sales,
    COUNT(DISTINCT customer_key) AS total_customers,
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


-- MONTH-OVER-MONTH GROWTH (Sales + Customers)

SELECT
    DATE_TRUNC('month', order_date) AS order_month,
    SUM(sales_amount) AS total_sales,
    COUNT(DISTINCT customer_key) AS total_customers,
    LAG(SUM(sales_amount)) OVER (ORDER BY DATE_TRUNC('month', order_date)) AS prev_month_sales,
    ROUND(
        (SUM(sales_amount) - LAG(SUM(sales_amount)) OVER (ORDER BY DATE_TRUNC('month', order_date)))
        * 100.0 / LAG(SUM(sales_amount)) OVER (ORDER BY DATE_TRUNC('month', order_date)), 2
    ) AS mom_sales_growth_percentage,
    LAG(COUNT(DISTINCT customer_key)) OVER (ORDER BY DATE_TRUNC('month', order_date)) AS prev_month_customers,
    ROUND(
        (COUNT(DISTINCT customer_key) - LAG(COUNT(DISTINCT customer_key)) OVER (ORDER BY DATE_TRUNC('month', order_date)))
        * 100.0 / LAG(COUNT(DISTINCT customer_key)) OVER (ORDER BY DATE_TRUNC('month', order_date)), 2
    ) AS mom_customers_growth_percentage
FROM gold_fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY order_month;

-- ROLLING 12-MONTH CUMULATIVE SALES + CUSTOMERS

SELECT
    DATE_TRUNC('month', order_date) AS order_month,
    SUM(sales_amount) AS monthly_sales,
    COUNT(DISTINCT customer_key) AS monthly_customers,
    SUM(SUM(sales_amount)) OVER (
        ORDER BY DATE_TRUNC('month', order_date)
        ROWS BETWEEN 11 PRECEDING AND CURRENT ROW
    ) AS rolling_12m_sales,
    SUM(COUNT(DISTINCT customer_key)) OVER (
        ORDER BY DATE_TRUNC('month', order_date)
        ROWS BETWEEN 11 PRECEDING AND CURRENT ROW
    ) AS rolling_12m_customers
FROM gold_fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY order_month;

