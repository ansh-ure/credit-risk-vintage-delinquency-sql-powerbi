CREATE OR REPLACE VIEW vw_powerbi_credit_vintage AS
WITH base_seg AS (
    SELECT
        id,
        issue_d,
        cohort_date,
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
        fico_mid,
        delinq_2yrs,
        loan_status,
        total_pymnt,
        recoveries,
        is_30dpd,
        is_90dpd,
        composite_risk_score,
        risk_band,
        CASE
            WHEN risk_band = 'Low Risk' THEN 1
            WHEN risk_band = 'Medium Risk' THEN 2
            WHEN risk_band = 'High Risk' THEN 3
            WHEN risk_band = 'Very High Risk' THEN 4
            ELSE 5
        END AS risk_band_sort
    FROM vw_loans_segmented
)
SELECT
    *,
    ROUND(
        100.0 * AVG(is_30dpd) OVER (PARTITION BY risk_band ORDER BY cohort_date)::numeric,
        2
    ) AS band_vintage_30dpd_pct,
    ROUND(
        100.0 * AVG(is_90dpd) OVER (PARTITION BY risk_band ORDER BY cohort_date)::numeric,
        2
    ) AS band_vintage_90dpd_pct
FROM base_seg;

-- Quick verification query for the Power BI reporting view
SELECT
    COUNT(*) AS row_count,
    COUNT(DISTINCT issue_d) AS cohort_count,
    COUNT(DISTINCT risk_band) AS risk_band_count
FROM vw_powerbi_credit_vintage;


