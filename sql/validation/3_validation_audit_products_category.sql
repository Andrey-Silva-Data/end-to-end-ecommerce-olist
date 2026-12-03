
-- VALIDATION 3: CATEGORIES AREA (vw_category_products_*)


-- 3.1 Integrity, Uniqueness & Share Sum Check
SELECT
    COUNT(*) AS total_categories,
    COUNT(DISTINCT product_category_name) AS unique_categories,
    COUNT(*) FILTER (WHERE product_category_name IS NULL) AS null_category_rows,
    SUM(items_sold) AS total_items_all_categories,
    SUM(product_revenue) AS total_revenue_all_categories,
    SUM(revenue_share_pct) AS total_share_pct_check
FROM dw_en.vw_cat_sales_performance;

-- 3.2 Top 10 Categories Preview (Ready for BI Bar Chart Validation)
SELECT
    revenue_rank,
    product_category_name,
    total_orders,
    items_sold,
    distinct_skus,
    product_revenue,
    avg_item_price,
    revenue_share_pct
FROM dw_en.vw_cat_sales_performance
WHERE revenue_rank <= 10;

-- 3.3 Top #1 Category per Season/Year Validation
SELECT
    season_year,
    season,
    product_category_name AS top_category,
    total_orders,
    items_sold,
    category_revenue
FROM dw_en.vw_cat_seasonal_performance
WHERE season_rank = 1
ORDER BY season_year, season;