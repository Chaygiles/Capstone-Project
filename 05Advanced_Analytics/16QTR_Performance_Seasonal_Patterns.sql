
/*
============================================================
QUESTION 16: QUARTERLY PERFORMANCE AND SEASONAL PATTERNS
============================================================

BUSINESS QUESTION:
Compare healthcare utilization across quarters to identify
the highest- and lowest-performing periods and determine
whether seasonal patterns exist.

OBJECTIVE:
1. Measure quarterly encounter volume and unique patients.
2. Calculate quarter-over-quarter (QoQ) changes.
3. Calculate year-over-year (YoY) encounter growth.
4. Rank quarters by total encounter volume.
5. Identify potential seasonal utilization patterns.

APPROACH:
CTE 1 - Aggregate quarterly healthcare utilization.
CTE 2 - Retrieve previous-quarter and prior-year metrics.
Final SELECT - Calculate growth rates and utilization ranks.

DATA GRAIN:
One row per calendar quarter.

SOURCE TABLE:
encounters

REPORTING PERIOD:
January 2024 through June 2026.
============================================================
*/

-- CTE 1: Calculate quarterly patient utilization.

WITH Quarterly_Utilization AS (
    SELECT
        DATE_TRUNC('quarter', encounter_date)::date
            AS period_start,

        COUNT(DISTINCT patid) AS unique_patients,

        COUNT(encounter_id) AS total_visits

    FROM encounters

    WHERE encounter_date >= DATE '2024-01-01'
      AND encounter_date < DATE '2026-07-01'

    GROUP BY
        DATE_TRUNC('quarter', encounter_date)::date
),

-- CTE 2: Retrieve historical metrics for comparisons.
-- LAG(1) returns the previous quarter.
-- LAG(4) returns the same quarter in the previous year,
-- assuming every calendar quarter is represented.

Quarterly_Comparison AS (
    SELECT
        period_start,
        unique_patients,
        total_visits,

        LAG(total_visits) OVER (
            ORDER BY period_start ASC
        ) AS previous_quarter_visits,

        LAG(unique_patients) OVER (
            ORDER BY period_start ASC
        ) AS previous_quarter_patients,

        LAG(total_visits, 4) OVER (
            ORDER BY period_start ASC
        ) AS previous_year_visits

    FROM Quarterly_Utilization
)

-- FINAL ANALYSIS:
-- Calculate percentage changes and rank utilization.

SELECT
    period_start,
    unique_patients,
    total_visits,
    previous_quarter_visits,
    previous_quarter_patients,
    previous_year_visits,

    -- Quarter-over-quarter encounter growth (%).

    ROUND(
        (total_visits - previous_quarter_visits) * 100.0
        / NULLIF(previous_quarter_visits, 0), 2
    ) AS QoQ_Visit_Change_Pct,

    -- Quarter-over-quarter unique patient growth (%).

    ROUND(
        (unique_patients - previous_quarter_patients) * 100.0
        / NULLIF(previous_quarter_patients, 0), 2
    ) AS QoQ_Patient_Change_Pct,

    -- Year-over-year encounter growth (%).
    -- Compares the same quarter across consecutive years.

    ROUND(
        (total_visits - previous_year_visits) * 100.0
        / NULLIF(previous_year_visits, 0), 2
    ) AS YoY_Visit_Change_Pct,

    -- Rank quarters by encounter volume.
    -- Rank 1 represents the highest utilization.

    RANK() OVER (
        ORDER BY total_visits DESC
    ) AS utilization_rank

FROM Quarterly_Comparison

ORDER BY period_start ASC;


/*
============================================================
BUSINESS FINDINGS
Based on the supplied query results.
============================================================

1. HIGHEST UTILIZATION

   Q2 2026 recorded:
   - 866 total encounters
   - 659 unique patients
   - 7.44% QoQ encounter growth
   - 7.05% YoY encounter growth

   This was the highest-volume quarter in the dataset.


2. LOWEST UTILIZATION

   Q1 2024 recorded:
   - 667 total encounters
   - 545 unique patients

   This was the lowest-volume quarter in the dataset.


3. QUARTER-OVER-QUARTER PERFORMANCE

   Largest increase:
   Q2 2024: +27.59%

   Largest decrease:
   Q4 2025: -4.15%

   Q2 encounter volume increased relative to Q1
   in each of the three years.


4. YEAR-OVER-YEAR PERFORMANCE

   Q2 2025 vs. Q2 2024: -4.94%
   Q2 2026 vs. Q2 2025: +7.05%

   Q2 utilization recovered in 2026 after declining
   in 2025.


5. PATIENT UTILIZATION

   Q3 2025:
   - Encounter volume increased 1.24%.
   - Unique patients decreased 1.43%.

   This suggests potentially greater encounter frequency
   per patient, requiring patient-level investigation.


6. POTENTIAL SEASONAL PATTERNS

   Q2 consistently increased relative to Q1.

   Q4 declined relative to Q3 in both complete years.

   These are potential recurring quarterly patterns,
   not conclusive evidence of seasonality.


============================================================
BUSINESS RECOMMENDATIONS
============================================================

1. Investigate potential Q2 increases in demand
   when planning staffing and resource allocation.

2. Examine department-level and service-level
   utilization before adjusting staffing levels.

3. Analyze repeat patient visits to understand
   utilization frequency and patient behavior.

4. Evaluate staffing capacity, wait times, costs,
   and patient outcomes alongside encounter volume.

5. Use additional years of complete quarterly data
   to evaluate potential seasonality.

============================================================
VALIDATION AND LIMITATIONS
============================================================

- Confirm that encounter_id represents a unique encounter.
- Check that encounters have valid dates and patient IDs.
- Verify that no calendar quarters are missing.
- LAG(4) assumes consecutive quarterly observations.
- Compare complete quarters and equivalent reporting periods.
- Unique patients are distinct within each quarter,
  not necessarily across the full reporting period.
- Higher utilization does not necessarily indicate
  higher profitability or better quality of care.

============================================================
*/
