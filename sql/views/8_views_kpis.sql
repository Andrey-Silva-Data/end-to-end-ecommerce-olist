
-- 8. DEDICATED KPI LAYER (vw_kpi_*)


-- 8.1 Consolidated Executive KPI Cards (Vertical Format for BI Cards & Scorecards)
CREATE OR REPLACE VIEW dw_en.vw_kpi_executive_cards AS
WITH orders_metrics AS (
    SELECT
        COUNT(DISTINCT order_id) AS total_orders_all,
        COUNT(DISTINCT order_id) FILTER (WHERE order_status = 'delivered') AS delivered_orders,
        COUNT(DISTINCT order_id) FILTER (WHERE order_status IN ('canceled', 'unavailable')) AS canceled_orders,
        COUNT(*) FILTER (WHERE order_status = 'delivered') AS delivered_items,
        SUM(price) FILTER (WHERE order_status = 'delivered') AS net_product_revenue,
        SUM(freight_value) FILTER (WHERE order_status = 'delivered') AS freight_revenue,
        SUM(price + freight_value) FILTER (WHERE order_status = 'delivered') AS total_gmv,
        SUM(price + freight_value) FILTER (WHERE order_status IN ('canceled', 'unavailable')) AS lost_gmv_canceled,
        AVG(EXTRACT(EPOCH FROM (delivered_at - order_approved_at)) / 86400.0)
            FILTER (WHERE order_status = 'delivered' AND delivered_at IS NOT NULL AND order_approved_at IS NOT NULL) AS avg_lead_time_days,
        100.0 * COUNT(DISTINCT order_id) FILTER (WHERE order_status = 'delivered' AND delivered_at <= estimated_delivery_date) /
            NULLIF(COUNT(DISTINCT order_id) FILTER (WHERE order_status = 'delivered' AND delivered_at IS NOT NULL), 0) AS otd_rate_pct
    FROM dw_en.fact_sales
),
customer_metrics AS (
    SELECT
        COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
        COUNT(DISTINCT c.customer_unique_id) FILTER (WHERE sub.order_count > 1) AS repeat_customers
    FROM (
        SELECT
            c.customer_unique_id,
            COUNT(DISTINCT fs.order_id) AS order_count
        FROM dw_en.fact_sales fs
        INNER JOIN dw_en.dim_customers c ON fs.customer_key = c.customer_key
        WHERE fs.order_status = 'delivered'
        GROUP BY c.customer_unique_id
    ) sub
    JOIN dw_en.dim_customers c ON sub.customer_unique_id = c.customer_unique_id
),
review_metrics AS (
    SELECT
        AVG(review_score) AS avg_csat_score,
        100.0 * COUNT(DISTINCT review_id) FILTER (WHERE review_score >= 4) / NULLIF(COUNT(DISTINCT review_id), 0) AS positive_csat_pct
    FROM dw_en.fact_reviews
)
SELECT 'Commercial' AS kpi_area, 'Total GMV (Delivered)' AS kpi_name, ROUND(total_gmv, 2) AS kpi_value, 'BRL' AS unit FROM orders_metrics
UNION ALL
SELECT 'Commercial', 'Net Product Revenue', ROUND(net_product_revenue, 2), 'BRL' FROM orders_metrics
UNION ALL
SELECT 'Commercial', 'Average Order Value (AOV)', ROUND(net_product_revenue / NULLIF(delivered_orders, 0), 2), 'BRL' FROM orders_metrics
UNION ALL
SELECT 'Commercial', 'Units Per Transaction (UPT)', ROUND(delivered_items::numeric / NULLIF(delivered_orders, 0), 2), 'Items/Order' FROM orders_metrics
UNION ALL
SELECT 'Commercial', 'Order Cancellation Rate', ROUND(100.0 * canceled_orders / NULLIF(total_orders_all, 0), 2), '%' FROM orders_metrics
UNION ALL
SELECT 'Commercial', 'Lost GMV (Canceled/Unavailable)', ROUND(lost_gmv_canceled, 2), 'BRL' FROM orders_metrics
UNION ALL
SELECT 'Customers', 'Total Unique Customers', unique_customers::numeric, 'Customers' FROM customer_metrics
UNION ALL
SELECT 'Customers', 'Repeat Purchase Rate', ROUND(100.0 * repeat_customers / NULLIF(unique_customers, 0), 2), '%' FROM customer_metrics
UNION ALL
SELECT 'Logistics', 'On-Time Delivery (OTD)', ROUND(otd_rate_pct::numeric, 2), '%' FROM orders_metrics
UNION ALL
SELECT 'Logistics', 'Avg Delivery Lead Time', ROUND(avg_lead_time_days::numeric, 1), 'Days' FROM orders_metrics
UNION ALL
SELECT 'Logistics', 'Freight Share of GMV', ROUND(100.0 * freight_revenue / NULLIF(total_gmv, 0), 2), '%' FROM orders_metrics
UNION ALL
SELECT 'Reviews', 'Average Review Score', ROUND(avg_csat_score, 2), 'Stars (1-5)' FROM review_metrics
UNION ALL
SELECT 'Reviews', 'Positive CSAT (4-5 Stars)', ROUND(positive_csat_pct, 2), '%' FROM review_metrics;


