WITH tx AS (
    SELECT
        card_token,
        DATE_TRUNC('month', transaction_time) AS txn_month,
        DATE_TRUNC('month', card_produced_time) AS cohort_month,
        profit_gbp
    FROM transaction_economics
    WHERE UPPER(state) = 'SUCCESS'
),
card_tenure AS (
    SELECT
        card_token,
        DATE_DIFF('month', cohort_month, txn_month) AS tenure_month,
        SUM(profit_gbp) AS monthly_profit_gbp
    FROM tx
    GROUP BY 1, 2
),
limits AS (
    SELECT MAX(txn_month) AS max_month FROM tx
),
eligibility AS (
    SELECT
        c.card_token,
        DATE_DIFF('month', DATE_TRUNC('month', c.card_produced_time), l.max_month) AS max_tenure
    FROM card c
    CROSS JOIN limits l
),
tenure_calendar AS (
    SELECT * FROM generate_series(0, 11) AS t(tenure_month)
),
eligible_counts AS (
    SELECT
        tc.tenure_month,
        COUNT(*) FILTER (WHERE e.max_tenure >= tc.tenure_month) AS eligible_cards
    FROM tenure_calendar tc
    CROSS JOIN eligibility e
    GROUP BY 1
),
tenure_stats AS (
    SELECT
        ec.tenure_month,
        ec.eligible_cards,
        COUNT(DISTINCT ct.card_token) AS active_cards,
        COUNT(DISTINCT ct.card_token) * 1.0 / NULLIF(ec.eligible_cards, 0) AS activity_rate,
        AVG(ct.monthly_profit_gbp) AS avg_profit_if_active
    FROM eligible_counts ec
    LEFT JOIN card_tenure ct
        ON ec.tenure_month = ct.tenure_month
    GROUP BY 1, 2
)
SELECT
    tenure_month,
    eligible_cards,
    active_cards,
    activity_rate,
    avg_profit_if_active,
    (activity_rate * avg_profit_if_active) AS expected_profit_per_card
FROM tenure_stats
ORDER BY tenure_month;
