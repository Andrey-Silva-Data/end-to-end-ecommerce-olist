-- 4.1 Logistics SLA & Route Performance (Seller State -> Customer State)
CREATE OR REPLACE VIEW dw_en.vw_log_route_sla_performance AS
WITH order_logistics AS (
    SELECT DISTINCT
        fs.order_id,
        COALESCE(gs.state, 'Unknown') AS seller_state,
        COALESCE(c.state, 'Unknown') AS customer_state,
        CASE WHEN gs.state = c.state THEN 'Intrastate' ELSE 'Interstate' END AS route_type,
        fs.freight_value,
        EXTRACT(EPOCH FROM (fs.shipped_at - fs.order_approved_at)) / 86400.0 AS handling_days,
        EXTRACT(EPOCH FROM (fs.delivered_at - fs.shipped_at)) / 86400.0 AS transit_days,
        EXTRACT(EPOCH FROM (fs.delivered_at - fs.order_approved_at)) / 86400.0 AS total_delivery_days,
        CASE
            WHEN fs.delivered_at <= fs.estimated_delivery_date THEN 1
            ELSE 0
        END AS is_on_time
    FROM dw_en.fact_sales fs
    INNER JOIN dw_en.dim_customers c
        ON fs.customer_key = c.customer_key
    INNER JOIN dw_en.dim_sellers s
        ON fs.seller_key = s.seller_key
    LEFT JOIN dw_en.dim_geolocation gs
        ON s.zip_code_prefix = gs.zip_code_prefix
    WHERE fs.order_status = 'delivered'
      AND fs.delivered_at IS NOT NULL
      AND fs.order_approved_at IS NOT NULL
)
SELECT
    seller_state,
    customer_state,
    route_type,
    COUNT(DISTINCT order_id) AS delivered_orders,
    ROUND(AVG(handling_days)::numeric, 1) AS avg_seller_handling_days,
    ROUND(AVG(transit_days)::numeric, 1) AS avg_carrier_transit_days,
    ROUND(AVG(total_delivery_days)::numeric, 1) AS avg_total_delivery_days,
    ROUND(100.0 * SUM(is_on_time) / NULLIF(COUNT(DISTINCT order_id), 0), 2) AS on_time_delivery_pct
FROM order_logistics
GROUP BY seller_state, customer_state, route_type;

-- 4.2 Seller Operational SLA Ranking
CREATE OR REPLACE VIEW dw_en.vw_log_seller_sla AS
SELECT
    s.seller_id,
    COALESCE(gs.state, 'Unknown') AS seller_state,
    COUNT(DISTINCT fs.order_id) AS total_orders,
    COUNT(*) AS total_items_sold,
    SUM(fs.price) AS total_gmv,
    ROUND(AVG(EXTRACT(EPOCH FROM (fs.shipped_at - fs.order_approved_at)) / 86400.0)::numeric, 1) AS avg_dispatch_days,
    COUNT(DISTINCT fs.order_id) FILTER (WHERE fs.shipped_at > fs.shipping_limit_date) AS late_dispatch_orders,
    ROUND(
        100.0 * COUNT(DISTINCT fs.order_id) FILTER (WHERE fs.shipped_at <= fs.shipping_limit_date) /
        NULLIF(COUNT(DISTINCT fs.order_id) FILTER (WHERE fs.shipped_at IS NOT NULL), 0),
        2
    ) AS seller_dispatch_sla_pct
FROM dw_en.fact_sales fs
INNER JOIN dw_en.dim_sellers s
    ON fs.seller_key = s.seller_key
LEFT JOIN dw_en.dim_geolocation gs
    ON s.zip_code_prefix = gs.zip_code_prefix
WHERE fs.order_status = 'delivered'
GROUP BY s.seller_id, COALESCE(gs.state, 'Unknown');