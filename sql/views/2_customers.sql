-- 2.1 Customer Retention & Recurrence (Using customer_unique_id)
CREATE OR REPLACE VIEW dw_en.vw_cli_retention_summary AS
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        MIN(c.state) AS customer_state,
        COUNT(DISTINCT fs.order_id) AS total_orders,
        SUM(fs.price) AS total_spent,
        MIN(d.full_date) AS first_purchase_date,
        MAX(d.full_date) AS last_purchase_date
    FROM dw_en.fact_sales fs
    INNER JOIN dw_en.dim_customers c
        ON fs.customer_key = c.customer_key
    INNER JOIN dw_en.dim_date d
        ON fs.order_date_key = d.date_key
    WHERE fs.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    CASE
        WHEN total_orders = 1 THEN 'One-Time Buyer'
        WHEN total_orders = 2 THEN 'Repeat Buyer (2 Orders)'
        ELSE 'Loyal Buyer (3+ Orders)'
    END AS customer_segment,
    COUNT(DISTINCT customer_unique_id) AS total_customers,
    ROUND(100.0 * COUNT(DISTINCT customer_unique_id) / NULLIF(SUM(COUNT(DISTINCT customer_unique_id)) OVER (), 0), 2) AS customer_share_pct,
    SUM(total_orders) AS total_orders_generated,
    SUM(total_spent) AS total_revenue_generated,
    ROUND(AVG(total_spent), 2) AS avg_ltv
FROM customer_orders
GROUP BY 1;

-- 2.2 Regional Demand & Ticket by Customer State
CREATE OR REPLACE VIEW dw_en.vw_cli_regional_performance AS
SELECT
    COALESCE(c.state, 'Unknown') AS customer_state,
    COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
    COUNT(DISTINCT fs.order_id) AS total_orders,
    SUM(fs.price) AS product_revenue,
    SUM(fs.freight_value) AS freight_revenue,
    ROUND(SUM(fs.price) / NULLIF(COUNT(DISTINCT fs.order_id), 0), 2) AS average_order_value,
    ROUND(100.0 * SUM(fs.freight_value) / NULLIF(SUM(fs.price), 0), 2) AS freight_to_price_ratio_pct
FROM dw_en.fact_sales fs
INNER JOIN dw_en.dim_customers c
    ON fs.customer_key = c.customer_key
WHERE fs.order_status = 'delivered'
GROUP BY COALESCE(c.state, 'Unknown')
ORDER BY product_revenue DESC;