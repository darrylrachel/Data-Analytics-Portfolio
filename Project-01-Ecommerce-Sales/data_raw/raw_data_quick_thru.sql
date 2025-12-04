# Checking the number of rows
SELECT COUNT(*) FROM ecommerce_analytics.customers;
SELECT COUNT(*) FROM ecommerce_analytics.orders;
SELECT COUNT(*) FROM ecommerce_analytics.payments;
SELECT COUNT(*) FROM ecommerce_analytics.products;

# Checking for duplicates
SELECT customer_id, COUNT(customer_id)
FROM customers
GROUP BY customer_id
HAVING COUNT(customer_id) > 1;

SELECT *
FROM orders;

SELECT *
FROM payments;

SELECT *
FROM products;

# Checking for relationships
SELECT *
FROM customers
#WHERE customer_id = ""
;

SELECT * 
FROM orders
#WHERE customer_id = ""
;

SELECT * 
FROM payments
#WHERE customer_id = ""
;

SELECT 
	c.customer_id,
    c.first_name,
    c.last_name,
    o.customer_id,
    o.order_date,
	o.order_id,
    o.product_id,
    o.total_amount,
    p.order_id,
    pr.product_id,
    pr.product_name,
    pr.price
FROM customers c
JOIN orders o
	ON c.customer_id = o.customer_id
JOIN payments p
	ON o.order_id = p.order_id
JOIN products pr
	ON o.product_id = pr.product_id
;









