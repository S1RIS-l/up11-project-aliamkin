WITH visitors AS (
    SELECT device_type, COUNT(DISTINCT user_id) AS cnt
    FROM analytics.sessions_q1
    GROUP BY device_type
),
buyers AS (
    SELECT s.device_type, COUNT(DISTINCT o.user_id) AS cnt
    FROM analytics.orders_q1 o
    JOIN analytics.sessions_q1 s ON o.session_id = s.session_id
    GROUP BY s.device_type
)
SELECT 
    v.device_type,
    v.cnt AS "Посетители",
    COALESCE(b.cnt, 0) AS "Покупатели",
    ROUND((COALESCE(b.cnt, 0)::numeric / v.cnt) * 100, 2) AS "Конверсия, %"
FROM visitors v
LEFT JOIN buyers b ON v.device_type = b.device_type
ORDER BY v.device_type;