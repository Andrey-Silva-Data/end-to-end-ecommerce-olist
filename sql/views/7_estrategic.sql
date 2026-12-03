-- 7.1 Executive KPI Scorecard (All-Time Consolidated)
CREATE OR REPLACE VIEW dw_en.vw_str_executive_scorecard AS
WITH sales_kpis AS (
    SELECT
        COUNT(DISTINCT order_id) AS total_delivered_orders,
        COUNT(*) AS total_items_sold,
        COUNT(DISTINCT seller_key) AS active_sellers,
        SUM(price) AS total_product_revenue,
        SUM(freight_value) AS total_freight_revenue,
        ROUND(SUM(price) / NULLIF(COUNT(DISTINCT order_id), 0), 2) AS avg_ticket,
        ROUND(AVG(EXTRACT(EPOCH FROM (delivered_at - order_approved_at)) / 86400.0)::numeric, 1) AS avg_delivery_days,
        ROUND(
            100.0 * COUNT(DISTINCT order_id) FILTER (WHERE delivered_at <= estimated_delivery_date) /
            NULLIF(COUNT(DISTINCT order_id) FILTER (WHERE delivered_at IS NOT NULL), 0),
            2
        ) AS overall_otd_pct
    FROM dw_en.fact_sales
    WHERE order_status = 'delivered'
),
customer_kpis AS (
    SELECT
        COUNT(DISTINCT c.customer_unique_id) AS total_unique_customers
    FROM dw_en.fact_sales fs
    INNER JOIN dw_en.dim_customers c
        ON fs.customer_key = c.customer_key
    WHERE fs.order_status = 'delivered'
),
review_kpis AS (
    SELECT
        ROUND(AVG(review_score), 2) AS global_avg_review_score
    FROM dw_en.fact_reviews
)
SELECT
    s.total_delivered_orders,
    s.total_items_sold,
    c.total_unique_customers,
    s.active_sellers,
    s.total_product_revenue,
    s.total_freight_revenue,
    (s.total_product_revenue + s.total_freight_revenue) AS total_gmv,
    s.avg_ticket,
    s.avg_delivery_days,
    s.overall_otd_pct,
    r.global_avg_review_score
FROM sales_kpis s
CROSS JOIN customer_kpis c
CROSS JOIN review_kpis r;

-- 7.2 Category ABC Curve (Pareto 80/20 Classification)
CREATE OR REPLACE VIEW dw_en.vw_str_category_abc_pareto AS
WITH category_rev AS (
    SELECT
        COALESCE(p.product_category_name, 'unknown') AS product_category_name,
        SUM(fs.price) AS category_revenue
    FROM dw_en.fact_sales fs
    INNER JOIN dw_en.dim_products p
        ON fs.product_key = p.product_key
    WHERE fs.order_status = 'delivered'
    GROUP BY COALESCE(p.product_category_name, 'unknown')
),
cumulative_calc AS (
    SELECT
        product_category_name,
        category_revenue,
        SUM(category_revenue) OVER () AS total_revenue,
        SUM(category_revenue) OVER (ORDER BY category_revenue DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_revenue
    FROM category_rev
)
SELECT
    product_category_name,
    category_revenue,
    ROUND(100.0 * category_revenue / NULLIF(total_revenue, 0), 2) AS revenue_share_pct,
    ROUND(100.0 * cumulative_revenue / NULLIF(total_revenue, 0), 2) AS cumulative_share_pct,
    CASE
        WHEN (100.0 * cumulative_revenue / NULLIF(total_revenue, 0)) <= 80.0 THEN 'Class A (Top 80% Revenue)'
        WHEN (100.0 * cumulative_revenue / NULLIF(total_revenue, 0)) <= 95.0 THEN 'Class B (Next 15% Revenue)'
        ELSE 'Class C (Tail 5% Revenue)'
    END AS abc_classification
FROM cumulative_calc
ORDER BY category_revenue DESC;