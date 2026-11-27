/*
===============================================================================
QUESTION 19: APPOINTMENT NO-SHOW & CANCELLATION TRENDS
===============================================================================

BUSINESS QUESTION:
Analyze appointment no-show and cancellation rates across departments
and reporting periods. Identify departments with improving or worsening
attendance patterns.

OBJECTIVE:
Evaluate departmental attendance performance over time to identify
potential scheduling inefficiencies and opportunities to improve
appointment utilization.

APPROACH:
1. Join appointments, providers, and departments.
2. Generate monthly, quarterly, and yearly reporting periods.
3. Calculate appointment volumes and attendance-related rates.
4. Retrieve previous-period rates using LAG().
5. Calculate percentage-point changes.
6. Classify departmental attendance trends using CASE WHEN.

DATA GRAIN:
One row per department, reporting granularity, and reporting period.

===============================================================================
CTE: APPOINTMENT SUMMARY
===============================================================================
*/

WITH Appointment_Summary AS (
    SELECT d.department_id,
        d.department_name,
        t.time_intervals,
        DATE_TRUNC(t.time_intervals, a.appointment_date) AS start_time,

        -- Calculate appointment volume and status counts
        COUNT(*) AS total_appointments,
        COUNT(*) FILTER (
            WHERE a.status = 'No-Show'
        ) AS total_no_shows,

        COUNT(*) FILTER (
            WHERE a.status = 'Cancelled'
        ) AS total_cancelled,

        -- Calculate no-show rate
        ROUND(
            100.0 * COUNT(*) FILTER (WHERE a.status = 'No-Show')
            / NULLIF(COUNT(*), 0), 2
        ) AS no_show_rate,

        -- Calculate cancellation rate
        ROUND(
            100.0 * COUNT(*) FILTER (WHERE a.status = 'Cancelled')
            / NULLIF(COUNT(*), 0), 2
        ) AS cancellation_rate

    FROM appointments a
    INNER JOIN providers p
        ON a.provider_id = p.provider_id
    INNER JOIN departments d
        ON p.department_id = d.department_id

    -- Generate multiple reporting granularities
    CROSS JOIN (
        VALUES ('month'), ('quarter'), ('year')
    ) AS t(time_intervals)

    -- Aggregate appointments at the required reporting grain
    GROUP BY d.department_id,
        d.department_name,
        t.time_intervals,
        start_time
)

/*
===============================================================================
FINAL ANALYSIS: DEPARTMENTAL ATTENDANCE TRENDS
===============================================================================
*/

SELECT *,

    -- Retrieve previous-period attendance rates
    LAG(no_show_rate) OVER attendance_window
        AS previous_no_show_rate,

    LAG(cancellation_rate) OVER attendance_window
        AS previous_cancellation_rate,

    -- Calculate percentage-point changes
    no_show_rate - LAG(no_show_rate) OVER attendance_window
        AS no_show_rate_change,

    cancellation_rate - LAG(cancellation_rate) OVER attendance_window
        AS cancellation_rate_change,

    -- Classify no-show rate trends
    CASE
        WHEN LAG(no_show_rate) OVER attendance_window IS NULL
            THEN 'No Prior Period'
        WHEN no_show_rate < LAG(no_show_rate) OVER attendance_window
            THEN 'Improving'
        WHEN no_show_rate > LAG(no_show_rate) OVER attendance_window
            THEN 'Worsening'
        ELSE 'Stable'
    END AS no_show_trend,

    -- Classify cancellation rate trends
    CASE
        WHEN LAG(cancellation_rate) OVER attendance_window IS NULL
            THEN 'No Prior Period'
        WHEN cancellation_rate < LAG(cancellation_rate) OVER attendance_window
            THEN 'Improving'
        WHEN cancellation_rate > LAG(cancellation_rate) OVER attendance_window
            THEN 'Worsening'
        ELSE 'Stable'
    END AS cancellation_trend

FROM Appointment_Summary

-- Reusable window definition
-- Prevent comparisons across departments and reporting granularities
WINDOW attendance_window AS (
    PARTITION BY department_id, time_intervals
    ORDER BY start_time
)

ORDER BY department_id,
    time_intervals,
    start_time;

/*
===============================================================================
BUSINESS FINDINGS
===============================================================================

1. OVERALL ATTENDANCE PERFORMANCE

   Total appointments increased from 3,392 in 2024 to 3,483 in 2025.

   The overall no-show rate remained relatively stable, increasing
   from 8.37% to 8.38%.

   The overall cancellation rate increased slightly from 8.76%
   to 8.79%.

   Increased appointment volume was not accompanied by a substantial
   deterioration in overall attendance rates.


2. IMPROVING DEPARTMENTS

   Cardiology:
   - No-show rate decreased from 10.73% to 9.89%.
   - Cancellation rate decreased from 10.36% to 8.17%.
   - Improvement was observed across both attendance metrics.

   General Surgery:
   - No-show rate decreased from 6.84% to 6.37%.
   - Cancellation rate decreased from 9.47% to 8.33%.


3. DEPARTMENTS REQUIRING FURTHER INVESTIGATION

   Pulmonology:
   - No-show rate increased from 6.88% to 9.13%.
   - Represented the largest annual no-show rate increase
     across the departments analyzed.

   Endocrinology:
   - No-show rate increased from 6.91% to 8.89%.
   - Further analysis should investigate potential scheduling
     and patient attendance factors.

   Primary Care:
   - No-show rate decreased from 9.68% to 5.21%.
   - Cancellation rate increased from 5.38% to 11.46%.
   - Improvement in one metric does not necessarily indicate
     an improvement in overall appointment attendance.


4. QUARTERLY PERFORMANCE

   General Surgery experienced an increase in its no-show rate
   from 6.67% in Q1 2026 to 16.13% in Q2 2026.

   No-show appointments increased from 3 to 10, while total
   appointments increased from 45 to 62.

   This warrants further investigation, although the relatively
   small appointment volume should be considered.


5. BUSINESS RECOMMENDATIONS

   - Investigate attendance patterns by provider and appointment type
     within departments experiencing worsening performance.

   - Evaluate appointment reminder and scheduling practices.

   - Investigate whether cancellations are subsequently rescheduled,
     if supporting data is available.

   - Compare attendance practices in improving departments against
     departments with worsening attendance rates.

   - Establish business-defined thresholds for meaningful changes
     in attendance performance.


6. DATA VALIDATION AND LIMITATIONS

   - Validate appointment counts against the source appointments table.

   - Confirm that joins preserve one row per appointment before
     expanding records across reporting granularities.

   - Monthly, quarterly, and yearly results must not be summed
     together because each appointment contributes to all three.

   - Overall rates must be calculated from aggregate counts rather
     than unweighted averages of departmental percentages.

   - The 2026 reporting year and Q3 2026 are incomplete.
     August 2026 coverage also requires validation.

   - LAG() retrieves the previous available reporting row, which
     may not represent the immediately preceding calendar period
     if reporting periods are missing.

   - Small appointment volumes can produce substantial rate
     fluctuations from relatively few missed appointments.

   - Trend classifications use rounded rates and do not distinguish
     operationally meaningful changes from minor fluctuations.

   - The analysis identifies attendance patterns but does not
     establish the underlying causes of those patterns.

===============================================================================
*/