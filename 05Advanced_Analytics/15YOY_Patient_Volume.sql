
/*
============================================================
QUESTION 15: YEAR-OVER-YEAR PATIENT VOLUME ANALYSIS
============================================================

Business Question:
Compare encounter volumes and unique patient counts
across 2024, 2025, and 2026. Calculate percentage growth
or decline and identify significant changes.

Objective:
1. Compare full-year performance for 2024 and 2025.
2. Compare YTD performance (Jan 1–Aug 1) for 2024–2026.
3. Calculate YoY growth and changes in patient utilization.

Approach:
CTE 1: Aggregate yearly metrics for Full Year and YTD.
CTE 2: Use LAG() to retrieve previous-year values.
Final SELECT: Calculate YoY growth percentages.

============================================================
*/

WITH Annual_Patient_Volume AS (
    SELECT
        periods.comparison_type,
        DATE_TRUNC('year', e.encounter_date) AS encounters_by_year,
        COUNT(DISTINCT e.patid) AS unique_patients,
        COUNT(e.encounter_id) AS total_encounters,

        -- Average encounters per unique patient
        ROUND(
            COUNT(e.encounter_id) * 1.0
            / NULLIF(COUNT(DISTINCT e.patid), 0),
            2
        ) AS avg_encounters_per_patient

    FROM encounters e

    -- Generate separate Full Year and YTD reporting categories
    CROSS JOIN (
        VALUES ('Full Year'), ('YTD')
    ) AS periods(comparison_type)

    WHERE
        (
            -- Complete calendar years: 2024 and 2025
            periods.comparison_type = 'Full Year'
            AND e.encounter_date >= DATE '2024-01-01'
            AND e.encounter_date < DATE '2026-01-01'
        )
        OR
        (
            -- Comparable YTD: January 1–August 1, 2024–2026
            periods.comparison_type = 'YTD'
            AND e.encounter_date >= DATE '2024-01-01'
            AND e.encounter_date < DATE '2026-08-02'
            AND TO_CHAR(e.encounter_date, 'MM-DD') <= '08-01'
        )

    -- One aggregated row per reporting category and year
    GROUP BY periods.comparison_type, encounters_by_year
),

Yearly_Comparison AS (
    SELECT
        *,

        -- Previous-year encounter volume within the same category
        LAG(total_encounters) OVER (
            PARTITION BY comparison_type
            ORDER BY encounters_by_year
        ) AS previous_year_encounters,

        -- Previous-year unique patients within the same category
        LAG(unique_patients) OVER (
            PARTITION BY comparison_type
            ORDER BY encounters_by_year
        ) AS previous_year_patients

    FROM Annual_Patient_Volume
)

SELECT
    *,

    -- Year-over-year percentage change in encounters
    ROUND(
        (total_encounters - previous_year_encounters) * 100.0
        / NULLIF(previous_year_encounters, 0),
        2
    ) AS encounter_growth_pct,

    -- Year-over-year percentage change in unique patients
    ROUND(
        (unique_patients - previous_year_patients) * 100.0
        / NULLIF(previous_year_patients, 0),
        2
    ) AS patient_growth_pct

FROM Yearly_Comparison
ORDER BY comparison_type, encounters_by_year ASC;


/*
============================================================
BUSINESS FINDINGS
============================================================

ANALYSIS 1: FULL-YEAR PERFORMANCE (2024 VS. 2025)

2024:
- Total Encounters: 3,172
- Unique Patients: 1,306
- Avg Encounters per Patient: 2.43

2025:
- Total Encounters: 3,194
- Unique Patients: 1,292
- Avg Encounters per Patient: 2.47

Year-over-Year Changes:
- Encounter Growth: +0.69%
- Patient Growth: -1.07%
- Average Utilization Change: +0.04 encounters per patient

Business Interpretation:
Encounter volume increased slightly while the number
of unique patients decreased.

This suggests patients utilized healthcare services
more frequently on average in 2025.

Further analysis is required to determine whether this
was driven by repeat visits, chronic care management,
or other factors.


------------------------------------------------------------
ANALYSIS 2: YEAR-TO-DATE PERFORMANCE (2024–2026)
------------------------------------------------------------

Reporting Period: January 1–August 1 for each year.

2024:
- Total Encounters: 1,816
- Unique Patients: 1,055
- Avg Encounters per Patient: 1.72

2025:
- Total Encounters: 1,867
- Unique Patients: 1,053
- Avg Encounters per Patient: 1.77
- Encounter Growth: +2.81%
- Patient Growth: -0.19%

2026:
- Total Encounters: 2,111
- Unique Patients: 1,137
- Avg Encounters per Patient: 1.86
- Encounter Growth: +13.07%
- Patient Growth: +7.98%

Business Interpretation:
Encounter volume increased 13.07% in 2026 compared
with the equivalent period in 2025.

Unique patient volume increased 7.98%, indicating
that encounter growth exceeded patient growth.

Average encounters per patient increased from
1.77 in 2025 to 1.86 in 2026.

This suggests both increased patient volume and
greater healthcare utilization per patient.

The larger increase in 2026 warrants investigation
into the underlying operational and clinical drivers.


============================================================
BUSINESS RECOMMENDATIONS
============================================================

1. Encounter and Diagnosis Analysis
   Investigate encounter types, diagnosis categories,
   and departments contributing to increased volume.

2. Quarterly and Seasonal Trends
   Examine quarterly trends to determine when
   utilization growth occurred and whether seasonal
   patterns contributed.

3. Appointment Attendance
   Review no-show and cancellation rates to determine
   whether appointment attendance changed alongside
   encounter volume.

4. Financial Performance
   Compare collected revenue and available operating
   costs to determine whether higher encounter volume
   improved financial performance.

5. Patient Retention and Utilization
   Analyze new versus returning patients to identify
   which populations contributed to utilization growth.


============================================================
ANALYTICAL LIMITATIONS
============================================================

- 2026 contains partial annual data.

- YTD comparisons use equivalent reporting windows.

- Higher utilization does not necessarily indicate
  improved profitability, operational efficiency,
  or patient outcomes.

- Observed trends do not establish causation.

============================================================
*/
