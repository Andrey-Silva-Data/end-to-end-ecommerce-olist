
-- VALIDATION 2: CUSTOMERS AREA (vw_customer)


-- 2.1 Retention Segmentation Audit & LTV Summary
SELECT
    customer_segment,
    total_customers,
    customer_share_pct,
    total_orders_generated,
    total_revenue_generated,
    avg_ltv,
    SUM(customer_share_pct) OVER () AS total_customer_share_check,
    SUM(total_revenue_generated) OVER () AS total_reconciled_revenue
FROM dw_en.vw_cli_retention_summary
ORDER BY total_customers DESC;

-- 2.2 Regional Geo-Map Readiness Check (States, Freight Ratio & Ticket)
SELECT
    COUNT(*) AS total_states_represented,
    COUNT(*) FILTER (WHERE customer_state IS NULL OR LENGTH(TRIM(customer_state)) <> 2) AS invalid_state_codes,
    SUM(unique_customers) AS sum_unique_customers_by_state,
    SUM(total_orders) AS total_orders_by_state,
    SUM(product_revenue) AS total_revenue_by_state,
    MAX(freight_to_price_ratio_pct) AS highest_freight_burden_pct,
    MIN(freight_to_price_ratio_pct) AS lowest_freight_burden_pct
FROM dw_en.vw_cli_regional_performance;

-- 2.3 Top 5 & Bottom 5 States Comparison (Freight Burden vs. AOV)
SELECT
    customer_state,
    unique_customers,
    total_orders,
    product_revenue,
    average_order_value,
    freight_to_price_ratio_pct
FROM dw_en.vw_cli_regional_performance
ORDER BY product_revenue DESC;