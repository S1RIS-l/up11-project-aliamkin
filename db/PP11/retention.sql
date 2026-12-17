SELECT 
    traffic_source,
    COUNT(*) AS cohort_size,
    SUM(returned_flag) AS returned_count,
    ROUND((SUM(returned_flag)::numeric / COUNT(*)) * 100, 2) AS retention_percent
FROM analytics.kogorta_q1
GROUP BY traffic_source
ORDER BY traffic_source;

SELECT 
    SUM(cohort_size) AS sum_cohort,
    SUM(returned_count) AS sum_returned
FROM (
    SELECT 
        traffic_source,
        COUNT(*) AS cohort_size,
        SUM(returned_flag) AS returned_count
    FROM analytics.kogorta_q1
    GROUP BY traffic_source
) sub;