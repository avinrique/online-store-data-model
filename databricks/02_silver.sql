-- Databricks notebook source
-- MAGIC %md
-- MAGIC # 2. Silver: correct types, tidy text, repeated rows removed. Same 8 tables as the ER model.

-- COMMAND ----------

USE CATALOG workspace;

-- COMMAND ----------

CREATE OR REPLACE TABLE store_silver.customer AS
SELECT DISTINCT
       CAST(customer_id AS INT) AS customer_id, TRIM(first_name) AS first_name, TRIM(last_name) AS last_name,
       LOWER(TRIM(email)) AS email, CAST(created_at AS TIMESTAMP) AS created_at
FROM store_bronze.customer;

-- COMMAND ----------

CREATE OR REPLACE TABLE store_silver.customer_phone AS
SELECT DISTINCT
       CAST(customer_id AS INT) AS customer_id, TRIM(phone) AS phone
FROM store_bronze.customer_phone;

-- COMMAND ----------

CREATE OR REPLACE TABLE store_silver.address AS
SELECT DISTINCT
       CAST(customer_id AS INT) AS customer_id, CAST(address_no AS INT) AS address_no, TRIM(street) AS street,
       INITCAP(TRIM(city)) AS city, TRIM(pincode) AS pincode
FROM store_bronze.address;

-- COMMAND ----------

CREATE OR REPLACE TABLE store_silver.category AS
SELECT DISTINCT
       CAST(category_id AS INT) AS category_id, TRIM(name) AS name, CAST(NULLIF(parent_id, '') AS INT) AS parent_id
FROM store_bronze.category;

-- COMMAND ----------

CREATE OR REPLACE TABLE store_silver.product AS
SELECT DISTINCT
       CAST(product_id AS INT) AS product_id, TRIM(name) AS name, CAST(price AS DECIMAL(10,2)) AS price,
       CAST(stock_qty AS INT) AS stock_qty, image_key, CAST(category_id AS INT) AS category_id
FROM store_bronze.product;

-- COMMAND ----------

CREATE OR REPLACE TABLE store_silver.orders AS
SELECT DISTINCT
       CAST(order_id AS INT) AS order_id, CAST(order_date AS TIMESTAMP) AS order_date, UPPER(TRIM(status)) AS status,
       CAST(customer_id AS INT) AS customer_id, CAST(address_no AS INT) AS address_no
FROM store_bronze.orders;

-- COMMAND ----------

CREATE OR REPLACE TABLE store_silver.order_item AS
SELECT DISTINCT
       CAST(order_id AS INT) AS order_id, CAST(product_id AS INT) AS product_id,
       CAST(quantity AS INT) AS quantity, CAST(unit_price AS DECIMAL(10,2)) AS unit_price
FROM store_bronze.order_item;

-- COMMAND ----------

CREATE OR REPLACE TABLE store_silver.payment AS
SELECT DISTINCT
       CAST(payment_id AS INT) AS payment_id, CAST(order_id AS INT) AS order_id, UPPER(TRIM(method)) AS method,
       CAST(amount AS DECIMAL(10,2)) AS amount, CAST(paid_at AS TIMESTAMP) AS paid_at
FROM store_bronze.payment;
