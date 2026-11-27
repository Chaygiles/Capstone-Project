
/*
========================================================
QUESTION 2: DEPARTMENT REVENUE ANALYSIS
========================================================

BUSINESS QUESTION:
How do total billed, allowed, insurer-paid, and
collected amounts compare across healthcare departments?

OBJECTIVE:
Analyze department-level financial performance to
identify revenue trends, collection efficiency,
and opportunities for financial improvement.

APPROACH:
1. Aggregate payments by claim and patient using a CTE.
2. Join departments, encounters, and claims.
3. LEFT JOIN the aggregated payment records.
4. Calculate total claims, billed, allowed,
   collected, and insurer-paid amounts.
5. Rank departments by total collected revenue.

CTE:
Payment_Summary:
- Calculates total payments by claim and patient.
- Prevents one-to-many joins from inflating revenue.

========================================================
*/

WITH Payment_Summary AS (
    SELECT claim_id, patid,
        SUM(amount) AS Amount_Paid
    FROM payments
    GROUP BY claim_id, patid
)

SELECT d.department_id,
    d.department_name,
    COUNT(DISTINCT c.claim_id) AS Total_Claims,
    SUM(c.billed_amount) AS Total_Billed,
    SUM(c.allowed_amount) AS Total_Allowed,
    COALESCE(SUM(p.Amount_Paid), 0) AS Total_Collected,
    SUM(c.paid_amount) AS Total_Insurer_Paid
FROM departments d
INNER JOIN encounters e
    ON e.department_id = d.department_id
INNER JOIN claims c
    ON c.encounter_id = e.encounter_id
LEFT JOIN Payment_Summary p
    ON p.claim_id = c.claim_id
    AND p.patid = c.patid
GROUP BY d.department_id, d.department_name
ORDER BY Total_Collected DESC;


/*
========================================================
FINAL BUSINESS ANALYSIS
========================================================

OVERALL FINANCIAL PERFORMANCE:

Total Claims:         8,477
Total Billed:         $10,847,856.28
Total Allowed:        $8,259,136.09
Total Collected:      $6,487,465.65
Total Insurer Paid:   $5,166,884.95

--------------------------------------------------------
KEY FINDINGS
--------------------------------------------------------

1. EMERGENCY MEDICINE - HIGHEST TOTAL COLLECTIONS

   - Total Claims: 2,526
   - Total Billed: $4,407,279.77
   - Total Collected: $2,668,666.58
   - Collection-to-Allowed Ratio: 79.34%

   Emergency Medicine generated the highest
   collections and claim volume across all
   seven departments.

   BUSINESS INSIGHT:
   Emergency Medicine is the largest contributor
   to overall collected revenue, accounting for
   approximately 41.14% of total collections.


2. CARDIOLOGY - HIGHEST COLLECTION RATIO

   - Total Claims: 1,191
   - Total Allowed: $1,181,908.40
   - Total Collected: $962,972.36
   - Collection-to-Allowed Ratio: 81.48%

   Cardiology achieved the highest ratio of
   collections to allowed amounts.

   BUSINESS INSIGHT:
   Cardiology collected the greatest percentage
   of allowed revenue among the departments,
   narrowly outperforming General Surgery.


3. GENERAL SURGERY - HIGH REVENUE PER CLAIM

   - Total Claims: 502
   - Total Billed: $1,769,201.90
   - Total Collected: $1,091,969.98
   - Average Collections Per Claim: $2,175.24

   General Surgery generated the third-highest
   collections despite having fewer claims
   than several other departments.

   BUSINESS INSIGHT:
   General Surgery demonstrates that high
   collection totals are not solely dependent
   on claim volume. Revenue per claim is also
   an important financial performance metric.


4. ENDOCRINOLOGY - LOWEST COLLECTION RATIO

   - Total Claims: 1,093
   - Total Allowed: $324,113.32
   - Total Collected: $226,540.54
   - Collection-to-Allowed Ratio: 69.90%

   Endocrinology recorded the lowest ratio
   of collections to allowed amounts.

   BUSINESS INSIGHT:
   Further investigation into payment timing,
   outstanding balances, and claim statuses
   could help explain the lower collection ratio.


5. PRIMARY CARE - LOWEST TOTAL COLLECTIONS

   - Total Claims: 201
   - Total Billed: $80,689.90
   - Total Collected: $45,309.25

   Primary Care had the lowest claim volume
   and total collected revenue.

   BUSINESS INSIGHT:
   Lower collections may be associated with
   lower claim volume rather than poor
   collection performance.

--------------------------------------------------------
BUSINESS RECOMMENDATIONS
--------------------------------------------------------

1. Monitor Emergency Medicine's financial
   performance because it contributes the
   largest share of total collections.

2. Investigate Endocrinology's collection
   ratio to identify potential payment delays
   or outstanding balances.

3. Compare average collections per claim
   across departments to distinguish
   high-volume from high-revenue services.

4. Analyze monthly and quarterly collection
   trends to identify changes in department
   financial performance.

--------------------------------------------------------
TECHNICAL NOTES
--------------------------------------------------------

- The Payment_Summary CTE aggregates payment
  records before joining them to claims.

- This prevents row multiplication when
  multiple payments exist for one claim.

- LEFT JOIN preserves claims without
  corresponding payment records.

- COALESCE handles NULL collection totals
  by returning zero.

- COUNT(DISTINCT) counts unique claims.

- INNER JOIN excludes departments without
  matching encounters and claims.

- Collection-to-Allowed Ratio:
  Total_Collected / Total_Allowed * 100

- Average Collections Per Claim:
  Total_Collected / Total_Claims

- Assumes claims.paid_amount represents insurer
  payments and payments.amount represents actual
  collections. Verify against the data dictionary.

- A lower collection ratio does not necessarily
  indicate overdue balances or poor performance.

========================================================
*/
