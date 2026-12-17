SELECT SUM(oi.quantity) AS optics_total
FROM analytics.orders o
INNER JOIN analytics.order_items oi ON o.order_id = oi.order_id
LEFT JOIN analytics.models m ON oi.model_id = m.model_id
WHERE o.status = 'completed'
  AND o.order_date >= '2026-01-01 00:00:00'
  AND o.order_date <  '2026-04-01 00:00:00'
  AND m.category = 'Оправы';

WITH totals AS (
    SELECT 
        m.category,
        SUM(oi.quantity) AS total_quantity
    FROM analytics.orders o
    INNER JOIN analytics.order_items oi ON o.order_id = oi.order_id
    LEFT JOIN analytics.models m ON oi.model_id = m.model_id
    WHERE o.status = 'completed'
      AND o.order_date >= '2026-01-01 00:00:00'
      AND o.order_date <  '2026-04-01 00:00:00'
    GROUP BY m.category
)
SELECT category, total_quantity
FROM totals
WHERE total_quantity = (SELECT MAX(total_quantity) FROM totals)
ORDER BY category;+