WITH tx AS (
    SELECT *
    FROM transaction_economics
    WHERE UPPER(state) = 'SUCCESS'
)
SELECT
    transaction_type,
    COUNT(*) AS txn_count,
    AVG(profit_gbp) AS avg_profit_gbp,
    SUM(profit_gbp) AS total_profit_gbp,
    AVG(interchange_gbp) AS avg_interchange_gbp,
    AVG(conversion_revenue_gbp) AS avg_conversion_revenue_gbp,
    AVG(fixed_cost_gbp) AS avg_fixed_cost_gbp,
    AVG(variable_cost_gbp) AS avg_variable_cost_gbp
FROM tx
GROUP BY transaction_type
ORDER BY avg_profit_gbp DESC;
