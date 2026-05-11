WITH tx AS (
    SELECT *
    FROM transaction_economics
    WHERE UPPER(state) = 'SUCCESS'
)
SELECT
    profile_address_country AS market,
    COUNT(DISTINCT card_token) AS active_cards,
    COUNT(*) AS transactions,
    COUNT(*) * 1.0 / NULLIF(COUNT(DISTINCT card_token), 0) AS txn_per_card,
    AVG(amount_value_gbp) AS avg_ticket_gbp,
    AVG(CASE WHEN amount_currency <> billing_amount_currency THEN 1 ELSE 0 END) AS cross_currency_share,
    AVG(profit_gbp) AS avg_profit_per_txn_gbp,
    SUM(profit_gbp) AS total_profit_gbp,
    AVG(CASE WHEN transaction_type = 'CASH_WITHDRAWAL' THEN 1 ELSE 0 END) AS atm_share,
    (AVG(profit_gbp) * (COUNT(*) * 1.0 / NULLIF(COUNT(DISTINCT card_token), 0)) * 12) AS projected_ltv_per_user_gbp
FROM tx
GROUP BY profile_address_country
ORDER BY total_profit_gbp DESC;
