-- Databricks notebook source
-- MAGIC %md
-- MAGIC # 3. Gold: star schema for Power BI (1 fact table, 4 dimensions)

-- COMMAND ----------

USE CATALOG workspace;

-- COMMAND ----------

CREATE OR REPLACE TABLE store_gold.dim_date AS
SELECT CAST(EXTRACT(YEAR FROM d) * 10000 + EXTRACT(MONTH FROM d) * 100 + EXTRACT(DAY FROM d) AS INT) AS date_key,
       d AS date,
       CAST(EXTRACT(YEAR FROM d) AS INT) AS year,
       CAST(EXTRACT(QUARTER FROM d) AS INT) AS quarter,
       CAST(EXTRACT(MONTH FROM d) AS INT) AS month_no,
       date_format(d, 'MMM') AS month_name
FROM (SELECT explode(sequence(DATE'2025-01-01', DATE'2026-12-31', INTERVAL 1 DAY)) AS d) AS days;

-- COMMAND ----------

-- Email and phone are left out on purpose: reports don't need personal contact details.
CREATE OR REPLACE TABLE store_gold.dim_customer AS
SELECT customer_id AS customer_key,
       CONCAT(first_name, ' ', last_name) AS customer_name,
       CAST(created_at AS DATE) AS signup_date
FROM store_silver.customer;

-- COMMAND ----------

-- product + category + parent category are flattened into one table.
CREATE OR REPLACE TABLE store_gold.dim_product AS
SELECT p.product_id AS product_key,
       p.name AS product_name,
       c.name AS category,
       COALESCE(parent.name, c.name) AS department,
       p.price AS list_price
FROM store_silver.product p
JOIN store_silver.category c ON c.category_id = p.category_id
LEFT JOIN store_silver.category parent ON parent.category_id = c.parent_id;

-- COMMAND ----------

CREATE OR REPLACE TABLE store_gold.dim_city AS
SELECT CAST(ROW_NUMBER() OVER (ORDER BY city) AS INT) AS city_key, city
FROM (SELECT DISTINCT city FROM store_silver.address) AS cities;

-- COMMAND ----------

-- Grain: one row per product per order.
CREATE OR REPLACE TABLE store_gold.fact_sales AS
SELECT oi.order_id,
       CAST(EXTRACT(YEAR FROM o.order_date) * 10000 + EXTRACT(MONTH FROM o.order_date) * 100
            + EXTRACT(DAY FROM o.order_date) AS INT) AS date_key,
       o.customer_id AS customer_key,
       oi.product_id AS product_key,
       dc.city_key,
       o.status,
       COALESCE(pay.method, 'UNPAID') AS payment_method,
       oi.quantity,
       oi.unit_price,
       CAST(oi.quantity * oi.unit_price AS DECIMAL(12,2)) AS sales_amount
FROM store_silver.order_item oi
JOIN store_silver.orders o ON o.order_id = oi.order_id
JOIN store_silver.address a ON a.customer_id = o.customer_id AND a.address_no = o.address_no
JOIN store_gold.dim_city dc ON dc.city = a.city
LEFT JOIN store_silver.payment pay ON pay.order_id = o.order_id;