-- 8.2 Annual KPIs & Year-over-Year (YoY) Growth Comparison
CREATE OR REPLACE VIEW dw_en.vw_kpi_annual_yoy AS
WITH annual_base AS (
    SELECT
        d.year,
        COUNT(DISTINCT fs.order_id) AS delivered_orders,
        COUNT(DISTINCT c.customer_unique_id) AS active_customers,
        SUM(fs.price) AS product_revenue,
        SUM(fs.freight_value) AS freight_revenue,
        SUM(fs.price + fs.freight_value) AS total_gmv,
        ROUND(SUM(fs.price) / NULLIF(COUNT(DISTINCT fs.order_id), 0), 2) AS aov,
        ROUND(
            100.0 * COUNT(DISTINCT fs.order_id) FILTER (WHERE fs.delivered_at <= fs.estimated_delivery_date) /
            NULLIF(COUNT(DISTINCT fs.order_id) FILTER (WHERE fs.delivered_at IS NOT NULL), 0),
            2
        ) AS otd_pct
    FROM dw_en.fact_sales fs
    INNER JOIN dw_en.dim_date d ON fs.order_date_key = d.date_key
    INNER JOIN dw_en.dim_customers c ON fs.customer_key = c.customer_key
    WHERE fs.order_status = 'delivered'
    GROUP BY d.year
)
SELECT
    year,
    delivered_orders,
    active_customers,
    product_revenue,
    freight_revenue,
    total_gmv,
    aov,
    otd_pct,
    LAG(product_revenue) OVER (ORDER BY year) AS prev_year_revenue,
    ROUND(
        100.0 * (product_revenue - LAG(product_revenue) OVER (ORDER BY year)) /
        NULLIF(LAG(product_revenue) OVER (ORDER BY year), 0),
        2
    ) AS yoy_revenue_growth_pct,
    ROUND(
        100.0 * (delivered_orders - LAG(delivered_orders) OVER (ORDER BY year)) /
        NULLIF(LAG(delivered_orders) OVER (ORDER BY year), 0),
        2
    ) AS yoy_orders_growth_pct
FROM annual_base
ORDER BY year;


-- 8.3 Monthly Operational & Financial KPIs (YTD Cumulative + Cancellation & OTD)
CREATE OR REPLACE VIEW dw_en.vw_kpi_monthly_scorecard AS
SELECT
    d.year,
    d.month,
    d.month_name,
    COUNT(DISTINCT fs.order_id) FILTER (WHERE fs.order_status = 'delivered') AS delivered_orders,
    ROUND(
        100.0 * COUNT(DISTINCT fs.order_id) FILTER (WHERE fs.order_status IN ('canceled', 'unavailable')) /
        NULLIF(COUNT(DISTINCT fs.order_id), 0),
        2
    ) AS cancellation_rate_pct,
    SUM(fs.price) FILTER (WHERE fs.order_status = 'delivered') AS monthly_revenue,
    SUM(SUM(fs.price) FILTER (WHERE fs.order_status = 'delivered')) OVER (
        PARTITION BY d.year ORDER BY d.month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS ytd_cumulative_revenue,
    ROUND(
        SUM(fs.price) FILTER (WHERE fs.order_status = 'delivered') /
        NULLIF(COUNT(DISTINCT fs.order_id) FILTER (WHERE fs.order_status = 'delivered'), 0),
        2
    ) AS aov,
    ROUND(
        COUNT(*) FILTER (WHERE fs.order_status = 'delivered')::numeric /
        NULLIF(COUNT(DISTINCT fs.order_id) FILTER (WHERE fs.order_status = 'delivered'), 0),
        2
    ) AS upt_items_per_order,
    ROUND(
        100.0 * COUNT(DISTINCT fs.order_id) FILTER (WHERE fs.order_status = 'delivered' AND fs.delivered_at <= fs.estimated_delivery_date) /
        NULLIF(COUNT(DISTINCT fs.order_id) FILTER (WHERE fs.order_status = 'delivered' AND fs.delivered_at IS NOT NULL), 0),
        2
    ) AS otd_pct
FROM dw_en.fact_sales fs
INNER JOIN dw_en.dim_date d ON fs.order_date_key = d.date_key
GROUP BY d.year, d.month, d.month_name
ORDER BY d.year, d.month;