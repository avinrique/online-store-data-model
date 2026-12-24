-- Databricks notebook source
-- MAGIC %md
-- MAGIC # 4. Checks: every bad_rows value should be 0

-- COMMAND ----------

USE CATALOG workspace;

-- COMMAND ----------

SELECT 'repeated order lines' AS check_name, COUNT(*) AS bad_rows
FROM (SELECT order_id, product_key FROM store_gold.fact_sales GROUP BY order_id, product_key HAVING COUNT(*) > 1) AS x
UNION ALL
SELECT 'order lines lost or added between silver and gold',
       ABS((SELECT COUNT(*) FROM store_silver.order_item) - (SELECT COUNT(*) FROM store_gold.fact_sales))
UNION ALL
SELECT 'sales without a matching dimension row', COUNT(*)
FROM store_gold.fact_sales f
LEFT JOIN store_gold.dim_date d ON d.date_key = f.date_key
LEFT JOIN store_gold.dim_customer c ON c.customer_key = f.customer_key
LEFT JOIN store_gold.dim_product p ON p.product_key = f.product_key
WHERE d.date_key IS NULL OR c.customer_key IS NULL OR p.product_key IS NULL
UNION ALL
SELECT 'payments that differ from the order total', COUNT(*)
FROM store_silver.payment p
JOIN (SELECT order_id, SUM(sales_amount) AS total FROM store_gold.fact_sales GROUP BY order_id) AS t
  ON t.order_id = p.order_id
WHERE p.amount <> t.total;

-- COMMAND ----------

-- Use these figures to confirm the Power BI report.
SELECT d.year,
       SUM(f.sales_amount) AS total_sales,
       COUNT(DISTINCT f.order_id) AS total_orders,
       SUM(f.quantity) AS units_sold
FROM store_gold.fact_sales f
JOIN store_gold.dim_date d ON d.date_key = f.date_key
WHERE f.status <> 'CANCELLED'
GROUP BY d.year
ORDER BY d.year;
