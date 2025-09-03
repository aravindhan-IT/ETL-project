------------------------------------------------------------
-- 1. Top 10 Highest Revenue Generating Products
------------------------------------------------------------
SELECT TOP 10 
       product_id, 
       SUM(sale_price) AS total_revenue
FROM df_orders
GROUP BY product_id
ORDER BY total_revenue DESC;


------------------------------------------------------------
-- 2. Top 5 Highest Selling Products in Each Region
------------------------------------------------------------
WITH cte AS (
    SELECT region,
           product_id,
           SUM(sale_price) AS total_sales
    FROM df_orders
    GROUP BY region, product_id
)
SELECT *
FROM (
    SELECT ROW_NUMBER() OVER (PARTITION BY region ORDER BY total_sales DESC) AS row_num,
           *
    FROM cte
) ranked
WHERE row_num <= 5;


------------------------------------------------------------
-- 3. Month-over-Month Sales Growth Comparison (2022 vs 2023)
------------------------------------------------------------
WITH cte AS (
    SELECT YEAR(order_date)  AS order_year,
           MONTH(order_date) AS order_month,
           SUM(sale_price)   AS total_sales
    FROM df_orders
    GROUP BY YEAR(order_date), MONTH(order_date)
)
SELECT order_month,
       SUM(CASE WHEN order_year = 2022 THEN total_sales ELSE 0 END) AS sales_2022,
       SUM(CASE WHEN order_year = 2023 THEN total_sales ELSE 0 END) AS sales_2023
FROM cte
GROUP BY order_month
ORDER BY order_month;


------------------------------------------------------------
-- 4. Month with Highest Sales for Each Category
------------------------------------------------------------
WITH cte AS (
    SELECT category,
           FORMAT(order_date, 'yyyyMM') AS sales_month,
           SUM(sale_price) AS total_sales
    FROM df_orders
    GROUP BY category, FORMAT(order_date, 'yyyyMM')
)
SELECT category,
       sales_month,
       total_sales
FROM (
    SELECT category,
           sales_month,
           total_sales,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY total_sales DESC) AS rn
    FROM cte
) ranked
WHERE rn = 1;


------------------------------------------------------------
-- 5. Sub-category with Highest Profit Growth (2023 vs 2022)
------------------------------------------------------------
WITH cte AS (
    SELECT sub_category,
           YEAR(order_date) AS order_year,
           SUM(sale_price)  AS total_sales
    FROM df_orders
    GROUP BY sub_category, YEAR(order_date)
),
cte2 AS (
    SELECT sub_category,
           SUM(CASE WHEN order_year = 2022 THEN total_sales ELSE 0 END) AS sales_2022,
           SUM(CASE WHEN order_year = 2023 THEN total_sales ELSE 0 END) AS sales_2023
    FROM cte
    GROUP BY sub_category
)
SELECT TOP 1 *,
       (sales_2023 - sales_2022) * 100.0 / sales_2022 AS growth_percentage
FROM cte2
ORDER BY growth_percentage DESC;
