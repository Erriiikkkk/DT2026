\set ON_ERROR_STOP ON
\encoding UTF8

CREATE SCHEMA IF NOT EXISTS gold;

CREATE TABLE IF NOT EXISTS gold.dim_customer (
    customer_id TEXT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    contact_name VARCHAR(100),
    address VARCHAR(150),
    city VARCHAR(50),
    postal_code VARCHAR(20),
    country VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS gold.dim_employee (
    employee_id INT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    birth_date DATE,
    photo TEXT,
    notes TEXT
);

CREATE TABLE IF NOT EXISTS gold.dim_category (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL,
    description TEXT
);

CREATE TABLE IF NOT EXISTS gold.dim_product (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    supplier_id INT,
    unit VARCHAR(100),
    price NUMERIC(12,2) NOT NULL CHECK (price >= 0)
);

CREATE TABLE IF NOT EXISTS gold.dim_shipper (
    shipper_id INT PRIMARY KEY,
    shipper_name VARCHAR(100) NOT NULL,
    phone VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS gold.dim_date (
    date_id INT PRIMARY KEY,
    full_date DATE NOT NULL UNIQUE,
    day INT NOT NULL,
    month INT NOT NULL,
    year INT NOT NULL,
    day_of_week INT NOT NULL,
    day_name VARCHAR(15) NOT NULL,
    week INT NOT NULL,
    month_name VARCHAR(15) NOT NULL,
    quarter INT NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.fact_sales (
    order_detail_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    customer_id TEXT NOT NULL REFERENCES gold.dim_customer(customer_id),
    employee_id INT NOT NULL REFERENCES gold.dim_employee(employee_id),
    product_id INT NOT NULL REFERENCES gold.dim_product(product_id),
    category_id INT NOT NULL REFERENCES gold.dim_category(category_id),
    shipper_id INT NOT NULL REFERENCES gold.dim_shipper(shipper_id),
    date_id INT NOT NULL REFERENCES gold.dim_date(date_id),
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(12,2) NOT NULL CHECK (unit_price >= 0),
    sales_amount NUMERIC(14,2) NOT NULL CHECK (sales_amount >= 0)
);

CREATE INDEX IF NOT EXISTS ix_fact_sales_customer ON gold.fact_sales(customer_id);
CREATE INDEX IF NOT EXISTS ix_fact_sales_employee ON gold.fact_sales(employee_id);
CREATE INDEX IF NOT EXISTS ix_fact_sales_product ON gold.fact_sales(product_id);
CREATE INDEX IF NOT EXISTS ix_fact_sales_category ON gold.fact_sales(category_id);
CREATE INDEX IF NOT EXISTS ix_fact_sales_shipper ON gold.fact_sales(shipper_id);
CREATE INDEX IF NOT EXISTS ix_fact_sales_date ON gold.fact_sales(date_id);
CREATE INDEX IF NOT EXISTS ix_fact_sales_order ON gold.fact_sales(order_id);

BEGIN;

TRUNCATE TABLE
    gold.fact_sales,
    gold.dim_customer,
    gold.dim_employee,
    gold.dim_product,
    gold.dim_category,
    gold.dim_shipper,
    gold.dim_date;

INSERT INTO gold.dim_customer (
    customer_id, customer_name, contact_name, address, city, postal_code, country
)
SELECT
    customer_id, COALESCE(customer_name, 'unknown'), contact_name,
    address, city, postal_code, country
FROM silver.stg_customers
WHERE customer_id IS NOT NULL
ORDER BY customer_id;

INSERT INTO gold.dim_employee (
    employee_id, first_name, last_name, birth_date, photo, notes
)
SELECT
    employee_id, COALESCE(first_name, 'unknown'),
    COALESCE(last_name, 'unknown'), birth_date, photo, notes
FROM silver.stg_employees
WHERE employee_id IS NOT NULL
ORDER BY employee_id;

INSERT INTO gold.dim_category (category_id, category_name, description)
SELECT category_id, COALESCE(category_name, 'unknown'), description
FROM silver.stg_categories
WHERE category_id IS NOT NULL
ORDER BY category_id;

INSERT INTO gold.dim_product (
    product_id, product_name, supplier_id, unit, price
)
SELECT
    product_id, COALESCE(product_name, 'unknown'), supplier_id,
    unit, COALESCE(price, 0)
FROM silver.stg_products
WHERE product_id IS NOT NULL
ORDER BY product_id;

INSERT INTO gold.dim_shipper (shipper_id, shipper_name, phone)
SELECT shipper_id, COALESCE(shipper_name, 'unknown'), phone
FROM silver.stg_shippers
WHERE shipper_id IS NOT NULL
ORDER BY shipper_id;

INSERT INTO gold.dim_date (
    date_id, full_date, day, month, year, day_of_week,
    day_name, week, month_name, quarter
)
SELECT DISTINCT
    TO_CHAR(order_date, 'YYYYMMDD')::INT,
    order_date,
    EXTRACT(DAY FROM order_date)::INT,
    EXTRACT(MONTH FROM order_date)::INT,
    EXTRACT(YEAR FROM order_date)::INT,
    EXTRACT(ISODOW FROM order_date)::INT,
    TO_CHAR(order_date, 'FMDay'),
    EXTRACT(WEEK FROM order_date)::INT,
    TO_CHAR(order_date, 'FMMonth'),
    EXTRACT(QUARTER FROM order_date)::INT
FROM silver.stg_orders
WHERE order_date IS NOT NULL
ORDER BY 1;

INSERT INTO gold.fact_sales (
    order_detail_id, order_id, customer_id, employee_id,
    product_id, category_id, shipper_id, date_id,
    quantity, unit_price, sales_amount
)
SELECT
    od.order_detail_id,
    o.order_id,
    o.customer_id,
    o.employee_id,
    p.product_id,
    p.category_id,
    o.shipper_id,
    TO_CHAR(o.order_date, 'YYYYMMDD')::INT AS date_id,
    od.quantity,
    p.price,
    (od.quantity * p.price)::NUMERIC(14,2) AS sales_amount
FROM silver.stg_orderdetails od
JOIN silver.stg_orders o
    ON o.order_id = od.order_id
JOIN silver.stg_products p
    ON p.product_id = od.product_id
JOIN gold.dim_customer dc
    ON dc.customer_id = o.customer_id
JOIN gold.dim_employee de
    ON de.employee_id = o.employee_id
JOIN gold.dim_product dp
    ON dp.product_id = p.product_id
JOIN gold.dim_category dcat
    ON dcat.category_id = p.category_id
JOIN gold.dim_shipper ds
    ON ds.shipper_id = o.shipper_id
JOIN gold.dim_date dd
    ON dd.full_date = o.order_date
WHERE
    od.order_detail_id IS NOT NULL
    AND od.quantity IS NOT NULL
    AND od.quantity > 0
    AND p.price IS NOT NULL
    AND p.price >= 0
ORDER BY od.order_detail_id;

COMMIT;
