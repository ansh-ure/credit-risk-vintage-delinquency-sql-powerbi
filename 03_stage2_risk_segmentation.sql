CREATE OR REPLACE VIEW vw_loans_segmented AS
WITH scored_loans AS (
    SELECT
        *,
        (
            CASE
                WHEN fico_mid >= 740 THEN 0
                WHEN fico_mid >= 670 THEN 1
                WHEN fico_mid >= 580 THEN 2
                ELSE 3
            END
            +
            CASE
                WHEN dti < 15.0 THEN 0
                WHEN dti < 25.0 THEN 1
                WHEN dti < 35.0 THEN 2
                ELSE 3
            END
            +
            CASE
                WHEN emp_title = 'Salaried - Full Time' THEN 0
                WHEN emp_title = 'Self-Employed' THEN 1
                WHEN emp_title = 'Salaried - Part Time' THEN 2
                WHEN emp_title = 'Contract / Gig' THEN 2
                ELSE 1
            END
            +
            CASE
                WHEN term = '36 months' THEN 0
                WHEN term = '60 months' THEN 2
                ELSE 1
            END
        ) AS composite_risk_score
    FROM vw_loans_base
)
SELECT
    *,
    CASE
        WHEN composite_risk_score <= 2 THEN 'Low Risk'
        WHEN composite_risk_score <= 4 THEN 'Medium Risk'
        WHEN composite_risk_score <= 6 THEN 'High Risk'
        ELSE 'Very High Risk'
    END AS risk_band
FROM scored_loans;

-- Summary table across risk bands to verify risk ordering
SELECT
    risk_band,
    COUNT(*) AS loan_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_loans,
    ROUND(AVG(fico_mid)::numeric, 1) AS avg_fico,
    ROUND(AVG(dti)::numeric, 2) AS avg_dti,
    ROUND(AVG(int_rate)::numeric, 2) AS avg_int_rate,
    ROUND(100.0 * AVG(is_30dpd)::numeric, 2) AS pct_30dpd,
    ROUND(100.0 * AVG(is_90dpd)::numeric, 2) AS pct_90dpd
FROM vw_loans_segmented
GROUP BY risk_band
ORDER BY pct_90dpd ASC;