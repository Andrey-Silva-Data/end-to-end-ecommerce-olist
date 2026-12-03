-- 6.1 Customer Satisfaction (CSAT & NPS Proxy) by Category
CREATE OR REPLACE VIEW dw_en.vw_rev_category_satisfaction AS
WITH order_categories AS (
    SELECT DISTINCT
        fs.order_id,
        COALESCE(p.product_category_name, 'unknown') AS product_category_name
    FROM dw_en.fact_sales fs
    INNER JOIN dw_en.dim_products p
        ON fs.product_key = p.product_key
    WHERE fs.order_status = 'delivered'
)
SELECT
    oc.product_category_name,
    COUNT(DISTINCT fr.review_id) AS total_reviews,
    ROUND(AVG(fr.review_score), 2) AS avg_review_score,
    COUNT(DISTINCT fr.review_id) FILTER (WHERE fr.review_score = 5) AS five_star_reviews,
    COUNT(DISTINCT fr.review_id) FILTER (WHERE fr.review_score <= 2) AS negative_reviews,
    ROUND(
        100.0 * COUNT(DISTINCT fr.review_id) FILTER (WHERE fr.review_score >= 4) /
        NULLIF(COUNT(DISTINCT fr.review_id), 0),
        2
    ) AS positive_csat_pct
FROM dw_en.fact_reviews fr
INNER JOIN order_categories oc
    ON fr.order_id = oc.order_id
GROUP BY oc.product_category_name
ORDER BY total_reviews DESC;

-- 6.2 Delivery Delay Impact on Review Score
CREATE OR REPLACE VIEW dw_en.vw_rev_delivery_delay_impact AS
WITH order_delivery AS (
    SELECT DISTINCT
        order_id,
        EXTRACT(EPOCH FROM (delivered_at - estimated_delivery_date)) / 86400.0 AS delay_days
    FROM dw_en.fact_sales
    WHERE order_status = 'delivered'
      AND delivered_at IS NOT NULL
      AND estimated_delivery_date IS NOT NULL
)
SELECT
    CASE
        WHEN od.delay_days <= -3 THEN '1. Early (3+ days ahead)'
        WHEN od.delay_days <= 0 THEN '2. On Time (0 to 2 days ahead)'
        WHEN od.delay_days <= 5 THEN '3. Slight Delay (1 to 5 days late)'
        ELSE '4. Severe Delay (6+ days late)'
    END AS delivery_status_bucket,
    COUNT(DISTINCT od.order_id) AS total_reviewed_orders,
    ROUND(AVG(fr.review_score), 2) AS avg_review_score,
    ROUND(
        100.0 * COUNT(DISTINCT od.order_id) FILTER (WHERE fr.review_score <= 2) /
        NULLIF(COUNT(DISTINCT od.order_id), 0),
        2
    ) AS detractor_rate_pct
FROM order_delivery od
INNER JOIN dw_en.fact_reviews fr
    ON od.order_id = fr.order_id
GROUP BY 1
ORDER BY 1;