
/*
========================================================
QUESTION 3: NO-SHOW AND CANCELLATION ANALYSIS
========================================================

BUSINESS QUESTION:
Calculate appointment no-show and cancellation
rates by department, provider, and appointment type.
Identify areas with the highest missed-appointment
rates.

OBJECTIVE:
Analyze patient appointment attendance patterns
to identify departments, providers, and appointment
types experiencing elevated no-show and cancellation
rates.

APPROACH:
1. Use appointments as the primary data source.

2. Join providers and departments to identify
   the department associated with each provider.

3. Use GROUPING SETS to aggregate data by:
   - Department
   - Provider
   - Appointment Type

4. Use GROUPING() and CASE to identify each
   analysis level and create readable labels.

5. Use FILTER to count no-shows and cancellations
   without excluding other appointment statuses.

6. Calculate:
   - No-Show Rate
   - Cancellation Rate
   - Combined Missed-Appointment Rate

7. Rank categories by their combined missed rate
   to identify areas needing further investigation.

CTEs:
- Appointments_Summary:
  Aggregates appointment counts, no-shows, and
  cancellations across three analysis levels.

FINAL ANALYSIS:
Compare missed-appointment rates and volumes
across departments, providers, and appointment
types to identify operational concerns.

========================================================
*/

WITH Appointments_Summary AS (

    SELECT

        -- Identify which grouping level each row represents.
        -- GROUPING() returns 0 when the column is included
        -- in the current grouping set.

        CASE
            WHEN GROUPING(d.department_id) = 0
                THEN 'Department'

            WHEN GROUPING(p.provider_id) = 0
                THEN 'Provider'

            ELSE 'Appointment Type'

        END AS Analysis_Level,


        -- Display the appropriate category name
        -- based on the current analysis level.

        CASE
            WHEN GROUPING(d.department_id) = 0
                THEN d.department_name

            WHEN GROUPING(p.provider_id) = 0
                THEN CONCAT('Provider ', p.provider_id)

            ELSE a.appointment_type

        END AS category,


        -- Count all scheduled appointments.

        COUNT(a.appointment_id) AS total_appointments,


        -- Count appointments with a No-Show status.
        -- FILTER applies only to this COUNT.

        COUNT(*) FILTER (
            WHERE a.status = 'No-Show'
        ) AS total_no_shows,


        -- Count appointments with a Cancelled status.

        COUNT(*) FILTER (
            WHERE a.status = 'Cancelled'
        ) AS total_cancelled


    FROM appointments a

    -- Connect appointments to their assigned providers.

    INNER JOIN providers p
        ON a.provider_id = p.provider_id

    -- Identify the department associated with each provider.

    INNER JOIN departments d
        ON p.department_id = d.department_id


    -- Aggregate all three analysis levels in one query.
    -- Department ID and name are grouped together
    -- to prevent duplicate department summaries.

    GROUP BY GROUPING SETS (
        (d.department_id, d.department_name),
        (p.provider_id),
        (a.appointment_type)
    )

)


/*
========================================================
FINAL QUERY: APPOINTMENT PERFORMANCE METRICS
========================================================

Calculate appointment attendance percentages.

100.0 ensures decimal division rather than
integer division.

NULLIF prevents division-by-zero errors.

Missed Rate combines no-shows and cancellations
into one operational performance metric.

========================================================
*/

SELECT

    analysis_level,
    category,

    total_appointments,
    total_no_shows,
    total_cancelled,


    -- Percentage of appointments marked No-Show.

    ROUND(
        100.0 * total_no_shows
        / NULLIF(total_appointments, 0),
        2
    ) AS no_show_rate,


    -- Percentage of appointments marked Cancelled.

    ROUND(
        100.0 * total_cancelled
        / NULLIF(total_appointments, 0),
        2
    ) AS cancellation_rate,


    -- Combined percentage of missed appointments.

    ROUND(
        100.0 * (total_no_shows + total_cancelled)
        / NULLIF(total_appointments, 0),
        2
    ) AS missed_rate


FROM Appointments_Summary


-- Display departments first, providers second,
-- and appointment types third.
--
-- Within each level, rank by the highest
-- combined missed-appointment rate.
--
-- Use appointment volume to break rate ties.

ORDER BY

    CASE analysis_level
        WHEN 'Department' THEN 1
        WHEN 'Provider' THEN 2
        WHEN 'Appointment Type' THEN 3
    END,

    missed_rate DESC,
    total_appointments DESC;


/*
========================================================
BUSINESS FINDINGS
========================================================

FINDING 1: OVERALL APPOINTMENT PERFORMANCE

Across 9,200 scheduled appointments:

- Total No-Shows: 762
- Total Cancellations: 816
- Total Missed Appointments: 1,578
- Overall Missed-Appointment Rate: 17.15%

Approximately 17 out of every 100 appointments
resulted in a no-show or cancellation.


FINDING 2: DEPARTMENT PERFORMANCE

Cardiology recorded the highest combined
missed-appointment rate at 19.31%.

- Total Appointments: 1,450
- No-Shows: 136
- Cancellations: 144
- Total Missed: 280

Cardiology's missed rate exceeded the overall
rate by approximately 2.16 percentage points.

Emergency Medicine had the second-highest
department missed rate at 17.53%.


FINDING 3: PROVIDER PERFORMANCE

Provider 24 recorded the highest combined
missed-appointment rate at 24.32%.

- Total Appointments: 292
- No-Shows: 34
- Cancellations: 37
- Total Missed: 71

Provider 23 ranked second at 21.09%.

These results identify providers whose appointment
attendance patterns warrant further investigation.


FINDING 4: APPOINTMENT TYPE PERFORMANCE

Telehealth recorded the highest combined
missed-appointment rate at 18.31%.

- Total Appointments: 781
- No-Shows: 81
- Cancellations: 62

Follow-up appointments accounted for the largest
number of missed appointments:

- Total Appointments: 3,823
- No-Shows: 314
- Cancellations: 359
- Total Missed: 673
- Missed Rate: 17.60%

This demonstrates the importance of comparing
both percentages and absolute appointment counts.


BUSINESS RECOMMENDATIONS:

1. Investigate appointment scheduling and patient
   attendance patterns within Cardiology.

2. Review Provider 24's scheduling and attendance
   trends to identify potential contributing factors.

3. Evaluate telehealth appointment reminders and
   patient access processes.

4. Prioritize follow-up appointment attendance
   initiatives because this category accounts
   for the largest number of missed appointments.

5. Monitor attendance metrics over time to
   evaluate whether operational changes improve
   appointment completion rates.

NOTE:
These findings identify patterns and opportunities
for investigation. They do not establish the
underlying causes of missed appointments.

========================================================
END OF QUESTION 3
========================================================
*/
