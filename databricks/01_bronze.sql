-- Databricks notebook source
-- MAGIC %md
-- MAGIC # 1. Bronze: load the CSV files exactly as they arrive (all text)

-- COMMAND ----------

USE CATALOG workspace;

-- COMMAND ----------

CREATE OR REPLACE TABLE store_bronze.customer AS
SELECT *, current_timestamp() AS loaded_at
FROM read_files('/Volumes/workspace/store_bronze/raw/customer.csv',
                format => 'csv', header => true, inferColumnTypes => false);

-- COMMAND ----------

CREATE OR REPLACE TABLE store_bronze.customer_phone AS
SELECT *, current_timestamp() AS loaded_at
FROM read_files('/Volumes/workspace/store_bronze/raw/customer_phone.csv',
                format => 'csv', header => true, inferColumnTypes => false);

-- COMMAND ----------

CREATE OR REPLACE TABLE store_bronze.address AS
SELECT *, current_timestamp() AS loaded_at
FROM read_files('/Volumes/workspace/store_bronze/raw/address.csv',
                format => 'csv', header => true, inferColumnTypes => false);

-- COMMAND ----------

CREATE OR REPLACE TABLE store_bronze.category AS
SELECT *, current_timestamp() AS loaded_at
FROM read_files('/Volumes/workspace/store_bronze/raw/category.csv',
                format => 'csv', header => true, inferColumnTypes => false);

-- COMMAND ----------

CREATE OR REPLACE TABLE store_bronze.product AS
SELECT *, current_timestamp() AS loaded_at
FROM read_files('/Volumes/workspace/store_bronze/raw/product.csv',
                format => 'csv', header => true, inferColumnTypes => false);

-- COMMAND ----------

CREATE OR REPLACE TABLE store_bronze.orders AS
SELECT *, current_timestamp() AS loaded_at
FROM read_files('/Volumes/workspace/store_bronze/raw/orders.csv',
                format => 'csv', header => true, inferColumnTypes => false);

-- COMMAND ----------

CREATE OR REPLACE TABLE store_bronze.order_item AS
SELECT *, current_timestamp() AS loaded_at
FROM read_files('/Volumes/workspace/store_bronze/raw/order_item.csv',
                format => 'csv', header => true, inferColumnTypes => false);

-- COMMAND ----------

CREATE OR REPLACE TABLE store_bronze.payment AS
SELECT *, current_timestamp() AS loaded_at
FROM read_files('/Volumes/workspace/store_bronze/raw/payment.csv',
                format => 'csv', header => true, inferColumnTypes => false);
