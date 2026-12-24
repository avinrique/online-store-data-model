-- 1. Every order with customer, delivery city and total (1:N joins + derived attribute)
SELECT o.order_id, c.first_name || ' ' || c.last_name AS customer, a.city, o.status, t.total
FROM orders o
JOIN customer c USING (customer_id)
JOIN address a USING (customer_id, address_no)
JOIN order_total t USING (order_id)
ORDER BY o.order_id;

-- 2. Items inside order 1 (M:N through the junction table)
SELECT p.name, oi.quantity, oi.unit_price, oi.quantity * oi.unit_price AS line_total
FROM order_item oi JOIN product p USING (product_id)
WHERE oi.order_id = 1
ORDER BY p.name;

-- 3. Orders not paid yet (optional side of the 1:1)
SELECT o.order_id, o.status
FROM orders o LEFT JOIN payment p USING (order_id)
WHERE p.payment_id IS NULL;

-- 4. Units sold per product, including products never sold
SELECT p.name, COALESCE(SUM(oi.quantity), 0) AS units_sold
FROM product p LEFT JOIN order_item oi USING (product_id)
GROUP BY p.product_id, p.name
ORDER BY units_sold DESC, p.name;

-- 5. Category tree (recursive relationship)
WITH RECURSIVE tree AS (
    SELECT category_id, name::text AS path FROM category WHERE parent_id IS NULL
    UNION ALL
    SELECT c.category_id, tree.path || ' > ' || c.name
    FROM category c JOIN tree ON c.parent_id = tree.category_id
)
SELECT path FROM tree ORDER BY path;
