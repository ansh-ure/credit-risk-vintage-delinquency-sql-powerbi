-- 1. Row count, null check, and numeric ranges
SELECT
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE id IS NULL OR issue_d IS NULL OR loan_status IS NULL) AS null_key_fields,
    MIN(loan_amnt) AS min_loan_amnt,
    MAX(loan_amnt) AS max_loan_amnt,
    MIN(fico_range_low) AS min_fico_low,
    MAX(fico_range_high) AS max_fico_high,
    MIN(dti) AS min_dti,
    MAX(dti) AS max_dti
FROM loans_raw;

-- 2. Loan status distribution across the portfolio
SELECT
    loan_status,
    COUNT(*) AS loan_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_portfolio,
    ROUND(AVG(loan_amnt)::numeric, 2) AS avg_loan_amnt
FROM loans_raw
GROUP BY loan_status
ORDER BY loan_count DESC;

-- 3. Origination cohort counts in chronological order
SELECT
    issue_d,
    TO_DATE(issue_d, 'Mon-YYYY') AS cohort_date,
    COUNT(*) AS loan_count
FROM loans_raw
GROUP BY issue_d, TO_DATE(issue_d, 'Mon-YYYY')
ORDER BY cohort_date;