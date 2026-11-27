/*
===============================================================================
QUESTION 21: PATIENT COLLECTION PERFORMANCE TRENDS
===============================================================================

BUSINESS QUESTION:
Analyze patient financial responsibility, payments collected, outstanding
balances, and collection rates over time. Identify trends in collection
performance.

OBJECTIVE:
Determine how much patients owed on claims created each month, how much
they paid toward those claims, and which claim months warrant review
because of a low collection rate or a large outstanding balance.

APPROACH:
1. Filter payments to amounts paid by patients.
2. Sum patient payments by claim_id so each claim has one payment total.
3. Left join those totals to claims to retain claims with no patient payment.
4. Group claims by claim month and sum responsibility and collections.
5. Calculate the outstanding balance and collection rate for each month.

DATA GRAIN:
One row per claim month. A patient payment made in March toward a January
claim counts toward January's collections. Each balance reflects all payments
recorded in the dataset for that month's claims.

===============================================================================
CTE: PATIENT PAYMENTS
===============================================================================
*/

WITH Patient_Payments AS (
    SELECT
        claim_id,

        -- Combine installments before joining to claims. This prevents
        -- a claim's responsibility from being repeated for each payment.
        SUM(amount) AS patient_paid

    FROM payments
    WHERE payment_source = 'Patient'
    GROUP BY claim_id
),

/*
===============================================================================
CTE: MONTHLY COLLECTIONS
===============================================================================
*/

Monthly_Collections AS (
    SELECT
        DATE_TRUNC('month', c.claim_date)::date AS claim_month,

        -- The join preserves one row per claim, so COUNT(*) counts claims.
        COUNT(*) AS total_claims,
        SUM(c.pat_responsibility) AS total_patient_responsibility,

        -- An unpaid claim contributes its full responsibility and $0 collected.
        SUM(COALESCE(p.patient_paid, 0)) AS total_patient_collected

    FROM claims c
    LEFT JOIN Patient_Payments p
        ON c.claim_id = p.claim_id

    GROUP BY claim_month
)

/*
===============================================================================
FINAL ANALYSIS: MONTHLY PATIENT COLLECTION PERFORMANCE
===============================================================================
*/

SELECT *,
    -- Calculate the dollar amount still owed by patients on claims from this month.
    -- A month with zero responsibility has an undefined outstanding balance.

    -- Calculate how much patients still owe on claims from this month.
    total_patient_responsibility - total_patient_collected
        AS outstanding_balance,

    -- Calculate the percentage of patient dollars owed that were collected.
    -- A month with zero responsibility has an undefined collection rate.
    ROUND(
        100.0 * total_patient_collected
        / NULLIF(total_patient_responsibility, 0), 2
    ) AS collection_rate_pct

FROM Monthly_Collections
ORDER BY claim_month;

/*
===============================================================================
BUSINESS FINDINGS
===============================================================================

1. OVERALL PATIENT COLLECTION PERFORMANCE

   Across 8,477 claims from January 2024 through August 2026, patients
   were responsible for $2,308,289.67.

   Patient payments totaled $1,320,580.70, producing an overall
   collection rate of 57.21%. The remaining balance was $987,708.97.


2. ANNUAL IMPROVEMENT MASKED A SECOND-HALF DECLINE IN 2025

   The collection rate increased from 55.07% for 2024 claims to 57.22%
   for 2025 claims. Within 2025, the two halves of the year differed:

   January–June 2025:
   - Patient responsibility totaled $480,880.69.
   - Patients paid $300,129.42, leaving $180,751.27 outstanding.
   - The collection rate was 62.41%.

   July–December 2025:
   - Patient responsibility totaled $412,638.18.
   - Patients paid $211,110.97, leaving $201,527.21 outstanding.
   - The collection rate was 51.16%.

   The second-half collection rate was 11.25 percentage points lower.
   Although patients owed $68,242.51 less on second-half claims,
   those claims had $20,775.94 more outstanding.


3. CLAIM MONTHS REQUIRING FURTHER INVESTIGATION

   September 2025 had the lowest collection rate at 43.02%. Patients
   paid $31,077.44 of $72,241.23 owed, leaving $41,163.79 outstanding.
   January 2025 had the highest collection rate at 69.02%.

   October 2024 had the largest outstanding balance at $47,467.44.
   Its collection rate was 47.61% on $90,604.41 of responsibility.

   The review priority depends on the business question. September 2025
   warrants review for the smallest share collected. October 2024
   warrants review for the largest dollar balance.


4. FIRST-HALF 2026 PERFORMANCE

   The collection rate was 60.42% for January–June 2026, up from 51.16%
   for July–December 2025. Compared with the same six months of 2025,
   the rate was 1.99 percentage points lower.

   The comparison period matters when reporting whether collections
   improved. The 2026 results show a rebound from late 2025 while
   remaining below the prior year's first-half rate.


5. BUSINESS RECOMMENDATIONS

   - Investigate September 2025 by separating claims with no patient
     payment from partially paid claims. This shows which group
     accounts for more of the $41,163.79 outstanding.

   - Review the largest open balances from October 2024 to determine
     whether a small number of claims account for much of the total.

   - Compare the share collected within 90 days of each claim date.
     Include only claims with 90 days of observable payment history
     so each claim has the same opportunity to receive payment.


6. DATA VALIDATION AND LIMITATIONS

   - The 32 monthly rows sum to 8,477 claims. To validate the join,
     reconcile that count and $2,308,289.67 of responsibility directly
     to claims, and reconcile $1,320,580.70 collected to payments
     filtered to payment_source = 'Patient'.

   - For every month, patient collections plus outstanding balance
     equals patient responsibility.

   - Calculate annual and half-year collection rates by dividing total
     collections by total responsibility for the entire period.
     Averaging monthly percentages would give each month equal weight
     even when the dollars owed differ substantially.

   - A claim month's balance can change when later payments arrive.
     This query measures the balance remaining on that month's claims
     as of the dataset cutoff. A historical month-end balance would
     require filtering payments by payment_date.

   - Newer claims have had less time to receive payment. Differences
     in observed collection rates alone cannot establish whether
     the collection team's performance changed.

   - Claim dates end during August 2026. August and full-year 2026
     therefore have incomplete claim volume.

===============================================================================
*/