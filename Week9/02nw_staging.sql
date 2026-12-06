\set ON_ERROR_STOP ON
\encoding UTF8

CREATE SCHEMA IF NOT EXISTS silver;

CREATE OR REPLACE VIEW silver.stg_categories AS
SELECT
    NULLIF(TRIM(categoryid), '')::INT AS category_id,
    NULLIF(TRIM(categoryname), '') AS category_name,
    NULLIF(TRIM(description), '') AS description
FROM bronze.categories;

CREATE OR REPLACE VIEW silver.stg_customers AS
SELECT
    NULLIF(TRIM(customerid), '') AS customer_id,
    NULLIF(TRIM(customername), '') AS customer_name,
    NULLIF(TRIM(contactname), '') AS contact_name,
    NULLIF(TRIM(address), '') AS address,
    NULLIF(TRIM(city), '') AS city,
    NULLIF(TRIM(postalcode), '') AS postal_code,
    NULLIF(TRIM(country), '') AS country
FROM bronze.customers;

CREATE OR REPLACE VIEW silver.stg_employees AS
SELECT
    NULLIF(TRIM(employeeid), '')::INT AS employee_id,
    NULLIF(TRIM(lastname), '') AS last_name,
    NULLIF(TRIM(firstname), '') AS first_name,
    NULLIF(TRIM(birthdate), '')::DATE AS birth_date,
    NULLIF(TRIM(photo), '') AS photo,
    NULLIF(TRIM(notes), '') AS notes
FROM bronze.employees;

CREATE OR REPLACE VIEW silver.stg_orderdetails AS
SELECT
    NULLIF(TRIM(orderdetailid), '')::INT AS order_detail_id,
    NULLIF(TRIM(orderid), '')::INT AS order_id,
    NULLIF(TRIM(productid), '')::INT AS product_id,
    NULLIF(TRIM(quantity), '')::INT AS quantity
FROM bronze.orderdetails;

CREATE OR REPLACE VIEW silver.stg_orders AS
SELECT
    NULLIF(TRIM(orderid), '')::INT AS order_id,
    NULLIF(TRIM(customerid), '') AS customer_id,
    NULLIF(TRIM(employeeid), '')::INT AS employee_id,
    NULLIF(TRIM(orderdate), '')::DATE AS order_date,
    NULLIF(TRIM(shipperid), '')::INT AS shipper_id
FROM bronze.orders;

CREATE OR REPLACE VIEW silver.stg_products AS
SELECT
    NULLIF(TRIM(productid), '')::INT AS product_id,
    NULLIF(TRIM(productname), '') AS product_name,
    NULLIF(TRIM(supplierid), '')::INT AS supplier_id,
    NULLIF(TRIM(categoryid), '')::INT AS category_id,
    NULLIF(TRIM(unit), '') AS unit,
    NULLIF(REPLACE(TRIM(price), ',', '.'), '')::NUMERIC(12,2) AS price
FROM bronze.products;

CREATE OR REPLACE VIEW silver.stg_shippers AS
SELECT
    NULLIF(TRIM(shipperid), '')::INT AS shipper_id,
    NULLIF(TRIM(shippername), '') AS shipper_name,
    NULLIF(TRIM(phone), '') AS phone
FROM bronze.shippers;

CREATE OR REPLACE VIEW silver.stg_suppliers AS
SELECT
    NULLIF(TRIM(supplierid), '')::INT AS supplier_id,
    NULLIF(TRIM(suppliername), '') AS supplier_name,
    NULLIF(TRIM(contactname), '') AS contact_name,
    NULLIF(TRIM(address), '') AS address,
    NULLIF(TRIM(city), '') AS city,
    NULLIF(TRIM(postalcode), '') AS postal_code,
    NULLIF(TRIM(country), '') AS country,
    NULLIF(TRIM(phone), '') AS phone
FROM bronze.suppliers;
