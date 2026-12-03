
-- VALIDATION 4: LOGISTICS AREA (vw_logistics)


-- 4.1 Route SLA Health & Negative Timestamp Anomaly Check
SELECT
    route_type,
    COUNT(*) AS total_routes,
    SUM(delivered_orders) AS total_delivered_orders,
    ROUND(AVG(avg_seller_handling_days), 2) AS avg_handling_days,
    ROUND(AVG(avg_carrier_transit_days), 2) AS avg_transit_days,
    ROUND(AVG(avg_total_delivery_days), 2) AS avg_total_days,
    ROUND(AVG(on_time_delivery_pct), 2) AS avg_otd_pct,
    COUNT(*) FILTER (WHERE avg_seller_handling_days < 0 OR avg_carrier_transit_days < 0) AS negative_leadtime_anomalies
FROM dw_en.vw_log_route_sla_performance
GROUP BY route_type;

-- 4.2 Seller Operational SLA Audit (Checking Null SLAs & Top Volume Sellers)
SELECT
    COUNT(*) AS total_active_sellers,
    COUNT(*) FILTER (WHERE seller_dispatch_sla_pct IS NULL) AS sellers_without_ship_timestamp,
    SUM(total_orders) AS total_orders_across_sellers,
    SUM(late_dispatch_orders) AS total_late_dispatches,
    ROUND(AVG(seller_dispatch_sla_pct), 2) AS global_avg_seller_sla_pct
FROM dw_en.vw_log_seller_sla;

-- 4.3 Top 10 Sellers by GMV & Their Dispatch SLA
SELECT
    seller_id,
    seller_state,
    total_orders,
    total_gmv,
    avg_dispatch_days,
    late_dispatch_orders,
    seller_dispatch_sla_pct
FROM dw_en.vw_log_seller_sla
ORDER BY total_gmv DESC
LIMIT 10;