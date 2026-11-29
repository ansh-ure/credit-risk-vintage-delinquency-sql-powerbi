CREATE OR REPLACE VIEW vw_vintage_cohort_metrics AS
WITH cohort_agg AS (
    SELECT
        cohort_date,
        issue_d,
        risk_band,
        COUNT(*) AS total_loans,
        SUM(loan_amnt) AS total_loan_amnt,
        SUM(is_30dpd) AS loans_30dpd,
        SUM(is_90dpd) AS loans_90dpd,
        ROUND(100.0 * AVG(is_30dpd)::numeric, 2) AS rate_30dpd_pct,
        ROUND(100.0 * AVG(is_90dpd)::numeric, 2) AS rate_90dpd_pct
    FROM vw_loans_segmented
    GROUP BY cohort_date, issue_d, risk_band
)
SELECT
    cohort_date,
    issue_d,
    risk_band,
    total_loans,
    total_loan_amnt,
    loans_30dpd,
    loans_90dpd,
    rate_30dpd_pct,
    rate_90dpd_pct,
    LAG(rate_90dpd_pct) OVER (
        PARTITION BY risk_band
        ORDER BY cohort_date
    ) AS prev_cohort_90dpd_pct,
    ROUND(
        (
            rate_90dpd_pct - LAG(rate_90dpd_pct) OVER (
                PARTITION BY risk_band
                ORDER BY cohort_date
            )
        )::numeric,
        2
    ) AS qoq_change_90dpd_pct_pts,
    SUM(total_loans) OVER (
        PARTITION BY risk_band
        ORDER BY cohort_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_loans_in_band
FROM cohort_agg;

-- Table 1: Overall cohort vintage rates with window functions across all loans
WITH overall_cohort AS (
    SELECT
        cohort_date,
        issue_d,
        COUNT(*) AS cohort_loans,
        SUM(loan_amnt) AS cohort_volume,
        ROUND(100.0 * AVG(is_30dpd)::numeric, 2) AS pct_30dpd,
        ROUND(100.0 * AVG(is_90dpd)::numeric, 2) AS pct_90dpd
    FROM vw_loans_segmented
    GROUP BY cohort_date, issue_d
)
SELECT
    issue_d,
    cohort_loans,
    SUM(cohort_loans) OVER (ORDER BY cohort_date) AS cumulative_portfolio_loans,
    ROUND(100.0 * cohort_loans / SUM(cohort_loans) OVER (), 2) AS share_of_total_loans_pct,
    pct_30dpd,
    pct_90dpd,
    ROUND(AVG(pct_90dpd) OVER (ORDER BY cohort_date ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)::numeric, 2) AS rolling_3q_avg_90dpd_pct,
    ROUND((pct_90dpd - LAG(pct_90dpd) OVER (ORDER BY cohort_date))::numeric, 2) AS shift_vs_prev_cohort_pct_pts
FROM overall_cohort
ORDER BY cohort_date;

-- Table 2: Riskiest (Very High Risk) vs. Safest (Low Risk) by origination cohort
WITH band_rates AS (
    SELECT
        cohort_date,
        issue_d,
        risk_band,
        rate_30dpd_pct,
        rate_90dpd_pct
    FROM vw_vintage_cohort_metrics
    WHERE risk_band IN ('Very High Risk', 'Low Risk')
),
pivoted AS (
    SELECT
        cohort_date,
        issue_d,
        MAX(rate_30dpd_pct) FILTER (WHERE risk_band = 'Low Risk') AS low_risk_30dpd_pct,
        MAX(rate_30dpd_pct) FILTER (WHERE risk_band = 'Very High Risk') AS very_high_risk_30dpd_pct,
        MAX(rate_90dpd_pct) FILTER (WHERE risk_band = 'Low Risk') AS low_risk_90dpd_pct,
        MAX(rate_30dpd_pct) FILTER (WHERE risk_band = 'Very High Risk') AS very_high_risk_90dpd_pct_raw,
        MAX(rate_90dpd_pct) FILTER (WHERE risk_band = 'Very High Risk') AS very_high_risk_90dpd_pct
    FROM band_rates
    GROUP BY cohort_date, issue_d
)
SELECT
    issue_d,
    low_risk_30dpd_pct,
    very_high_risk_30dpd_pct,
    ROUND((very_high_risk_30dpd_pct - low_risk_30dpd_pct)::numeric, 2) AS gap_30dpd_pct_pts,
    low_risk_90dpd_pct,
    very_high_risk_90dpd_pct,
    ROUND((very_high_risk_90dpd_pct - low_risk_90dpd_pct)::numeric, 2) AS gap_90dpd_pct_pts,
    ROUND(
        (very_high_risk_90dpd_pct / NULLIF(low_risk_90dpd_pct, 0))::numeric,
        2
    ) AS multiple_90dpd_vs_low_risk
FROM pivoted
ORDER BY cohort_date;