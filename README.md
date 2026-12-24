# Online Store: ER Diagram to Data Model, Databricks and Power BI

This project takes an online store as the example and follows its data from design to dashboard:

**ER diagram → relational tables (PostgreSQL / AWS RDS) → CSV exports → Databricks → star schema → Power BI**

Sections 1 to 7 cover the ER diagram and the DBMS. Sections 8 to 10 cover Databricks and Power BI. All data is made up.

PostgreSQL is one of the engines offered by **Amazon RDS**, AWS's managed relational database service, so the same SQL can run there.

## 1. Requirements

- A customer has a name, a unique email, any number of phone numbers, and any number of saved addresses.
- A customer places orders. Each order ships to one of that customer's own addresses.
- An order contains one or more products, each with a quantity and the price at the time of sale.
- Each product belongs to one category. A category can sit under a parent category.
- An order has at most one payment, and each payment is for exactly one order.

## 2. ER diagram (conceptual model)

![ER diagram](diagrams/er-diagram.png)

## 3. Conversion rules applied

| ER concept | In this example | Becomes in the data model |
|---|---|---|
| Strong entity | CUSTOMER, PRODUCT, ORDER, PAYMENT, CATEGORY | One table each, with its own primary key |
| Weak entity | ADDRESS | Table with key (`customer_id`, `address_no`) |
| Composite attribute | name | Separate columns `first_name`, `last_name` |
| Multivalued attribute | phone | Separate table `customer_phone` |
| Derived attribute | total | Not stored; calculated by the view `order_total` |
| 1:N relationship | PLACES, BELONGS_TO, SHIPS_TO | Foreign key on the N side |
| M:N relationship | CONTAINS | Junction table `order_item` |
| Relationship attributes | quantity, unit_price | Columns of `order_item` |
| 1:1 relationship | PAID_BY | `UNIQUE` foreign key in `payment` |
| Recursive relationship | PARENT_OF | `category.parent_id` pointing to `category` |

The 1:1 foreign key goes in `payment` because every payment needs an order, but an order may be unpaid. Putting it in `orders` would leave empty values.

## 4. Relational data model

![Relational model](diagrams/relational-model.png)

- customer(**customer_id**, first_name, last_name, email, created_at)
- customer_phone(**customer_id**, **phone**)
- address(**customer_id**, **address_no**, street, city, pincode)
- category(**category_id**, name, parent_id)
- product(**product_id**, name, price, stock_qty, image_key, category_id)
- orders(**order_id**, order_date, status, customer_id, address_no)
- order_item(**order_id**, **product_id**, quantity, unit_price)
- payment(**payment_id**, order_id, method, amount, paid_at)

Bold = primary key.

## 5. Normalization

- **1NF:** every column holds a single value; phones have their own table.
- **2NF:** in `order_item`, quantity and unit_price depend on the whole key (order and product), not on one part of it.
- **3NF:** non-key columns depend only on the key. For example, the category name is stored in `category`, not repeated in `product`.

One assumption: if a pincode always determined the city, `address` would need a separate pincode table to be strictly in 3NF. Here they are treated as independent parts of an address.

## 6. Run it

Locally, with PostgreSQL running:

```sh
createdb store
psql -d store -v ON_ERROR_STOP=1 -f sql/01_schema.sql -f sql/02_sample_data.sql -f sql/03_queries.sql
```

On AWS, create an RDS PostgreSQL instance with an initial database named `store`, allow your IP in its security group, then run the same files:

```sh
psql "host=<rds-endpoint> port=5432 dbname=store user=<user> sslmode=require" -v ON_ERROR_STOP=1 -f sql/01_schema.sql -f sql/02_sample_data.sql -f sql/03_queries.sql
```

RDS can cost money while it exists, so delete the instance when finished.

Product images would go in **Amazon S3**; the database stores only the object key (`image_key`).

## 7. Known limit of the relational model

The ER diagram says every order contains at least one product. Foreign keys cannot enforce that, so the application should create an order and its items in one transaction.

## 8. Databricks pipeline

`data/raw` holds CSV files standing in for exports of the 8 tables: 250 customers and 3,000 orders from January 2025 to December 2026. They include repeated rows and untidy city names for the pipeline to clean. `python3 data/generate_data.py` recreates them.

| Layer | Schema | What happens |
|---|---|---|
| Bronze | `store_bronze` | Files loaded exactly as received, all text |
| Silver | `store_silver` | Correct types, tidy text, repeated rows removed; still the 8 ER tables |
| Gold | `store_gold` | Star schema for reporting |

To run it (Databricks Free Edition is meant to be enough; it is for non-commercial use):

1. Import the five files in `databricks/` into your workspace as notebooks.
2. Run `00_setup`. If your catalog isn't called `workspace`, change that name in every notebook, including the file paths in `01_bronze`.
3. Upload the 8 files from `data/raw` to the volume `workspace.store_bronze.raw`.
4. Run `01_bronze`, `02_silver`, `03_gold`, then `04_checks`. Every `bad_rows` value should be 0.

## 9. Star schema (analytical data model)

![Star schema](diagrams/star-schema.png)

| | Relational model (section 4) | Star schema |
|---|---|---|
| Purpose | Recording orders safely | Fast, simple reports |
| Shape | 8 normalized tables | 1 fact table and 4 dimensions |
| Repetition | Avoided | Accepted: category names repeat in `dim_product` |

How the ER model maps to it: ORDER and CONTAINS (with its payment method) become `fact_sales`; CUSTOMER becomes `dim_customer`; PRODUCT and CATEGORY become `dim_product`; ADDRESS becomes `dim_city`; `dim_date` is added so reports can group by month and year.

## 10. Power BI

Follow [powerbi/README.md](powerbi/README.md). It covers the connection, relationships, measures, report layout, and the totals the finished report should show.
