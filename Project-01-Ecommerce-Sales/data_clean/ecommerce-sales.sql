CREATE TABLE orders_clean (
	order_id INT PRIMARY KEY,
    customer_id INT NULL,
    product_id INT,
    quantity INT NULL,
    order_date DATE NULL,
    order_status VARCHAR(50),
    total_amount DECIMAL(10,2) NULL,
    currency VARCHAR(5)
    
);

CREATE TABLE customers_clean (
	customer_id INT PRIMARY KEY,
    first_name VARCHAR(100) NULL,
    last_name VARCHAR(100) NULL,
    email VARCHAR(255) NULL,
    signup_date DATE NULL,
    country  VARCHAR(100) NULL
    
);

CREATE TABLE products_clean (
	product_id INT PRIMARY KEY,
    product_name VARCHAR(255),
    category VARCHAR(100) NULL,
    price DECIMAL(10,2)
);

CREATE TABLE payments_clean (
	payment_id INT PRIMARY KEY,
    order_id INT,
	payment_method VARCHAR(50),
    payment_date DATE NULL,
    payment_amount DECIMAL(10,2),
    status VARCHAR(50)
);

    
SELECT *
FROM products;

INSERT INTO products_clean
SELECT
	product_id,
    product_name,
    CASE trim(category) WHEN 'Electronics' THEN 'electronics' WHEN 'electrnics' THEN 'electronics' ELSE trim(category) END,
    ROUND(CAST(price AS DECIMAL(10,2)), 2)
FROM products_raw
WHERE product_id <> 9999;

SELECT *
FROM products_clean;

SELECT *
FROM customers_raw;

# Customers
TRUNCATE TABLE customers_clean;

INSERT INTO customers_clean (
    customer_id,
    first_name,
    last_name,
    email,
    signup_date,
    country
)
SELECT
    customer_id,

    -- Trim names, but allow them to be NULL if empty
    NULLIF(TRIM(first_name), ''),
    NULLIF(TRIM(last_name), ''),

    -- Simple email validation: must contain "@" and "." after it
    CASE
        WHEN email LIKE '%@%.%' THEN email
        ELSE NULL
    END AS email,

    -- Normalize signup_date from multiple possible formats
    CASE
        -- Format: 2023-01-05
        WHEN signup_date LIKE '____-__-__'
			AND SUBSTRING(signup_date, 6, 2) BETWEEN '01' AND '12'
			AND SUBSTRING(signup_date, 9, 2) BETWEEN '01' AND '31'
		THEN STR_TO_DATE(signup_date, '%Y-%m-%d')


        -- Format: 2023/01/05
        WHEN signup_date LIKE '____/__/__' THEN
            STR_TO_DATE(signup_date, '%Y/%m/%d')

        -- Format: 01/03/2023
        WHEN signup_date LIKE '__/__/____' THEN
            STR_TO_DATE(signup_date, '%m/%d/%Y')

        -- Format: 20230111
        WHEN signup_date REGEXP '^[0-9]{8}$' THEN
            STR_TO_DATE(signup_date, '%Y%m%d')

        -- Anything else → NULL
        ELSE NULL
    END AS signup_date,

    -- Standardize country
    CASE
        WHEN country IS NULL OR TRIM(country) = '' THEN NULL
        ELSE
            CASE LOWER(TRIM(country))
                WHEN 'us' THEN 'USA'
                WHEN 'usa' THEN 'USA'
                WHEN 'united states' THEN 'USA'
                WHEN 'united-states' THEN 'USA'
                WHEN 'ca' THEN 'Canada'
                WHEN 'canada' THEN 'Canada'
                WHEN 'mex' THEN 'Mexico'
                WHEN 'mexico' THEN 'Mexico'
                ELSE TRIM(country)
            END
    END AS country
FROM customers_raw;

SELECT *
FROM customers_clean;


# Orders
INSERT INTO orders_clean (
	order_id,
    customer_id,
    product_id,
    quantity,
    order_date,
    order_status,
    total_amount,
    currency
)
SELECT 
	order_id,
    CASE
		WHEN customer_id = '' THEN NULL
        ELSE customer_id
	END,
    product_id,
    CASE
		WHEN quantity = "" THEN NULL
        ELSE CAST(quantity AS SIGNED)
	END AS quantity,
    CASE
        -- Format: 2023-01-05
        WHEN order_date LIKE '____-__-__'
			AND SUBSTRING(order_date, 6, 2) BETWEEN '01' AND '12'
			AND SUBSTRING(order_date, 9, 2) BETWEEN '01' AND '31'
		THEN STR_TO_DATE(order_date, '%Y-%m-%d')


        -- Format: 2023/01/05
        WHEN order_date LIKE '____/__/__' THEN
            STR_TO_DATE(order_date, '%Y/%m/%d')

        -- Format: 01/03/2023
        WHEN order_date LIKE '__/__/____' THEN
            STR_TO_DATE(order_date, '%m/%d/%Y')

        -- Format: 20230111
        WHEN order_date REGEXP '^[0-9]{8}$' THEN
            STR_TO_DATE(order_date, '%Y%m%d')

        -- Anything else → NULL
        ELSE NULL
    END AS order_date,
    LOWER(TRIM(order_status)) AS order_status,
    CASE
		WHEN total_amount = 'NOT_AVAILABLE' THEN NULL
        ELSE CAST(total_amount AS DECIMAL(10,2))
	END AS total_amount,
    UPPER(TRIM(currency)) AS currency
FROM orders_raw
WHERE product_id <> 9999;

# Payments
INSERT INTO payments_clean (
	payment_id,
    order_id,
    payment_method,
    payment_date,
    payment_amount,
    status
)
SELECT
	payment_id,
    order_id,
    CASE
		WHEN payment_method = '' THEN NULL
        ELSE
			LOWER(payment_method)
	END AS payment_method,
    CASE
        -- Format: 2023-01-05
        WHEN payment_date LIKE '____-__-__'
			AND SUBSTRING(payment_date, 6, 2) BETWEEN '01' AND '12'
			AND SUBSTRING(payment_date, 9, 2) BETWEEN '01' AND '31'
		THEN STR_TO_DATE(payment_date, '%Y-%m-%d')


        -- Format: 2023/01/05
        WHEN payment_date LIKE '____/__/__' THEN
            STR_TO_DATE(payment_date, '%Y/%m/%d')

        -- Format: 01/03/2023
        WHEN payment_date LIKE '__/__/____' THEN
            STR_TO_DATE(payment_date, '%m/%d/%Y')
            
		-- Format: 01-03-2023
        WHEN payment_date LIKE '__-__-____' THEN
            STR_TO_DATE(payment_date, '%m-%d-%Y')

        -- Format: 20230111
        WHEN payment_date REGEXP '^[0-9]{8}$' THEN
            STR_TO_DATE(payment_date, '%Y%m%d')

        -- Anything else → NULL
        ELSE NULL
    END AS payment_date,
    CAST(payment_amount AS DECIMAL(10,2)) AS payment_amount,
    LOWER(status) status
FROM payments_raw
;

SELECT *
FROM payments_clean;


