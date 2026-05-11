WITH cost_lookup AS (
    SELECT
        UPPER(transaction_cost_type) AS transaction_cost_type,
        UPPER(cost_region) AS cost_region,
        SUM(COALESCE(cost_in_gbp, 0)) AS fixed_cost_gbp,
        SUM(COALESCE(variable_fee, 0)) AS variable_rate
    FROM cost_structure
    GROUP BY 1, 2
),
transaction_enriched AS (
    SELECT
        t.*,
        ar.rate_compared_to_gbp AS amount_rate_gbp,
        br.rate_compared_to_gbp AS billing_rate_gbp,
        ir.rate_compared_to_gbp AS interchange_rate_gbp
    FROM transaction t
    LEFT JOIN rates ar ON t.amount_currency = ar.code
    LEFT JOIN rates br ON t.billing_amount_currency = br.code
    LEFT JOIN rates ir ON t.interchange_currency = ir.code
)
SELECT
    t.id,
    t.card_token,
    t.transaction_time,
    t.transaction_type,
    t.state,
    t.cost_region,
    c.profile_address_country,
    (t.amount_value * COALESCE(t.amount_rate_gbp, 0)) AS amount_value_gbp,
    (t.billing_amount_value * COALESCE(t.billing_rate_gbp, 0)) AS billing_amount_value_gbp,
    (t.inter_change_fee * COALESCE(t.interchange_rate_gbp, 0)) AS interchange_gbp,
    CASE
        WHEN t.amount_currency <> t.billing_amount_currency
            THEN (t.billing_amount_value * COALESCE(t.billing_rate_gbp, 0)) - (t.amount_value * COALESCE(t.amount_rate_gbp, 0))
        ELSE 0
    END AS conversion_revenue_gbp,
    cl.fixed_cost_gbp,
    ((t.amount_value * COALESCE(t.amount_rate_gbp, 0)) * COALESCE(cl.variable_rate, 0)) AS variable_cost_gbp,
    ((t.inter_change_fee * COALESCE(t.interchange_rate_gbp, 0))
        + CASE WHEN t.amount_currency <> t.billing_amount_currency
            THEN (t.billing_amount_value * COALESCE(t.billing_rate_gbp, 0)) - (t.amount_value * COALESCE(t.amount_rate_gbp, 0))
            ELSE 0 END
        - COALESCE(cl.fixed_cost_gbp, 0)
        - ((t.amount_value * COALESCE(t.amount_rate_gbp, 0)) * COALESCE(cl.variable_rate, 0))) AS profit_gbp
FROM transaction_enriched t
LEFT JOIN card c
    ON t.card_token = c.card_token
LEFT JOIN cost_lookup cl
    ON UPPER(t.transaction_cost_type) = cl.transaction_cost_type
    AND UPPER(t.cost_region) = cl.cost_region;
