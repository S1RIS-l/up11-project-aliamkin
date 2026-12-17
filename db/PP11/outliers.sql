WITH bounds AS (
    SELECT 
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY total_order_amount) AS q1,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY total_order_amount) AS q3
    FROM analytics.order_totals_q1
),
bounds_calc AS (
    SELECT 
        q1, q3,
        (q3 - q1) AS iqr,
        (q1 - 1.5 * (q3 - q1)) AS lower_bound,
        (q3 + 1.5 * (q3 - q1)) AS upper_bound
    FROM bounds
)
SELECT 
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE total_order_amount BETWEEN lower_bound AND upper_bound) AS without_outliers,
    COUNT(*) FILTER (WHERE total_order_amount < lower_bound OR total_order_amount > upper_bound) AS outliers
FROM analytics.order_totals_q1, bounds_calc;