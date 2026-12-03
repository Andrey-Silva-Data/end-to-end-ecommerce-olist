--VIEWS CATEGORIAS

-- 3.1 Category Performance & Revenue Share
CREATE OR REPLACE VIEW dw_en.vw_cat_sales_performance AS
WITH category_agg AS (
    SELECT
        COALESCE(p.product_category_name, 'unknown') AS product_category_name,
        COUNT(*) AS items_sold,
        COUNT(DISTINCT fs.product_key) AS distinct_skus,
        COUNT(DISTINCT fs.order_id) AS total_orders,
        SUM(fs.price) AS product_revenue,
        SUM(fs.freight_value) AS freight_revenue,
        ROUND(AVG(fs.price), 2) AS avg_item_price,
        ROUND(AVG(p.product_weight_g), 0) AS avg_weight_g
    FROM dw_en.fact_sales fs
    INNER JOIN dw_en.dim_products p
        ON fs.product_key = p.product_key
    WHERE fs.order_status = 'delivered'
    GROUP BY COALESCE(p.product_category_name, 'unknown')
)
SELECT
    ROW_NUMBER() OVER (ORDER BY product_revenue DESC) AS revenue_rank,
    product_category_name,
    items_sold,
    distinct_skus,
    total_orders,
    product_revenue,
    freight_revenue,
    avg_item_price,
    avg_weight_g,
    ROUND(100.0 * product_revenue / NULLIF(SUM(product_revenue) OVER (), 0), 2) AS revenue_share_pct
FROM category_agg;

-- 3.2 Category Seasonal Performance (Southern Hemisphere)
CREATE OR REPLACE VIEW dw_en.vw_cat_seasonal_performance AS
WITH seasonal_base AS (
    SELECT
        COALESCE(p.product_category_name, 'unknown') AS product_category_name,
        CASE
            WHEN d.month IN (12, 1, 2) THEN 'Summer'
            WHEN d.month IN (3, 4, 5) THEN 'Autumn'
            WHEN d.month IN (6, 7, 8) THEN 'Winter'
            ELSE 'Spring'
        END AS season,
        CASE
            WHEN d.month = 12 THEN d.year + 1
            ELSE d.year
        END AS season_year,
        fs.order_id,
        fs.price
    FROM dw_en.fact_sales fs
    INNER JOIN dw_en.dim_products p
        ON fs.product_key = p.product_key
    INNER JOIN dw_en.dim_date d
        ON fs.order_date_key = d.date_key
    WHERE fs.order_status = 'delivered'
),
grouped_seasons AS (
    SELECT
        season_year,
        season,
        product_category_name,
        COUNT(*) AS items_sold,
        COUNT(DISTINCT order_id) AS total_orders,
        SUM(price) AS category_revenue
    FROM seasonal_base
    GROUP BY season_year, season, product_category_name
)
SELECT
    season_year,
    season,
    DENSE_RANK() OVER (PARTITION BY season_year, season ORDER BY category_revenue DESC) AS season_rank,
    product_category_name,
    items_sold,
    total_orders,
    category_revenue
FROM grouped_seasons;