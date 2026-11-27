
/*
============================================================
QUESTION 18: DEPARTMENT REVENUE GROWTH ANALYSIS
============================================================

BUSINESS QUESTION:
Compare billed, allowed, and collected amounts across
departments and reporting periods. Calculate revenue
growth rates and identify departments experiencing
significant financial changes.

OBJECTIVE:
1. Calculate annual financial totals by department.
2. Compare financial performance year-over-year (YoY).
3. Calculate billed, allowed, and collected growth rates.
4. Identify significant revenue changes and opportunities
   for further financial investigation.

APPROACH:
CTE 1: Yearly_Department_Revenue
    - Reuse vw_encounter_financials.
    - Aggregate financial totals by department and year.

CTE 2: Revenue_Comparison
    - Use LAG() to retrieve previous-year financial totals.
    - PARTITION BY department to prevent cross-department
      comparisons.

FINAL SELECT:
    - Calculate YoY growth percentages.
    - Calculate absolute changes in collected revenue.
    - Compare department financial performance.

NOTES:
- The financial view contains encounter-level totals.
- SUM() rolls these totals up to department-year level.
- Financial amounts are assigned to encounter year,
  not necessarily the year payment was received.
- NULLIF() prevents division-by-zero errors.
- The first reporting year returns NULL growth rates.
============================================================
*/

WITH Yearly_Department_Revenue AS (

    SELECT
        d.department_id,
        d.department_name,
        EXTRACT(YEAR FROM e.encounter_date) AS reporting_year,

        SUM(v.total_billed) AS total_billed,
        SUM(v.total_allowed) AS total_allowed,
        SUM(v.total_collected) AS total_collected

    FROM vw_encounter_financials v

    INNER JOIN encounters e
        ON v.encounter_id = e.encounter_id

    INNER JOIN departments d
        ON v.department_id = d.department_id

    GROUP BY
        d.department_id,
        d.department_name,
        EXTRACT(YEAR FROM e.encounter_date)
),

Revenue_Comparison AS (

    SELECT
        *,

        -- Previous-year billed revenue
        LAG(total_billed) OVER (
            PARTITION BY department_id
            ORDER BY reporting_year
        ) AS previous_year_billed,

        -- Previous-year allowed revenue
        LAG(total_allowed) OVER (
            PARTITION BY department_id
            ORDER BY reporting_year
        ) AS previous_year_allowed,

        -- Previous-year collected revenue
        LAG(total_collected) OVER (
            PARTITION BY department_id
            ORDER BY reporting_year
        ) AS previous_year_collected

    FROM Yearly_Department_Revenue
)

SELECT
    department_id,
    department_name,
    reporting_year,

    -- Current-year financial totals
    total_billed,
    total_allowed,
    total_collected,

    -- Previous-year financial totals
    previous_year_billed,
    previous_year_allowed,
    previous_year_collected,

    -- Absolute change in collected revenue
    total_collected - previous_year_collected
        AS collected_change_amount,

    -- Year-over-year collected revenue growth
    ROUND(
        (total_collected - previous_year_collected)
        / NULLIF(previous_year_collected, 0) * 100,
        2
    ) AS collected_growth_pct,

    -- Year-over-year billed revenue growth
    ROUND(
        (total_billed - previous_year_billed)
        / NULLIF(previous_year_billed, 0) * 100,
        2
    ) AS billed_growth_pct,

    -- Year-over-year allowed revenue growth
    ROUND(
        (total_allowed - previous_year_allowed)
        / NULLIF(previous_year_allowed, 0) * 100,
        2
    ) AS allowed_growth_pct

FROM Revenue_Comparison

ORDER BY department_name, reporting_year DESC;


