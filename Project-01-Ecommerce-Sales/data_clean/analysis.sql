SELECT *
FROM order_facts_enriched
;

-- What’s our total revenue over this period?
SELECT 
	SUM(total_amount) AS total_revenue
FROM order_facts_enriched
WHERE order_status = 'completed'
;

-- Which product categories generate the most revenue?
SELECT
	category,
    SUM(total_amount) AS most_revenue_category
FROM order_facts_enriched
WHERE order_status = 'completed'
GROUP BY category
ORDER BY most_revenue_category DESC
;
	
-- Which countries are we selling most into?
SELECT
	country,
    SUM(total_amount) AS most_revenue_country
FROM order_facts_enriched
WHERE order_status = 'completed'
GROUP BY country
;

-- What’s the average order value?
SELECT 
	ROUND(AVG(total_amount), 2) AS avg_order_value
FROM order_facts_enriched
WHERE order_status = 'completed'
;

-- What percentage of orders have successful payments?
-- Payment Success Rate
SELECT
    ROUND(
        (SUM(CASE WHEN payment_status = 'successful' THEN 1 ELSE 0 END) 
        / COUNT(*)) * 100,
    2) AS payment_success_rate_percent
FROM order_facts_enriched;






