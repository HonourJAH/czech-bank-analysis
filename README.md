# Czech Bank Analysis: Profiling, Cleaning and Insights on Real Bank Data in MySQL

A real, anonymised Czech bank (the Berka / PKDD'99 dataset, 1993 to 1998): eight related tables with over a million transactions on 4,500 accounts. The project checks the raw data in depth, answers ten business questions on growth, money flow, products, regions, loans, cards, account segments and overdrafts, and tests a simple loan-screening rule.

**Status:** complete.

## Key findings

Full write-ups for each question are in [`docs/findings.md`](docs/findings.md).

| Business question | What the data shows | Key figures |
|---|---|---|
| Growth | Accounts were opened in waves and stopped at the end of 1997 | 4,500 accounts; peak 1,363 in 1996 (30.3%); none after 29 December 1997; about 235 transactions per account |
| Money flow | Customers kept less of what they paid in each year | Net inflow about 197.2M; share kept 8.2% (1996), 4.7% (1997), 2.8% (1998); 1998 transactions 322,277, up 13.3% from 284,409 with no new accounts |
| Channels | Cash dominates; cards barely used | Cash is 56.0% of transactions and 76.0% of value; card withdrawals 0.8%; 87.6% of money moved has no recorded purpose |
| Regions | Moravia holds the most accounts; salary differences barely show in balances | North and south Moravia 793 + 778 accounts (34.9%); Prague 554 (12.3%); Prague salary 12,541 is 45.6% above east Bohemia 8,611, but its balance 37,612 is only 4.5% above 36,008 |
| Loan portfolio | Problem loans are larger than average, so the money at risk is higher than the count | 682 loans, 103,261,740 lent; 76 problem loans (11.1%) hold 15,580,152 (15.1%); average problem loan 205,002 against 144,689 |
| Size, not term | Large loans fail about 2.3 times as often; duration matters little | 18.9% against 8.2%; loans of 200,000 or more are 46.1% of problem loans; by term 8.4% to 12.3%; excluding young 1998 loans 13.7% (72 of 524) |
| Borrowers and districts | No difference beyond chance | Problem rate 10.1% to 12.3% across age, gender, district salary and unemployment, against 11.1% overall |
| Cards | Card holders are heavier accounts (an association, not proven to be caused by the card) | 892 cards (19.8% of accounts); 449 issued in 1998 (50.3%); money out 1,028,404 against 585,639 (+75.6%); balance 51,653 against 32,963 (+56.7%) |
| Account segments | Balance separates accounts more than activity does | High activity, high balance: 32.8% of accounts, 57.7% of money in; both high-balance segments: 50.0% of accounts, 76.4% of money in |
| Overdrafts | An overdraft before a loan preceded trouble every time | 27 of 27 loans after an overdraft became problem loans, against 49 of 655 (7.5%); over the whole period all 76 problem loans were on overdrawn accounts (probably because loan status follows the balance) |
| Screening rule | A combined rule would have caught two thirds of problem loans | See the table below |

## What should change

| Recommendation | Who would act | Evidence | Limit |
|---|---|---|---|
| Send loans of 200,000 or more, or on accounts overdrawn before the application, for extra review (security or an affordability check) | Credit risk team | The combined rule flags 200 of 682 loans and catches 50 of 76 problem loans (65.8%) and 84.0% of the problem money (13,092,864 of 15,580,152), at the cost of 150 extra reviews of loans that turned out fine (24.8% of 606 good loans) | Back-test on the same data the rules came from, so optimistic; shows what would have been flagged, not what would have been prevented |
| Move customers from cash to cards and transfers | Operations and product | Cash is 56.0% of transactions; card withdrawals 0.8% (8,036 across 892 cards) | No cost data, so the saving cannot be measured |
| Watch the share of incoming money that stays in the bank | Finance and treasury | Fell from 8.2% (1996) to 2.8% (1998) | Net flow is not profit: interest, fees and loan payments are included |
| Prioritise retention of high-balance, high-activity accounts | Relationship managers | 32.8% of accounts bring in 57.7% of money in | Segment boundaries are an analytical choice |
| Record loan status independently of the account balance | Data team | All 76 problem loans sit on overdrawn accounts and none of the 606 others do, which suggests the status follows the balance | Cannot be verified from the data alone |

### Loan screening rules (back-test)

| Rule | Loans flagged | Problem loans caught | Share of 76 problem loans | Share of 15,580,152 problem amount | Good loans flagged |
|---|---|---|---|---|---|
| A. Loan of 200,000 or more | 185 | 35 | 46.1% | 72.7% | 150 |
| B. Overdrawn before the loan | 27 | 27 | 35.5% | 35.4% | 0 |
| C. Rule A or rule B | 200 | 50 | 65.8% | 84.0% | 150 |

## Business questions answered

| # | Question | Script |
|---|---|---|
| 1 | How big is the bank, and how did it grow? | `q01_size_and_growth.sql` |
| 2 | How much money moved in and out each year? | `q02_money_flow_by_year.sql` |
| 3 | What kinds of transaction make up the activity? | `q03_transaction_mix.sql` |
| 4 | Which regions and districts hold the most accounts? | `q04_regions_and_districts.sql` |
| 5 | How large is the loan portfolio, and how many loans ended in trouble? | `q05_loan_portfolio.sql` |
| 6 | Does the loan outcome differ by size, term and year? | `q06_loan_outcome_by_size_and_term.sql` |
| 7 | Does the loan outcome differ by client and district? | `q07_loan_outcome_by_client_and_district.sql` |
| 8 | How many cards, and do card holders behave differently? | `q08_cards.sql` |
| 9 | How can accounts be segmented by activity and balance? | `q09_account_segments.sql` |
| 10 | Do overdrafts relate to loan trouble? | `q10_overdrafts_and_loan_trouble.sql` |
| 11 | What would a loan-screening rule have flagged? | `q11_loan_screening_rules.sql` |

## How it is built

The raw files are loaded unchanged into all-text tables, profiled, and then converted in a staging layer. Profiling found nothing to exclude, so the staging tables are the analysis layer: each has the same row count as its raw table, and recomputing blank counts, decoded values and totals from raw gives identical figures. The evidence behind each decision is in [`docs/decision-log.md`](docs/decision-log.md).

| Layer | Tables | Purpose |
|---|---|---|
| Raw | `account_raw`, `card_raw`, `client_raw`, `disp_raw`, `district_raw`, `loan_raw`, `order_raw`, `trans_raw` | The files exactly as loaded, all text. Never changed |
| Staging | `*_stg` | Typed, decoded and NULL-cleaned copies; the analysis layer |

| # | Finding | Decision |
|---|---|---|
| 1 | All eight IDs are unique and all eight foreign-key relationships resolve (zero orphans) | No key problems; joins cannot multiply or drop rows |
| 2 | Blank values in `trans` follow rules: 183,114 blank operations are all automatic interest credits | Keep; blanks become NULL |
| 3 | Two forms of blank (empty and a single space) in the payment-purpose code | Trim, then treat both as NULL |
| 4 | District 69 has "?" in two numeric columns, which an empty-field check does not detect | Become NULL; nothing estimated |
| 5 | Dates are YYMMDD text with no century; all valid and in order | Convert to DATE (1993 to 1998) |
| 6 | Client birth numbers hide date of birth and gender | Decode to `birth_date` and `gender` |
| 7 | 14 zero-amount transactions, all interest postings | Keep |
| 8 | Negative balances on 288 accounts (6.4%), a legitimate overdraft state | Keep |
| 9 | Loan payment equals amount divided by duration for all 682 loans (no interest in the data) | No claims about loan cost or profit |
| 10 | Amounts and balances agree on 98.7% of transactions whose order is certain; the file has no timestamps | Use recorded balances; do not recompute them |

## Dataset

- **Source:** the PKDD'99 Discovery Challenge financial data, also described at https://relational.fel.cvut.cz/dataset/Financial
- **Size:** 8 tables, 1,056,320 transactions on 4,500 accounts held by 5,369 clients, 682 loans, 892 cards, 6,471 standing orders and 77 districts, 1993 to 1998
- The original `.asc` files are not included in this repository. See `data/README.md` for how to download them.
- The currency is not stated in the files; the bank is Czech, so amounts are presumably Czech koruna, which is an assumption.
- Column values are in Czech (for example PRIJEM for credit and VYDAJ for debit). Staging decodes them to English labels and keeps the original code next to each label.

## Tools

- MySQL 8.0 (CTEs, window functions, conditional aggregation, joins)
- Git and GitHub

## Repository structure

```
czech-bank-analysis/
│
├── data/
│   └── README.md
│
├── docs/
│   ├── decision-log.md
│   └── findings.md
│
├── sql/
│   ├── analysis/
│   │   ├── q01_size_and_growth.sql
│   │   ├── q02_money_flow_by_year.sql
│   │   ├── q03_transaction_mix.sql
│   │   ├── q04_regions_and_districts.sql
│   │   ├── q05_loan_portfolio.sql
│   │   ├── q06_loan_outcome_by_size_and_term.sql
│   │   ├── q07_loan_outcome_by_client_and_district.sql
│   │   ├── q08_cards.sql
│   │   ├── q09_account_segments.sql
│   │   ├── q10_overdrafts_and_loan_trouble.sql
│   │   └── q11_loan_screening_rules.sql
│   │
│   ├── 01_load_raw.sql
│   ├── 02_profile_raw.sql
│   ├── 03_build_staging.sql
│   └── 04_profile_staging.sql
│
├── .gitignore
└── README.md
```

## How to reproduce

1. Download the dataset and place the `.asc` files as described in `data/README.md`.
2. Follow the setup notes at the top of `sql/01_load_raw.sql` (the file path must match your MySQL upload folder).
3. Run the scripts in `sql/` in numbered order, then the queries in `sql/analysis/`.

## Limitations

- The loan table has no interest figure, so the analysis measures credit risk but not profit or the cost of credit.
- The file has no timestamps, so the order of transactions within one day is unreliable; balance-based results use the recorded balances.
- The data is old (1993 to 1998) and from one bank; the accounts are a sample, so regional figures show how the bank is spread, not its market share.
- 76 problem loans make small groups noisy; differences are flagged as meaningful only when clearly larger than chance.
- The screening rules were found in the same data they were tested on, so their results are optimistic.

## Author

Friday Onojah. GitHub: [HonourJAH](https://github.com/HonourJAH). LinkedIn: [linkedin.com/in/friday-onojah-9a5698219](https://www.linkedin.com/in/friday-onojah-9a5698219).
