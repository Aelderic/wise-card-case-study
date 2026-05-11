# Wise 2026 Internship Case Study

This is my submission for the Wise APAC H225 case study. I worked through the three questions in order so that each answer builds on the previous one.

The three questions:
- Q1: Average profit by transaction type and what's driving it
- Q2: Projected 12-month LTV for the current card base
- Q3: How markets compare and where the growth opportunities are

## How I approached it

The Wise card doesn't make money the same way on every transaction, so I wanted to start at the smallest unit and work up:

1. Transaction-level economics first (Q1)
2. Roll that up into customer value over 12 months (Q2)
3. Then look at markets to see where it actually makes sense to grow (Q3)

I kept the data flow simple and easy to follow:

- `raw/` keeps the original workbook untouched
- `bronze/` pulls each sheet out into its own CSV
- `silver/` cleans up types and keys so joins behave
- `gold/` is the joined transaction economics table in GBP
- `outputs/analysis_results/` is where the Q1/Q2/Q3 result tables and QA checks live

The profit formula I used throughout:

`Profit = Interchange + Conversion Revenue - Fixed Cost - Variable Cost`

Everything is converted to GBP before I do any aggregation, otherwise the comparisons across markets and currencies get noisy.

## What I found

**Q1 - Profit by transaction type**
- `ECOM_PURCHASE` and `POS_PURCHASE` are net positive per transaction.
- `CASH_WITHDRAWAL` is negative and is the biggest single drag on profit.
- Breaking it down, variable cost is what really hurts cash withdrawals.

**Q2 - 12-month LTV**
- Both forecast methods I tried (carry-forward and decay) land in negative territory.
- I report both because if they agree directionally, I'm more confident in the conclusion.
- I also added a low/base/high sensitivity range so the uncertainty isn't hidden.

**Q3 - Markets**
- Markets look very different from each other on a per-user basis.
- The biggest markets by volume are not always the most profitable.
- The cleaner play is to grow selectively in the markets where unit economics already work, and fix ATM behaviour in the markets where it doesn't.

## My recommendations

1. Fix the ATM/cash-withdrawal losses first, before pushing harder on growth.
2. Focus card acquisition spend on markets where the per-user numbers are already positive.
3. In the loss-heavy markets, try targeted nudges (ATM messaging, fair-use limits, encouraging POS/ECOM use) instead of pulling out.

## How to read this repo

I'd suggest going through it in this order:

1. The three notebooks, in order:
   - `notebooks/01_data_prep_validation.ipynb`
   - `notebooks/02_data_analysis.ipynb`
   - `notebooks/03_visualisation.ipynb`
2. The SQL behind the analysis:
   - `sql_queries/01_transaction_economics.sql`
   - `sql_queries/02_q1_profitability.sql`
   - `sql_queries/03_q2_ltv_12m.sql`
   - `sql_queries/04_q3_market_scorecard.sql`
3. The output tables and charts:
   - `outputs/analysis_results/`
   - `visualisations/`

## Repository structure

```
Wise Internship Case Study/
├── APAC H225 Internship Case Study.pdf          # Original case prompt
├── APAC H225 Internship Case Study Dataset.xlsx # Original dataset
├── README.md
├── requirements.txt
├── data/
│   ├── raw/        # Original workbook (kept untouched)
│   ├── bronze/     # Per-sheet extracts
│   ├── silver/     # Cleaned/standardised tables
│   └── gold/       # Final transaction economics model in GBP
├── notebooks/      # Data prep + analysis + chart generation
├── sql_queries/    # SQL logic for each step
├── scripts/
│   └── helper_functions.py
├── outputs/
│   └── analysis_results/   # Q1/Q2/Q3 tables + QA checks
└── visualisations/         # Charts used in the deck
```
