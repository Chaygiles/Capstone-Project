/*
====================================================================
QUESTION 17: NEW VS. RETURNING PATIENT ANALYSIS
====================================================================

BUSINESS QUESTION:
Identify new and returning patients based on encounter history.
Analyze patient counts, encounter volumes, and changes in
patient utilization over time.

OBJECTIVE:
1. Identify each patient's first recorded encounter.
2. Calculate monthly unique patient counts and encounter volumes.
3. Classify patients as new or returning for each month.
4. Identify patient acquisition and utilization trends.

APPROACH:
CTE 1: Patient_Encounter_History
    - Retrieve encounter records from the encounters table.
    - Use MIN() OVER (PARTITION BY patid) to identify each
      patient's earliest recorded encounter.
    - Preserve individual encounter records for monthly analysis.

FINAL ANALYSIS:
    - Group encounter records by month.
    - COUNT(DISTINCT patid) calculates unique patients.
    - COUNT(encounter_id) calculates total encounters.
    - FILTER (WHERE ...) separates new and returning patients.

BUSINESS DEFINITIONS:
New Patient:
    A patient whose first recorded encounter occurred
    during the reporting month.

Returning Patient:
    A patient whose first recorded encounter occurred
    before the reporting month.

NOTE:
Patients with multiple encounters during their first month
are counted as one new patient, not returning patients.

====================================================================
BUSINESS FINDINGS
====================================================================

1. NEW PATIENT ACQUISITION

    - January 2024 recorded 142 new patients.
    - January 2025 recorded 33 new patients.
    - January 2026 recorded 3 new patients.
    - July 2026 recorded only 1 new patient.

    FINDING:
    Newly observed patient volume declined substantially
    throughout the reporting period.

    BUSINESS IMPLICATION:
    This may indicate a potential patient acquisition concern.
    However, declining first-time encounters could also result
    from the limited patient population in the synthetic dataset.

    Further validation is required before concluding that
    patient acquisition performance has deteriorated.


2. RETURNING PATIENT UTILIZATION

    - January 2024 recorded 0 returning patients.
    - January 2025 recorded 219 returning patients.
    - January 2026 recorded 265 returning patients.
    - July 2026 recorded 286 returning patients.

    FINDING:
    Returning patients represent an increasingly large share
    of monthly patient utilization.

    In July 2026, approximately 99.65% of unique patients
    were classified as returning patients.

    BUSINESS IMPLICATION:
    Returning patients contribute substantially to encounter
    volume and ongoing healthcare utilization.

    However, returning utilization does not automatically
    indicate patient loyalty or successful retention.

    Repeat encounters may involve chronic disease management,
    ongoing treatment, or potentially avoidable readmissions.


3. MONTHLY PATIENT UTILIZATION

    - January 2024: 142 unique patients, 152 encounters.
    - January 2025: 252 unique patients, 285 encounters.
    - January 2026: 268 unique patients, 297 encounters.
    - July 2026: 287 unique patients, 312 encounters.

    FINDING:
    Monthly utilization remained relatively stable throughout
    much of 2025 and early 2026 despite decreasing numbers
    of new patients.

    July 2026 recorded the highest monthly unique patient
    count in the supplied results.

    BUSINESS IMPLICATION:
    Existing patients appear to account for most of the
    organization's observed utilization.

    Additional analysis could examine encounter frequency,
    diagnosis categories, and provider utilization.


4. DATA LIMITATIONS

    - The dataset contains synthetic healthcare records.
    - The population may be fixed or artificially limited.
    - First recorded encounter does not necessarily indicate
      the patient's first visit to the organization.
    - No geographic or demographic evidence establishes
      the organization's market size.
    - Patient acquisition costs cannot be calculated
      without relevant marketing and expense data.
    - August 2026 may represent an incomplete reporting month.

    These limitations prevent definitive conclusions about
    patient acquisition, retention, or market demand.


====================================================================
BUSINESS RECOMMENDATIONS
====================================================================

1. PATIENT ACQUISITION

    Validate whether declining new patient counts reflect
    genuine operational trends or synthetic data limitations.

    If confirmed using real operational data, investigate
    referral patterns, geographic demand, and marketing
    performance before recommending additional investment.


2. PATIENT UTILIZATION

    Analyze encounter frequency, diagnosis categories,
    and acute-care utilization to understand why
    existing patients continue returning.


3. PROVIDER PERFORMANCE

    Evaluate provider utilization and procedure activity
    to identify potential opportunities for improving
    patient access and operational efficiency.


4. FINANCIAL ANALYSIS

    Examine allowed amounts, collections, and payments
    associated with patient encounters.

    Actual cost per patient and acquisition ROI require
    additional operating expense and marketing data.


====================================================================
DATA VALIDATION
====================================================================

1. New Patients + Returning Patients = Unique Patients
   for each reporting month, assuming valid patient IDs
   and encounter dates.

2. Total Encounters >= Unique Patients
   when each encounter has a valid patient ID.

3. A patient may have multiple encounters during one month
   but is counted only once in monthly unique patient totals.

4. Confirm encounter dates and patient IDs are complete.

5. Review reporting period completeness before comparing
   monthly performance.

====================================================================
*/

WITH Patient_Encounter_History AS (
    SELECT
        patid,
        encounter_id,
        encounter_date,

        -- Identify each patient's earliest recorded encounter.
        MIN(encounter_date) OVER (
            PARTITION BY patid
        ) AS first_visit

    FROM encounters
)

SELECT
    -- Monthly reporting period.
    DATE_TRUNC('month', encounter_date) AS monthly_visits,

    -- Count unique patients who received care during the month.
    COUNT(DISTINCT patid) AS unique_patients,

    -- Count all encounter records during the month.
    COUNT(encounter_id) AS total_visits,

    -- Patients whose first recorded encounter occurred this month.
    COUNT(DISTINCT patid) FILTER (
        WHERE DATE_TRUNC('month', first_visit)
            = DATE_TRUNC('month', encounter_date)
    ) AS new_patients,

    -- Patients whose first recorded encounter occurred earlier.
    COUNT(DISTINCT patid) FILTER (
        WHERE DATE_TRUNC('month', first_visit)
            < DATE_TRUNC('month', encounter_date)
    ) AS returning_patients

FROM Patient_Encounter_History

GROUP BY
    DATE_TRUNC('month', encounter_date)

ORDER BY
    monthly_visits ASC;