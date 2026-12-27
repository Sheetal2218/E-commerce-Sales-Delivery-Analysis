CREATE DATABASE olist_db;

USE olist_db;
SELECT COUNT(*) AS total_delivered,
SUM(CASE WHEN CAST(order_delivered_customer_date AS DATE)
                > CAST(order_estimated_delivery_date AS DATE)
             THEN 1 ELSE 0 END) AS late_orders
FROM orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL;

SELECT
    CASE WHEN CAST(o.order_delivered_customer_date AS DATE)
            > CAST(o.order_estimated_delivery_date AS DATE)
         THEN 'Late' ELSE 'On Time' END AS delivery_status,
    COUNT(*) AS total_reviews,
    ROUND(AVG(CAST(r.review_score AS FLOAT)), 2) AS avg_rating
FROM orders o
JOIN order_reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY
    CASE WHEN CAST(o.order_delivered_customer_date AS DATE)
            > CAST(o.order_estimated_delivery_date AS DATE)
         THEN 'Late' ELSE 'On Time' END;

SELECT
    c.customer_state,
    COUNT(*) AS total_orders,
    ROUND(100.0 * SUM(CASE WHEN CAST(o.order_delivered_customer_date AS DATE)
                              > CAST(o.order_estimated_delivery_date AS DATE)
                           THEN 1 ELSE 0 END) / COUNT(*), 2) AS late_percent
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY late_percent DESC;

SELECT TOP 10
    t.product_category_name_english AS category,
    ROUND(SUM(i.price), 2) AS revenue
FROM order_items i
JOIN orders o ON i.order_id = o.order_id
JOIN products p ON i.product_id = p.product_id
JOIN product_category_name_translation t
     ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY t.product_category_name_english
ORDER BY revenue DESC;