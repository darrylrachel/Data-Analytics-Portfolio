CREATE VIEW order_facts_enriched AS

SELECT 
	oc.order_id,
    oc.order_date,
    oc.order_status,
	oc.quantity,
    oc.total_amount,
	oc.customer_id,
    CONCAT(cc.first_name, " ", cc.last_name) AS full_name,
    cc.country,
	pc.product_name,
    pc.category,
	pay.payment_amount,
    pay.payment_method,
    pay.status AS payment_status
FROM orders_clean AS oc
LEFT JOIN customers_clean AS cc 
    ON oc.customer_id = cc.customer_id
LEFT JOIN products_clean AS pc 
    ON oc.product_id = pc.product_id
LEFT JOIN payments_clean AS pay 
    ON oc.order_id = pay.order_id
;

SELECT *
FROM order_facts_enriched;

ALTER VIEW order_facts_enriched AS
SELECT CONCAT(cc.first_name, " ", cc.last_name) AS full_name
FROM order_facts_enriched;