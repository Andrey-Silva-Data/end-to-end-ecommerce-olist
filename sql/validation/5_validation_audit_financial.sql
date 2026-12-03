
-- VALIDATION 5: FINANCIAL AREA (vw_financial)


-- 5.1 Payment Methods Reconciliation & Share Audit
WITH raw_payments AS (
    SELECT
        COUNT(DISTINCT order_id) AS raw_orders,
        SUM(payment_value) AS raw_total_paid
    FROM dw_en.fact_payments
),
view_payments AS (
    SELECT
        SUM(total_orders) AS view_orders_sum,
        SUM(total_paid_value) AS view_total_paid,
        SUM(payment_value_share_pct) AS total_share_check
    FROM dw_en.vw_fin_payment_methods
)
SELECT
    r.raw_orders,
    v.view_orders_sum,
    r.raw_total_paid,
    v.view_total_paid,
    (r.raw_total_paid - v.view_total_paid) AS financial_diff,
    v.total_share_check
FROM raw_payments r
CROSS JOIN view_payments v;

-- 5.2 Complete Breakdown of Payment Methods & Credit Card Installments
SELECT * FROM dw_en.vw_fin_payment_methods;

SELECT
    installments,
    total_orders,
    total_value,
    avg_ticket,
    order_share_pct,
    SUM(order_share_pct) OVER () AS total_installment_share_check
FROM dw_en.vw_fin_installment_distribution
ORDER BY installments;