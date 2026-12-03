
-- VALIDATION 7: STRATEGIC AREA (vw_str_*)


-- 7.1 Executive Scorecard Inspection (Single-Row KPI Card Check)
SELECT * FROM dw_en.vw_str_executive_scorecard;

-- 7.2 ABC Pareto Curve Distribution & Integrity Audit
SELECT
    abc_classification,
    COUNT(*) AS categories_count,
    ROUND(100.0 * COUNT(*) / NULLIF(SUM(COUNT(*)) OVER (), 0), 2) AS category_count_share_pct,
    SUM(category_revenue) AS total_class_revenue,
    SUM(revenue_share_pct) AS total_class_revenue_share_pct
FROM dw_en.vw_str_category_abc_pareto
GROUP BY abc_classification
ORDER BY abc_classification;