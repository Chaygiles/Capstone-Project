
/*
========================================================
QUESTION 1: PATIENT VOLUME AND ENCOUNTER TRENDS
========================================================

BUSINESS QUESTION:
Analyze total healthcare encounters and unique
patients by month, quarter, and year. Identify
patient utilization patterns over time.

OBJECTIVE:
Evaluate patient encounter volume and unique patient
activity to identify utilization trends, changes in
patient demand, and opportunities for operational
improvements.

APPROACH:
1. Use the encounters table because it contains
   encounter_id, patid, and encounter_date.

2. CROSS JOIN with VALUES to generate three
   reporting periods: month, quarter, and year.

3. Use DATE_TRUNC() to group encounter dates
   into their corresponding reporting periods.

4. COUNT(encounter_id) to calculate total encounters.

5. COUNT(DISTINCT patid) to calculate unique patients
   within each reporting period.

6. Calculate average encounters per unique patient
   to measure encounter frequency.

7. GROUP BY reporting period and period start date.

8. Sort by reporting level and most recent date.

========================================================
BUSINESS FINDINGS
========================================================

1. ANNUAL ENCOUNTER VOLUME

2024:
- Total Encounters: 3,172
- Unique Patients: 1,306
- Average Encounters per Patient: 2.43

2025:
- Total Encounters: 3,194
- Unique Patients: 1,292
- Average Encounters per Patient: 2.47

2026 (Partial Year):
- Total Encounters: 2,111
- Unique Patients: 1,137
- Average Encounters per Patient: 1.86

ANALYSIS:
Total encounters increased approximately 0.7%
between 2024 and 2025, while unique patient
volume decreased approximately 1.1%.

Average encounters per patient increased from
2.43 to 2.47, suggesting slightly higher
encounter frequency among the patient population.

However, the aggregated results do not establish
whether this increase was driven by frequent
visitors or broader changes in patient utilization.

========================================================
2. QUARTERLY ENCOUNTER TRENDS
========================================================

2024:
Q1: 667 encounters
Q2: 851 encounters
Q3: 843 encounters
Q4: 811 encounters

2025:
Q1: 781 encounters
Q2: 809 encounters
Q3: 819 encounters
Q4: 785 encounters

2026 (Partial Year):
Q1: 806 encounters
Q2: 866 encounters
Q3: 439 encounters (July and August only)

ANALYSIS:
Q2 and Q3 consistently recorded relatively high
encounter volumes across both complete years.

Q1 encounter volume increased approximately 17.1%
between 2024 and 2025.

Q2 2026 recorded 866 encounters, the highest
quarterly volume in the available results.

These patterns suggest that staffing, provider
availability, and scheduling capacity may require
additional attention during higher-volume periods.

Additional years of data are needed to confirm
a recurring seasonal pattern.

========================================================
3. MONTHLY ENCOUNTER TRENDS
========================================================

2024:
- Highest Month: June (311 encounters)

2025:
- Highest Months: January and August
  (285 encounters each)

2026:
- Highest Month: July (312 encounters)
- August: 127 encounters

ANALYSIS:
Monthly encounter volumes fluctuate throughout
the reporting period.

July 2026 recorded the highest monthly encounter
volume in the available dataset.

August 2026 recorded only 127 encounters.
This decline should be investigated because
August may contain incomplete reporting data.

========================================================
BUSINESS RECOMMENDATIONS
========================================================

1. STAFFING AND RESOURCE ALLOCATION
Review staffing levels, provider availability,
and appointment capacity during historically
higher-volume periods, particularly Q2 and Q3.

2. PATIENT UTILIZATION ANALYSIS
Investigate repeat encounter patterns to identify
patients requiring ongoing treatment, scheduled
follow-up care, or frequent acute-care visits.

3. FOLLOW-UP APPOINTMENT ANALYSIS
Examine appointment completion rates and
clinically appropriate follow-up patterns
to identify opportunities to improve care
coordination and patient access.

4. DEPARTMENT-LEVEL ANALYSIS
Identify which departments contribute the
highest encounter volumes and evaluate whether
resources align with patient demand.

5. PATIENT ACQUISITION
Where referral or geographic data is available,
investigate patient origins and referral patterns
to identify opportunities for targeted outreach.

6. CONTINUOUS REPORTING
Monitor encounter volume and unique patient
counts monthly and quarterly to identify
unexpected changes in utilization.

========================================================
DATA LIMITATIONS
========================================================

- The 2026 data extends through August and is
  not directly comparable with complete years.

- August 2026 may be incomplete.

- Unique patient counts do not distinguish
  new patients from returning patients.

- Encounter frequency alone cannot determine
  medical necessity or patient satisfaction.

- Revenue impacts require additional claims
  and payment analysis.

========================================================
FINAL BUSINESS ANALYSIS
========================================================

Healthcare encounter volume remained relatively
stable between 2024 and 2025, increasing 0.7%,
while unique patient volume declined 1.1%.

Average encounters per patient increased slightly,
indicating modest growth in encounter frequency.

Quarterly analysis identified Q2 and Q3 as
relatively high-volume periods during both
complete reporting years.

The organization should investigate repeat patient
utilization and department-level demand while
using recurring encounter reports to improve
staffing, scheduling, and operational planning.

========================================================
*/

-- FINAL SQL QUERY

SELECT
    periods.time_period,

    -- Beginning date of the reporting period
    DATE_TRUNC(
        periods.time_period,
        e.encounter_date
    ) AS period_start,

    -- Total healthcare encounters
    COUNT(e.encounter_id) AS total_encounters,

    -- Distinct patients within each reporting period
    COUNT(DISTINCT e.patid) AS unique_patients,

    -- Average encounters per unique patient
    ROUND(
        COUNT(e.encounter_id) * 1.0
        / NULLIF(COUNT(DISTINCT e.patid), 0),
        2
    ) AS avg_encounters_per_patient

FROM encounters e

-- Generate monthly, quarterly, and yearly reporting levels
CROSS JOIN (
    VALUES
        ('month'),
        ('quarter'),
        ('year')
) AS periods(time_period)

-- Aggregate encounters independently for each period
GROUP BY
    periods.time_period,
    DATE_TRUNC(
        periods.time_period,
        e.encounter_date
    )

-- Display month, quarter, and year in descending date order
ORDER BY
    CASE periods.time_period
        WHEN 'month' THEN 1
        WHEN 'quarter' THEN 2
        ELSE 3
    END,
    period_start DESC;
