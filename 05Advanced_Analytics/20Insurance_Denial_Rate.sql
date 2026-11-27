/*
===============================================================================
QUESTION 20: INSURANCE CLAIM DENIAL TRENDS
===============================================================================

BUSINESS QUESTION:
Compare claim denial rates across reporting periods, insurance payers,
departments, and diagnosis categories. Identify groups with rising denial rates.

OBJECTIVE:
Identify where denials are increasing and use claim volumes to prioritize
groups for revenue-cycle review.

APPROACH:
1. Join claims to insurance plans, encounters, departments, and diagnoses.
2. Generate monthly, quarterly, and yearly reporting periods using claim_date.
3. Count distinct claims and calculate denial rates for each reporting group.
4. Retrieve the previous available denial rate using LAG().
5. Calculate the percentage-point change between reporting periods.
6. Classify each change as improving, worsening, stable, or no prior period.

DATA GRAIN:
One row per payer, department, or diagnosis category for one reporting
granularity and period. For example, one row covers Apex Health in Q2 2026.

===============================================================================
CTE: CLAIM SUMMARY
===============================================================================
*/

WITH Claim_Summary AS (
    SELECT t.time_intervals,
        DATE_TRUNC(t.time_intervals, c.claim_date) AS start_time,

        -- Identify which grouping set produced the row
        CASE
            WHEN GROUPING(i.payer_name) = 0 THEN 'Payer'
            WHEN GROUPING(dp.department_id) = 0 THEN 'Department'
            ELSE 'Diagnosis Category'
        END AS analysis_level,

        i.payer_name,
        dp.department_id,
        dp.department_name,
        d.diagnosis_category,

        -- An encounter can have several diagnoses. Count each claim once per group.
        COUNT(DISTINCT c.claim_id) AS total_claims,

        COUNT(DISTINCT c.claim_id) FILTER (
            WHERE c.claim_status = 'Denied'
        ) AS denied_claims,

        -- Denominator includes all claim statuses, including Pending
        ROUND(
            100.0 * COUNT(DISTINCT c.claim_id) FILTER (
                WHERE c.claim_status = 'Denied'
            ) / NULLIF(COUNT(DISTINCT c.claim_id), 0), 2
        ) AS denied_rate

    FROM claims c
    INNER JOIN insurance_plans i
        ON c.plan_id = i.plan_id
    INNER JOIN encounters e
        ON c.encounter_id = e.encounter_id
        AND c.patid = e.patid
    INNER JOIN departments dp
        ON e.department_id = dp.department_id
    LEFT JOIN diagnoses d
        ON e.encounter_id = d.encounter_id

    -- Generate multiple reporting granularities
    CROSS JOIN (
        VALUES ('Month'), ('Quarter'), ('Year')
    ) AS t(time_intervals)

    -- Produce independent payer, department, and diagnosis breakdowns
    GROUP BY t.time_intervals,
        DATE_TRUNC(t.time_intervals, c.claim_date),
        GROUPING SETS (
            (i.payer_name),
            (dp.department_id, dp.department_name),
            (d.diagnosis_category)
        )
)

/*
===============================================================================
FINAL ANALYSIS: INSURANCE CLAIM DENIAL TRENDS
===============================================================================
*/

SELECT *,

    -- Retrieve the previous rate for the same group and reporting granularity
    LAG(denied_rate) OVER denial_window
        AS previous_denial_rate,

    -- Display the applicable payer, department, or diagnosis name
    COALESCE(payer_name, department_name, diagnosis_category, 'Unknown')
        AS category,

    -- Calculate the percentage-point change
    denied_rate - LAG(denied_rate) OVER denial_window
        AS change_percentage_points,

    -- Classify denial rate trends
    CASE
        WHEN LAG(denied_rate) OVER denial_window IS NULL
            THEN 'No Prior Period'
        WHEN denied_rate < LAG(denied_rate) OVER denial_window
            THEN 'Improving'
        WHEN denied_rate > LAG(denied_rate) OVER denial_window
            THEN 'Worsening'
        ELSE 'Stable'
    END AS denial_rate_trend

FROM Claim_Summary

-- Reuse the same comparison window for every LAG() expression
WINDOW denial_window AS (
    PARTITION BY time_intervals, analysis_level, payer_name,
                 department_id, diagnosis_category
    ORDER BY start_time
)

ORDER BY time_intervals,
    analysis_level,
    category,
    start_time;