/*
============================================================
BUSINESS FINDINGS
============================================================

FINDING 1: OVERALL COLLECTIONS REMAINED NEARLY FLAT

From 2024 to 2025, across all seven departments:

2024 Collected Revenue: $2,522,620.03
2025 Collected Revenue: $2,526,444.31

Net Change: +$3,824.28
Growth Rate: +0.15%

Billed amounts increased by approximately 2.21%,
while allowed amounts increased by approximately 3.30%.

BUSINESS IMPACT:
Despite higher billed and allowed amounts, actual
collections remained nearly unchanged.

RECOMMENDATION:
Investigate collection rates, claim denials, outstanding
balances, and payment timing to understand why growth
in billed amounts did not translate into comparable
growth in collections.


FINDING 2: CARDIOLOGY EXPERIENCED THE LARGEST
2025 COLLECTION DECLINE

2024 Collections: $426,128.30
2025 Collections: $317,907.33

Collection Growth: -25.40%
Absolute Change: -$108,220.97

Billed Growth: -20.91%
Allowed Growth: -23.22%

BUSINESS IMPACT:
Cardiology experienced the largest absolute decline
in collected revenue among the seven departments.

RECOMMENDATION:
Investigate encounter volume, procedure mix,
claim denials, and payer reimbursement patterns
to identify potential drivers of the decline.


FINDING 3: PULMONOLOGY DEMONSTRATED STRONG GROWTH

2024 Collections: $419,180.82
2025 Collections: $467,649.03

Collection Growth: +11.56%
Absolute Change: +$48,468.21

Billed Growth: +17.86%
Allowed Growth: +23.06%

BUSINESS IMPACT:
Pulmonology recorded the largest absolute increase
in collected revenue between 2024 and 2025.

RECOMMENDATION:
Investigate encounter volume, service mix, and payer
patterns to determine the drivers of revenue growth.


FINDING 4: EMERGENCY MEDICINE MAINTAINED COLLECTION GROWTH

2024 Collections: $999,165.69
2025 Collections: $1,035,835.13

Collection Growth: +3.67%
Absolute Change: +$36,669.44

Billed Growth: -0.40%
Allowed Growth: +1.34%

BUSINESS IMPACT:
Emergency Medicine increased collections despite
a slight decline in billed amounts.

RECOMMENDATION:
Examine collection effectiveness, reimbursement
patterns, and payment timing to understand the
difference between billed and collected trends.


FINDING 5: PRIMARY CARE HAD THE HIGHEST
PERCENTAGE COLLECTION GROWTH

2024 Collections: $15,450.82
2025 Collections: $17,998.41

Collection Growth: +16.49%
Absolute Change: +$2,547.59

BUSINESS IMPACT:
Primary Care experienced the highest percentage
growth but contributed a relatively small
absolute revenue increase.

RECOMMENDATION:
Evaluate percentage growth alongside actual dollar
changes before prioritizing departmental investments.


FINDING 6: 2026 SHOWS LOWER REPORTED FINANCIAL TOTALS

All seven departments reported lower billed,
allowed, and collected amounts in 2026 than in 2025.

Largest reported collection decreases:

General Surgery: -60.15%
Pulmonology: -50.67%
Emergency Medicine: -38.83%

IMPORTANT LIMITATION:
The completeness of the 2026 reporting period has
not been verified.

These changes should not be interpreted as confirmed
annual revenue deterioration until reporting-period
coverage has been established.

RECOMMENDATION:
Compare equivalent year-to-date periods or complete
years before making financial or operational decisions.


============================================================
EXECUTIVE SUMMARY
============================================================

Across seven departments, total collected revenue
remained nearly flat between 2024 and 2025.

Pulmonology and Emergency Medicine contributed
meaningful positive collection growth, while
Cardiology experienced a substantial decline.

The findings indicate that hospital-wide collection
performance varied considerably by department.

Management should prioritize investigating Cardiology's
decline and the disconnect between billed growth and
collected revenue growth.

Further analysis should examine encounter volumes,
payer reimbursement, claim denials, and collections
to distinguish operational changes from financial
processing or timing effects.

LIMITATIONS:
- Synthetic healthcare dataset.
- Encounter-year reporting, not cash-receipt-year reporting.
- 2026 reporting completeness unverified.
- Findings identify trends, not proven causal drivers.
============================================================
*/
