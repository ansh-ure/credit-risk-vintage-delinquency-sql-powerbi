# Credit Risk Segmentation & Vintage Delinquency Analysis (PostgreSQL & Power BI)

## Overview
An end-to-end credit risk analytics project analyzing **35,000 personal loans ($601.64M total volume)** across **12 quarterly origination vintages (`Jan-2022` to `Oct-2024`)**. Borrowers are scored and segmented into risk bands using bureau score (`FICO`), debt-to-income ratio (`DTI`), employment type, and loan tenure, followed by vintage delinquency tracking (`30+ DPD` and `90+ DPD / NPA`) in PostgreSQL and an interactive Power BI reporting layer.

## Key Portfolio & Risk Findings
- **Portfolio Delinquency Baseline:** **18.51% 30+ DPD** rate and **11.50% 90+ DPD (NPA)** rate across 35,000 loans ($601.64M funded volume).
- **Riskiest vs. Safest Band Spread:** **33.34 percentage-point** gap in `90+ DPD` delinquency between **Very High Risk** and **Low Risk** segments.
- **Loan Tenure Impact:** **60-month** loans carry **14.44% 90+ DPD (NPA)** vs. **10.32%** on **36-month** loans (**+4.12 percentage points**).
- **Employment × Tenure Hotspots:** **60-month Contract / Gig** (`18.44%` 90+ DPD) and **60-month Salaried - Part Time** (`18.33%` 90+ DPD) exhibit the highest delinquency rates, compared to **8.54%** for **36-month Salaried - Full Time** borrowers.

## Project Architecture & Workflow
1. **Sanity Checks & Delinquency Flags (`01_stage1_sanity_and_status.sql`, `02_stage1_base_view_and_dpd.sql`):**
   - Verified row counts, numeric ranges, loan status distributions, and chronological cohort dates (`TO_DATE(issue_d, 'Mon-YYYY')`).
   - Created `vw_loans_base` with `is_30dpd` (`Late (31-120 days)`, `Charged Off`, `Default`) and `is_90dpd` (`Charged Off`, `Default`) flags.
2. **Borrower Risk Segmentation (`03_stage2_risk_segmentation.sql`, `04_stage2_fico_band_update.sql`):**
   - Scored borrowers across FICO (`>=740`, `670-739`, `580-669`, `<580`), DTI (`<15%`, `<25%`, `<35%`, `>=35%`), employment type, and tenure (`36` vs. `60` months).
   - Grouped composite scores into **Low Risk**, **Medium Risk**, **High Risk**, and **Very High Risk** bands in `vw_loans_segmented`.
3. **Vintage Analysis with SQL Window Functions (`05_stage3_vintage_window_analysis.sql`):**
   - Used window functions (`LAG`, `SUM ... OVER`, rolling cohort averages) to track `30+ DPD` and `90+ DPD` rates across origination vintages and measure delinquency spreads between risk bands.
4. **Power BI Reporting Layer (`06_stage4_powerbi_reporting_view.sql` & Power BI Model):**
   - Built `vw_powerbi_credit_vintage` with custom sort columns (`risk_band_sort` and `cohort_date`), DAX measures (`30+ DPD Rate %`, `90+ DPD Rate %`, `90+ DPD Spread (Very High vs Low)`), KPI cards, vintage trend lines, band comparisons, and an employment-by-tenure risk matrix.

## Repository Structure
- `README.md` — Project summary, architecture, and key portfolio insights
- `sql/` — Numbered PostgreSQL scripts (`01` through `06`) for data validation, risk banding, window-function vintage analysis, and Power BI reporting views
- `powerbi/` — Power BI Desktop workbook (`.pbix`) and dashboard visuals

## Dashboard Preview
<img width="1838" height="1036" alt="dashboard_overview" src="https://github.com/user-attachments/assets/c963ac19-4e56-4583-875b-871876e2ba8c" />