/*
===============================================================================
BUSINESS FINDINGS
===============================================================================

1. OVERALL DENIAL PERFORMANCE

   In 2024, 162 of 3,138 claims were denied (5.16%).
   In 2025, 187 of 3,196 claims were denied (5.85%).

   That was 25 more denials and a 0.69 percentage-point increase.
   Overall rates use the summed counts across payers, including Self Pay.


2. IMPROVING GROUPS: 2024 TO 2025

   CommonCare:
   - Denials fell from 17 of 301 (5.65%) to 10 of 331 (3.02%).
   - Seven fewer claims were denied while claim volume increased by 30.

   Cardiology department:
   - Denials fell from 26 of 440 (5.91%) to 18 of 443 (4.06%).

   Cardiovascular diagnosis category:
   - Denials fell from 40 of 566 (7.07%) to 27 of 575 (4.70%).


3. GROUPS REQUIRING FURTHER INVESTIGATION: 2024 TO 2025

   Federal Senior:
   - Denials rose from 22 of 453 (4.86%) to 32 of 434 (7.37%).
   - Ten more claims were denied despite lower claim volume.

   Primary Care department:
   - Denials rose from 4 of 77 (5.19%) to 8 of 76 (10.53%).
   - This was the largest annual department rate increase (+5.34 points).
     Four additional denials accounted for the change in this small group.

   Gastrointestinal diagnosis category:
   - Denials rose from 4 of 105 (3.81%) to 10 of 105 (9.52%).
   - Claim volume was identical in both years.


4. QUARTERLY PERFORMANCE: Q1 TO Q2 2026

   Overall:
   - Denials rose from 45 of 809 (5.56%) to 55 of 864 (6.37%).
   - The increase was 10 denied claims and 0.81 percentage points.

   Payers:
   - Unity Health had the largest rate increase: 2 of 79 (2.53%) to
     5 of 94 (5.32%), up 2.79 points.
   - Apex Health had the most Q2 denials: 23 of 292 (7.88%), up from
     15 of 250 (6.00%). Its rate rose 1.88 points.
   - CommonCare rose 2.18 points, Federal Senior rose 0.89, and the
     Self Pay category rose 1.59. Northstar Mutual fell 2.33 points.

   Departments:
   - Behavioral Health had the largest increase: 6 of 168 (3.57%) to
     13 of 169 (7.69%). Seven more denials on one additional claim
     raised the rate by 4.12 points.
   - Cardiology rose for two consecutive quarters: 2 of 108 (1.85%)
     in Q4 2025, 4 of 97 (4.12%) in Q1 2026, and 8 of 133 (6.02%)
     in Q2 2026. Its quarterly results show a reversal after its
     annual improvement.
   - General Surgery (+1.95 points), Emergency Medicine (+0.82), and
     Endocrinology (+0.19) also rose. Pulmonology fell 2.25 points.
   - Primary Care fell from 2 of 21 (9.52%) to 0 of 15 (0.00%).

   Diagnosis categories:
   - Behavioral Health had the largest increase: 6 of 175 (3.43%) to
     13 of 174 (7.47%), up 4.04 points.
   - Neurologic rose 3.26 points, from 1 of 50 to 3 of 57.
   - Genitourinary (+1.07), Cardiovascular (+0.90), Endocrine (+0.57),
     Renal (+0.48), and Injury (+0.22) also rose.
   - Symptoms (-0.32), Respiratory (-2.20), and Gastrointestinal
     (-3.69) declined. All changes are in percentage points.

   Monthly comparison:
   - Northstar Mutual rose from 3.33% in January 2024 to 6.25% in
     February, then fell to 2.67% in March. The February increase
     reversed the following month.


5. BUSINESS RECOMMENDATIONS

   - Review the 13 Q2 Behavioral Health department denials by payer.
     Compare them with Q1 to see whether the increase is concentrated.

   - Match the department and diagnosis-category claim IDs before
     describing the combined impact. Both groups recorded 13 Q2 denials.

   - For payer outreach, Apex Health warrants review for denial volume.
     Unity Health warrants review for the size of its rate increase.

   - Review Cardiology across consecutive quarters for recurring issues.
     Use claim-level denial reasons, if available, to investigate causes.


6. DATA VALIDATION AND LIMITATIONS

   - Reconcile one payer-period's total and denied claims against claims
     joined only to insurance_plans. Check that the additional joins
     preserve both counts.

   - A claim may appear in multiple diagnosis categories. Combine groups
     using distinct claim IDs. Summing category counts can double-count.

   - Each claim contributes to monthly, quarterly, and yearly reporting.
     Select one granularity and one analysis level when totaling results.

   - Calculate overall rates from denied and total claim counts. An
     unweighted average gives small and large payers equal influence.

   - Pending claims are included. Differences in pending volume can
     affect comparisons between payers or recent reporting periods.

   - The monthly export ends in August 2026. Q3 and the year are
     incomplete. Confirm August coverage before comparing partial periods.

   - LAG() uses the previous available row. If a group has no claims
     in February, its March monthly row can compare with January.

   - Trend labels use rates rounded to two decimals. Small changes and
     low-volume groups warrant review alongside their underlying counts.

===============================================================================
*/