/*
===============================================================================
QUESTION 22 | REPEAT ACUTE-CARE UTILIZATION TRENDS
===============================================================================

BUSINESS QUESTION
How often does a patient return for emergency or inpatient care within 30, 60,
or 90 days of their previous acute encounter? Compare repeat-utilization rates
across reporting periods, departments, and patient age bands.

RATE DEFINITION
Repeat rate = 100 × repeat encounters within the window / total acute encounters.
The current encounter determines the reporting period, department, and age band.
Each encounter counts once within its reporting group.

DESIGN CHOICE
Q8's vw_repeat_acute_care_encounters can be left joined to eligible encounters
on encounter_id when reporting on Q8's Acute Care specialty group. Q22 includes
emergency and inpatient visits across all departments, so it calculates the
previous visit directly. A patient can return through a different department.

===============================================================================
*/

WITH Acute_Encounters AS (
    -- Filter before LAG so an intervening outpatient visit cannot reset the gap.
    SELECT
        e.patid,
        e.encounter_id,
        e.encounter_date,
        e.encounter_type,
        e.department_id,
        d.department_name,
        LAG(e.encounter_id) OVER patient_visits AS previous_encounter_id,
        LAG(e.encounter_date) OVER patient_visits AS previous_encounter_date
    FROM encounters AS e
    JOIN departments AS d
        ON d.department_id = e.department_id
    WHERE e.encounter_type IN ('Emergency', 'Inpatient')
    WINDOW patient_visits AS (
        PARTITION BY e.patid
        -- Encounter ID breaks ties when two visits occur on the same date.
        ORDER BY e.encounter_date, e.encounter_id
    )
),

Encounter_Details AS (
    -- One row per qualifying encounter. A first observed visit has a NULL gap
    -- and still counts toward total acute encounters.
    SELECT
        a.*,
        a.encounter_date - a.previous_encounter_date AS days_between_visits,
        CASE
            WHEN p.dob IS NULL OR p.dob > a.encounter_date THEN 'Unknown'
            WHEN AGE(a.encounter_date, p.dob) < INTERVAL '18 years' THEN '0-17'
            WHEN AGE(a.encounter_date, p.dob) < INTERVAL '45 years' THEN '18-44'
            WHEN AGE(a.encounter_date, p.dob) < INTERVAL '65 years' THEN '45-64'
            ELSE '65+'
        END AS age_band
    FROM Acute_Encounters AS a
    LEFT JOIN pat AS p
        ON p.patid = a.patid
),

Utilization_Summary AS (
    SELECT
        g.period_type,
        DATE_TRUNC(g.period_type, e.encounter_date)::date AS period_start,
        CASE
            WHEN GROUPING(e.department_id) = 1 AND GROUPING(e.age_band) = 1
                THEN 'Overall'
            WHEN GROUPING(e.age_band) = 1 THEN 'Department'
            WHEN GROUPING(e.department_id) = 1 THEN 'Age band'
            ELSE 'Department and age band'
        END AS analysis_level,
        e.department_id,
        COALESCE(e.department_name, 'All departments') AS department_name,
        COALESCE(e.age_band, 'All ages') AS age_band,
        COUNT(*) AS total_acute_encounters,

        -- Windows are cumulative. A 54-day return counts at 60 and 90 days.
        -- Two distinct encounters on the same date produce a zero-day return.
        COUNT(*) FILTER (WHERE e.days_between_visits BETWEEN 0 AND 30) AS repeats_30d,
        COUNT(*) FILTER (WHERE e.days_between_visits BETWEEN 0 AND 60) AS repeats_60d,
        COUNT(*) FILTER (WHERE e.days_between_visits BETWEEN 0 AND 90) AS repeats_90d
    FROM Encounter_Details AS e
    CROSS JOIN (VALUES ('month'), ('quarter'), ('year')) AS g(period_type)

    -- Calculate each group's denominator from its own encounters.
    GROUP BY g.period_type, period_start, GROUPING SETS (
        (),
        (e.department_id, e.department_name),
        (e.age_band),
        (e.department_id, e.department_name, e.age_band)
    )
)

SELECT
    s.*,
    ROUND(100.0 * repeats_30d / total_acute_encounters, 2) AS repeat_rate_30d_pct,
    ROUND(100.0 * repeats_60d / total_acute_encounters, 2) AS repeat_rate_60d_pct,
    ROUND(100.0 * repeats_90d / total_acute_encounters, 2) AS repeat_rate_90d_pct
FROM Utilization_Summary AS s
-- Uncomment the next line to inspect the overall quarterly trend.
-- WHERE period_type = 'quarter' AND analysis_level = 'Overall'
ORDER BY
    CASE period_type
        WHEN 'month' THEN 1
        WHEN 'quarter' THEN 2
        ELSE 3
    END,
    CASE analysis_level
        WHEN 'Overall' THEN 1
        WHEN 'Department' THEN 2
        WHEN 'Age band' THEN 3
        ELSE 4
    END,
    department_name,
    age_band,
    period_start;

/*
VALIDATION AND INTERPRETATION

1. For every row, verify:
   repeats_30d <= repeats_60d <= repeats_90d <= total_acute_encounters.

2. Within a single reporting period, department counts should sum to the
   overall counts. Age-band counts should also sum to the overall counts.
   Select one analysis level and period type at a time to avoid double counting.

3. Read each rate alongside its denominator, especially for small groups.
   A rise from 8% to 10% is a 2-percentage-point increase.

4. The first 90 days of the dataset have incomplete prior visit history.
   The final year is partial. Compare periods with similar coverage when
   writing business findings.
*/