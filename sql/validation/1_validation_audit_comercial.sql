
-- VALIDATION 1: COMMERCIAL AREA (vw_comercial)


-- 1.1 Reconciliation Check: Fact Table vs. All Commercial Views (Must match 100%)
WITH fact_truth AS (
    SELECT
        COUNT(DISTINCT order_id) AS expected_orders,
        COUNT(*) AS expected_items,
        SUM(price) AS expected_product_rev,
        SUM(freight_value) AS expected_freight_rev
    FROM dw_en.fact_sales
    WHERE order_status = 'delivered'
),
view_monthly AS (
    SELECT
        SUM(total_orders) AS orders_monthly,
        SUM(total_items_sold) AS items_monthly,
        SUM(product_revenue) AS rev_monthly,
        SUM(freight_revenue) AS freight_monthly
    FROM dw_en.vw_com_monthly_performance
),
view_weekday AS (
    SELECT
        SUM(total_orders) AS orders_weekday,
        SUM(product_revenue) AS rev_weekday
    FROM dw_en.vw_com_weekday_performance
),
view_seasonal AS (
    SELECT
        SUM(total_orders) AS orders_seasonal,
        SUM(product_revenue) AS rev_seasonal
    FROM dw_en.vw_com_seasonal_performance
)
SELECT
    f.expected_orders,
    m.orders_monthly,
    w.orders_weekday,
    s.orders_seasonal,
    (f.expected_orders - m.orders_monthly) AS diff_orders_monthly,
    f.expected_product_rev,
    m.rev_monthly,
    w.rev_weekday,
    s.rev_seasonal,
    (f.expected_product_rev - m.rev_monthly) AS diff_rev_monthly
FROM fact_truth f
CROSS JOIN view_monthly m
CROSS JOIN view_weekday w
CROSS JOIN view_seasonal s;

-- 1.2 Full BI Exploration & Null Check: Monthly Performance
SELECT
    COUNT(*) AS total_months,
    COUNT(*) FILTER (WHERE year IS NULL OR month_name IS NULL) AS null_dimension_rows,
    MIN(product_revenue) AS min_monthly_revenue,
    MAX(product_revenue) AS max_monthly_revenue,
    ROUND(AVG(average_order_value), 2) AS overall_avg_aov,
    MAX(mom_revenue_growth_pct) AS peak_mom_growth_pct,
    MIN(mom_revenue_growth_pct) AS worst_mom_drop_pct
FROM dw_en.vw_com_monthly_performance;

-- 1.3 Full BI Exploration: Order Status Funnel (Check if shares sum to ~100%)
SELECT
    order_status,
    total_orders,
    order_share_pct,
    SUM(order_share_pct) OVER () AS total_share_check
FROM dw_en.vw_com_order_status_summary;

-- 1.4 Full BI Exploration: Peak Weekday & Seasonal Champion Check
SELECT
    'Peak Weekday' AS metric_type,
    day_name AS period_label,
    day_type AS sub_label,
    total_orders,
    product_revenue,
    revenue_share_pct AS share_pct
FROM dw_en.vw_com_weekday_performance
WHERE revenue_rank = 1
UNION ALL
SELECT
    'Peak Season (Per Year)' AS metric_type,
    season || ' ' || season_year AS period_label,
    'Rank #1 of Year' AS sub_label,
    total_orders,
    product_revenue,
    year_season_share_pct AS share_pct
FROM dw_en.vw_com_seasonal_performance
WHERE season_revenue_rank = 1;