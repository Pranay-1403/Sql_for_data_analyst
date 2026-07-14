/*
Purpose:
    - To compare performance or metrics across dimensions or time periods.
    - To evaluate differences between categories.
    - Useful for A/B testing or regional comparisons.

SQL Functions Used:
    - SUM(), AVG(): Aggregates values for comparison.
    - Window Functions: SUM() OVER() for total calculations.
*/


-- Which categories contribute the most to overall sales?

WITH category_sales AS (
    SELECT
        gp.category,
        SUM(fa.sales_amount) AS total_sales
    FROM gold_fact_sales fa
    LEFT JOIN gold_dim_products gp
        ON gp.product_key = fa.product_key
    GROUP BY gp.category
)
SELECT
    category,
    total_sales,
    SUM(total_sales) OVER () AS overall_sales,
    ROUND( (total_sales::NUMERIC / SUM(total_sales) OVER ()) * 100, 2 ) AS percentage_of_total
FROM category_sales
ORDER BY total_sales DESC;

-- CATEGORY CONTRIBUTION BY YEAR

WITH yearly_category_sales AS (
    SELECT
        EXTRACT(YEAR FROM fa.order_date) AS order_year,
        gp.category,
        SUM(fa.sales_amount) AS total_sales
    FROM gold_fact_sales fa
    LEFT JOIN gold_dim_products gp
        ON gp.product_key = fa.product_key
    WHERE fa.order_date IS NOT NULL
    GROUP BY EXTRACT(YEAR FROM fa.order_date), gp.category
)
SELECT
    order_year,
    category,
    total_sales,
    SUM(total_sales) OVER (PARTITION BY order_year) AS yearly_total_sales,
    ROUND((total_sales::NUMERIC / SUM(total_sales) OVER (PARTITION BY order_year)) * 100, 2) AS percentage_of_year
FROM yearly_category_sales
ORDER BY order_year, total_sales DESC;


-- REGIONAL CATEGORY COMPARISON

WITH regional_category_sales AS (
    SELECT
        gc.country,
        gp.category,
        SUM(fa.sales_amount) AS total_sales
    FROM gold_fact_sales fa
    LEFT JOIN gold_dim_products gp
        ON gp.product_key = fa.product_key
    LEFT JOIN gold_dim_customers gc
        ON fa.customer_key = gc.customer_key
    WHERE gc.country IS NOT NULL
    GROUP BY gc.country, gp.category
)
SELECT
    country,
    category,
    total_sales,
    SUM(total_sales) OVER (PARTITION BY country) AS country_total_sales,
    ROUND((total_sales::NUMERIC / SUM(total_sales) OVER (PARTITION BY country)) * 100, 2) AS percentage_of_country
FROM regional_category_sales
ORDER BY country, total_sales DESC;

-- YEAR-OVER-YEAR REGIONAL CATEGORY GROWTH

WITH yearly_region_category_sales AS (
    SELECT
        EXTRACT(YEAR FROM fa.order_date) AS order_year,
        gc.country,
        gp.category,
        SUM(fa.sales_amount) AS current_sales
    FROM gold_fact_sales fa
    LEFT JOIN gold_dim_products gp
        ON gp.product_key = fa.product_key
    LEFT JOIN gold_dim_customers gc
        ON fa.customer_key = gc.customer_key
    WHERE fa.order_date IS NOT NULL
      AND gp.category IS NOT NULL
      AND gc.country IS NOT NULL
    GROUP BY EXTRACT(YEAR FROM fa.order_date), gc.country, gp.category
)
SELECT
    order_year,
    country,
    category,
    current_sales,
    LAG(current_sales) OVER (
        PARTITION BY country, category 
        ORDER BY order_year
    ) AS prev_year_sales,
    current_sales - LAG(current_sales) OVER (
        PARTITION BY country, category 
        ORDER BY order_year
    ) AS diff_py,
    ROUND(
        (current_sales - LAG(current_sales) OVER (
            PARTITION BY country, category 
            ORDER BY order_year
        )) * 100.0 / NULLIF(LAG(current_sales) OVER (
            PARTITION BY country, category 
            ORDER BY order_year
        ), 0), 2
    ) AS yoy_growth_percentage,
    CASE 
        WHEN current_sales - LAG(current_sales) OVER (
            PARTITION BY country, category 
            ORDER BY order_year
        ) > 0 THEN 'Increase'
        WHEN current_sales - LAG(current_sales) OVER (
            PARTITION BY country, category 
            ORDER BY order_year
        ) < 0 THEN 'Decrease'
        ELSE 'No Change'
    END AS yoy_trend
FROM yearly_region_category_sales
ORDER BY country, category, order_year;



