-- Databricks notebook source
-- MAGIC %md
-- MAGIC # 0. Setup: schemas and an upload folder

-- COMMAND ----------

USE CATALOG workspace;  -- change this if your catalog has another name

-- COMMAND ----------

CREATE SCHEMA IF NOT EXISTS store_bronze;

-- COMMAND ----------

CREATE SCHEMA IF NOT EXISTS store_silver;

-- COMMAND ----------

CREATE SCHEMA IF NOT EXISTS store_gold;

-- COMMAND ----------

-- After this runs, upload the 8 CSV files from data/raw into this volume.
CREATE VOLUME IF NOT EXISTS store_bronze.raw;
