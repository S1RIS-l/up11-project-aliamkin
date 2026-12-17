SELECT 
    COUNT(*) AS total_pairs,
    COUNT(DISTINCT discount_percent) AS distinct_discounts,
    COUNT(DISTINCT quantity) AS distinct_quantities
FROM analytics.discount_quantity_q1;

SELECT 
    COUNT(*) AS pairs_count,
    corr(discount_percent, quantity) AS pearson_r
FROM analytics.discount_quantity_q1
WHERE discount_percent IS NOT NULL AND quantity IS NOT NULL;

SELECT 
    COUNT(*) AS pairs_count,
    ROUND(corr(discount_percent, quantity)::numeric, 3) AS pearson_r_rounded
FROM analytics.discount_quantity_q1
WHERE discount_percent IS NOT NULL AND quantity IS NOT NULL;