CREATE OR REPLACE VIEW vw_loans_base AS
SELECT
    id,
    issue_d,
    TO_DATE(issue_d, 'Mon-YYYY') AS cohort_date,
    loan_amnt,
    funded_amnt,
    term,
    int_rate,
    grade,
    sub_grade,
    emp_title,
    emp_length,
    home_ownership,
    annual_inc,
    verification_status,
    purpose,
    addr_state,
    dti,
    ((fico_range_low + fico_range_high) / 2.0) AS fico_mid,
    delinq_2yrs,
    loan_status,
    total_pymnt,
    recoveries,
    CASE
        WHEN loan_status IN ('Late (31-120 days)', 'Charged Off', 'Default') THEN 1
        ELSE 0
    END AS is_30dpd,
    CASE
        WHEN loan_status IN ('Charged Off', 'Default') THEN 1
        ELSE 0
    END AS is_90dpd
FROM loans_raw;

-- Portfolio-level 30+ DPD and 90+ DPD summary
SELECT
    COUNT(*) AS total_loans,
    SUM(is_30dpd) AS loans_30dpd,
    ROUND(100.0 * AVG(is_30dpd)::numeric, 2) AS pct_30dpd,
    SUM(is_90dpd) AS loans_90dpd,
    ROUND(100.0 * AVG(is_90dpd)::numeric, 2) AS pct_90dpd,
    ROUND(
        100.0 * SUM(loan_amnt) FILTER (WHERE is_90dpd = 1)::numeric
        / NULLIF(SUM(loan_amnt), 0),
        2
    ) AS pct_dollar_exposure_90dpd
FROM vw_loans_base;