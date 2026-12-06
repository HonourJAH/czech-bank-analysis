-- q11_loan_screening_rules.sql
-- Question: What would a simple screening rule have flagged, and what would it have cost in extra reviews?
-- Reads:    loan_stg, trans_stg
-- Rules:    A = loan of 200,000 or more; B = account overdrawn before the loan was granted; C = A or B.
-- Note:     These rules were found by studying these same loans, so they look better here than they
--           would on new loans. The table shows how many problem loans each rule would have spotted,
--           not how many would have been prevented. A flag means extra review, not refusal.
--           Totals the percentages are measured against: 76 problem loans and 15,580,152 problem amount.

USE czech_bank;

WITH loan_flags AS (
    SELECT
        loan_stg.loan_id,
        loan_stg.amount,
        loan_stg.status IN ('finished_unpaid', 'running_in_debt')   AS is_problem,
        loan_stg.amount >= 200000                                   AS is_large,
        EXISTS (
            SELECT 1
            FROM trans_stg
            WHERE trans_stg.account_id = loan_stg.account_id
              AND trans_stg.balance < 0
              AND trans_stg.trans_date < loan_stg.loan_date
        )                                                           AS was_overdrawn
    FROM loan_stg
),
totals AS (
    SELECT
        SUM(is_problem)                                      AS all_problem_loans,
        SUM(CASE WHEN is_problem THEN amount END)            AS all_problem_amount
    FROM loan_flags
)
SELECT
    'A. loan of 200,000 or more'                                          AS rule_name,
    SUM(is_large)                                                         AS loans_flagged,
    SUM(is_large AND is_problem)                                          AS problem_loans_caught,
    SUM(is_large AND NOT is_problem)                                      AS good_loans_flagged,
    ROUND(SUM(CASE WHEN is_large AND is_problem THEN amount ELSE 0 END))  AS problem_amount_caught,
    ROUND(SUM(CASE WHEN is_large AND NOT is_problem THEN amount ELSE 0 END)) AS good_amount_flagged,
    ROUND(SUM(is_large AND is_problem) * 100 / MAX(totals.all_problem_loans), 1) AS pct_of_problem_loans,
    ROUND(SUM(CASE WHEN is_large AND is_problem THEN amount ELSE 0 END) * 100 / MAX(totals.all_problem_amount), 1) AS pct_of_problem_amount
FROM loan_flags CROSS JOIN totals
UNION ALL
SELECT
    'B. overdrawn before the loan',
    SUM(was_overdrawn),
    SUM(was_overdrawn AND is_problem),
    SUM(was_overdrawn AND NOT is_problem),
    ROUND(SUM(CASE WHEN was_overdrawn AND is_problem THEN amount ELSE 0 END)),
    ROUND(SUM(CASE WHEN was_overdrawn AND NOT is_problem THEN amount ELSE 0 END)),
    ROUND(SUM(was_overdrawn AND is_problem) * 100 / MAX(totals.all_problem_loans), 1),
    ROUND(SUM(CASE WHEN was_overdrawn AND is_problem THEN amount ELSE 0 END) * 100 / MAX(totals.all_problem_amount), 1)
FROM loan_flags CROSS JOIN totals
UNION ALL
SELECT
    'C. rule A or rule B',
    SUM(is_large OR was_overdrawn),
    SUM((is_large OR was_overdrawn) AND is_problem),
    SUM((is_large OR was_overdrawn) AND NOT is_problem),
    ROUND(SUM(CASE WHEN (is_large OR was_overdrawn) AND is_problem THEN amount ELSE 0 END)),
    ROUND(SUM(CASE WHEN (is_large OR was_overdrawn) AND NOT is_problem THEN amount ELSE 0 END)),
    ROUND(SUM((is_large OR was_overdrawn) AND is_problem) * 100 / MAX(totals.all_problem_loans), 1),
    ROUND(SUM(CASE WHEN (is_large OR was_overdrawn) AND is_problem THEN amount ELSE 0 END) * 100 / MAX(totals.all_problem_amount), 1)
FROM loan_flags CROSS JOIN totals;
