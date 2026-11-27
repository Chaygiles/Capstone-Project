/*
===============================================================================
QUESTION 23: REVENUE LEAKAGE & INSURANCE PAYER PERFORMANCE
===============================================================================

BUSINESS QUESTION
How do billed, allowed, and received amounts compare across insurance payers?
Which payers show a widening collection gap or a declining collection rate?

DATA GRAIN
One row per payer, reporting interval, and claim period.

METRICS
- Received: Dollars recorded as paid on claims, grouped by claim date.
- Gap: Allowed dollars minus received dollars.
- Collection rate: Received dollars divided by allowed dollars × 100.
- Rate change: Current rate minus the previous reported rate, in percentage points.
===============================================================================
*/

WITH Claim_Summary AS (
    -- Combine all plans for a payer at each reporting interval.
    SELECT
        i.payer_name,
        t.period_type,
        DATE_TRUNC(t.period_type, c.claim_date)::date AS period_start,
        COUNT(*) AS claim_count,
        SUM(c.billed_amount) AS billed,
        SUM(c.allowed_amount) AS allowed,
        COALESCE(SUM(c.paid_amount), 0) AS received
    FROM claims AS c
    INNER JOIN insurance_plans AS i
        ON i.plan_id = c.plan_id
    CROSS JOIN (VALUES ('month'), ('quarter'), ('year')) AS t(period_type)
    GROUP BY
        i.payer_name,
        t.period_type,
        period_start
),
Payment_Summary AS (
    -- Calculate the rate from total dollars. A zero denominator yields NULL.
    SELECT
        *,
        allowed - received AS gap,
        100.0 * received / NULLIF(allowed, 0) AS rate_pct
    FROM Claim_Summary
)
SELECT
    -- List the report columns once so the export has unique column names.
     payer_name,
    period_type,
    period_start,
    claim_count,
    billed,
    allowed,
    received,
    prev_received,
    received - prev_received AS received_change,
    gap,
    prev_gap,
    gap - prev_gap AS gap_change,
    ROUND(rate_pct, 2) AS rate_pct,
    ROUND(prev_rate, 2) AS prev_rate_pct,
    ROUND(rate_pct - prev_rate, 2) AS rate_change_pp,
    received - prev_received AS received_change,
    gap,
    prev_gap,
    gap - prev_gap AS gap_change,
    ROUND(rate_pct, 2) AS rate_pct,
    ROUND(prev_rate, 2) AS prev_rate_pct,
    ROUND(rate_pct - prev_rate, 2) AS rate_change_pp,

    -- CASE returns the first matching label. Check the combined gap-and-rate
    -- conditions before the broader conditions that look only at the rate.
    CASE
        WHEN prev_received IS NULL
            THEN 'First reported period'
        WHEN rate_pct IS NULL OR prev_rate IS NULL
            THEN 'Rate comparison unavailable'
        WHEN gap > prev_gap AND rate_pct < prev_rate
            THEN 'Review: gap widened and rate fell'
        WHEN gap > prev_gap AND rate_pct > prev_rate
            THEN 'Gap widened despite a higher rate'
        WHEN gap < prev_gap AND rate_pct > prev_rate
            THEN 'Gap narrowed and rate improved'
        WHEN rate_pct < prev_rate
            THEN 'Collection rate fell'
        WHEN rate_pct > prev_rate
            THEN 'Collection rate improved'
        ELSE 'Collection rate held steady'
    END AS finding
FROM (
    -- Calculate each prior value once. The outer SELECT can then reuse
    -- its alias in both the change calculation and the CASE.
    SELECT
        *,
        LAG(received) OVER payer_history AS prev_received,
        LAG(gap)      OVER payer_history AS prev_gap,
        LAG(rate_pct) OVER payer_history AS prev_rate
    FROM Payment_Summary
    WINDOW payer_history AS (
        PARTITION BY payer_name, period_type
        ORDER BY period_start
    )
) AS history
ORDER BY payer_name, period_type, period_start;

/*
===============================================================================
BUSINESS FINDINGS — APEX HEALTH, MARCH–JUNE 2024
===============================================================================

1. June's gap widened even as its collection rate improved.
   From May to June, allowed dollars rose from $57,976.86 to $127,648.90.
   The collection rate increased from 66.87% to 71.98% (+5.11 percentage
   points). With a larger base of allowed dollars, the gap still grew from
   $19,210.24 to $35,767.87, an increase of $16,557.63.

2. The month to review depends on the business question.
   Across these four months, April had the lowest collection rate (58.36%).
   June had both the highest collection rate (71.98%) and the largest dollar
   gap ($35,767.87). April merits review for its low share collected. June
   merits review for the size of the balance.

3. The June gap gives the review team a starting point.
   Examine patient responsibility and claim status before estimating how
   much of the $35,767.87 could be recovered from the insurer.

SCOPE AND VALIDATION
- These findings use the four Apex Health monthly rows verified from the
  results screenshot. A cross-payer ranking requires the other payer rows.
- To validate a complete quarter, sum its monthly allowed and received
  amounts and recalculate the rate from those totals.
- Annual 2026 data is partial. Use comparable periods for dollar trends.
===============================================================================
*/