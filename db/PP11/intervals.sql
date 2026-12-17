SELECT 
    COUNT(*) FILTER (WHERE reason = 'Включено') AS included_count,
    COUNT(*) FILTER (WHERE reason <> 'Включено') AS excluded_count,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY minutes_diff) FILTER (WHERE reason = 'Включено') AS median_minutes
FROM analytics.intervals_q1;

SELECT 
    COUNT(*) FILTER (WHERE reason = 'Исключено: нет времени сессии') AS no_session,
    COUNT(*) FILTER (WHERE reason = 'Исключено: отрицательный интервал') AS negative_interval,
    COUNT(*) FILTER (WHERE reason = 'Исключено: больше 10080 минут') AS too_long,
    COUNT(*) FILTER (WHERE reason = 'Включено') AS included
FROM analytics.intervals_q1;

SELECT minutes_diff 
FROM analytics.intervals_q1 
WHERE reason = 'Включено' 
ORDER BY minutes_diff;