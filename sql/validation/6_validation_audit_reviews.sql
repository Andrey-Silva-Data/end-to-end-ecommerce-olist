
-- VALIDATION 6: REVIEWS AREA (vw_rev_*)


-- 6.1 Category CSAT & Review Bounds Check (Scores must be between 1 and 5)
SELECT
    COUNT(*) AS categories_reviewed,
    SUM(total_reviews) AS total_category_reviews,
    MIN(avg_review_score) AS lowest_category_score,
    MAX(avg_review_score) AS highest_category_score,
    ROUND(AVG(positive_csat_pct), 2) AS avg_positive_csat_pct,
    COUNT(*) FILTER (WHERE avg_review_score < 1 OR avg_review_score > 5) AS out_of_bounds_scores
FROM dw_en.vw_rev_category_satisfaction;

-- 6.2 Delivery Delay Impact on Review Score (Full Table Output for BI Validation)
SELECT
    delivery_status_bucket,
    total_reviewed_orders,
    avg_review_score,
    detractor_rate_pct,
    ROUND(100.0 * total_reviewed_orders / NULLIF(SUM(total_reviewed_orders) OVER (), 0), 2) AS bucket_order_share_pct
FROM dw_en.vw_rev_delivery_delay_impact
ORDER BY delivery_status_bucket;