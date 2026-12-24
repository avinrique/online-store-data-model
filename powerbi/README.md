# Power BI report

Power BI Desktop runs only on Windows. On a Mac, use a Windows PC or a Windows virtual machine.

## 1. Connect

1. In Databricks, open **SQL Warehouses**, choose the warehouse, then **Connection details**. Note the *Server hostname* and *HTTP path*.
2. In Power BI Desktop: **Get data > Databricks**. Paste both values, choose **Import**, and sign in.
3. From `workspace > store_gold`, select the four `dim_` tables and `fact_sales`, then **Load**.

If the connection doesn't work, download the five gold tables from Databricks as CSV and use **Get data > Text/CSV**. The rest is the same.

## 2. Model

In **Model view**, create these relationships (one-to-many, single direction). Delete any others Power BI adds by itself.

| One side | Many side |
|---|---|
| dim_date[date_key] | fact_sales[date_key] |
| dim_customer[customer_key] | fact_sales[customer_key] |
| dim_product[product_key] | fact_sales[product_key] |
| dim_city[city_key] | fact_sales[city_key] |

Then:

- Mark `dim_date` as the date table, using the `date` column.
- Select `month_name` and set **Sort by column** to `month_no`; otherwise months sort alphabetically.
- Add the measures from `measures.dax`.

## 3. Report page

| Visual | Fields |
|---|---|
| Cards | Total Sales, Total Orders, Average Order Value, Cancellation Rate |
| Line chart | X: month_name, Y: Total Sales, Legend: year |
| Bar chart | Y: department then category (drill down), X: Total Sales |
| Bar chart | Y: city, X: Total Sales |
| Bar chart | Y: payment_method, X: Total Orders |
| Table | product_name, Units Sold, Total Sales |
| Slicers | year, department, city |

## 4. Check the numbers

With no slicers selected, the report should show:

| Measure | Expected |
|---|---|
| Total Sales | 13,432,045.60 |
| Total Orders | 2,765 |
| Units Sold | 7,488 |
| Average Order Value | 4,857.88 |
| Cancellation Rate | 7.83% |
| Total Sales, 2025 / 2026 | 5,528,016.90 / 7,904,028.70 |
| Top department | Electronics, 9,582,182.20 |
| Top city | Bengaluru, 3,201,587.30 |

The data ends on 20 December 2026, so 2026 is not quite a full year.
