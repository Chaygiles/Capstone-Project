# Healthcare Analytics Capstone

End-to-end healthcare analytics portfolio project integrating PostgreSQL, Tableau, and Python to evaluate patient utilization, appointment performance, revenue cycle management, and repeat acute-care utilization.

**Project status:** PostgreSQL business and trend analysis, Tableau dashboards, and Python appointment analytics completed.  
**Data:** 100% synthetic healthcare records; no real patient records or protected health information (PHI).  
**Source coverage:** January 1, 2024 – August 1, 2026 (2026 is partial).  
**Core stack:** PostgreSQL, SQL, Tableau Public, Python, pandas, NumPy, SciPy, Matplotlib, Seaborn, Jupyter, Git/GitHub.

## Executive Summary

Healthcare leaders need reliable operational and financial indicators to identify scheduling disruptions, monitor service demand, prioritize claim reviews, and evaluate reimbursement and collection performance. These decisions depend on correct data grain, consistent KPI definitions, and comparable reporting periods.

I developed a relational PostgreSQL database from 11 source CSV files, prepared and validated the data, and completed foundational and advanced business analyses (Q1–Q23). I translated SQL-derived analytical datasets into three Tableau dashboards and extended the appointment analysis in Python through data validation, exploratory analysis, statistical testing, visualizations, and a final business report.

| Selected KPI | Result |
| --- | ---: |
| Scheduled appointments | 9,200 |
| No-shows | 762 (8.28%) |
| Cancellations | 816 (8.87%) |
| Combined appointment disruptions | 1,578 (17.15%) |
| Claims analyzed | 8,477 |
| Denied claims | 477 (5.63%) |

Appointment counts and rates are supported by the saved SQL documentation and Python reconciliation; claim figures are retained from the documented SQL results.

Python also identified a statistically significant but very weak association between scheduling lead time and no-shows (Cramér's V ≈ 0.0653). The findings support further investigation and measurable pilot programs rather than causal conclusions.

## Business Objectives

| Business Area | Analytical Objective |
| --- | --- |
| Patient access and utilization | Track encounter volume, unique patients, demand trends, and new versus returning patients. |
| Operational efficiency | Evaluate appointment attendance, cancellations, provider performance, and scheduling characteristics. |
| Revenue cycle management | Compare billed, allowed, collected, insurer-paid, and patient-paid amounts; monitor denials and reimbursement gaps. |
| Acute-care utilization | Examine repeat emergency and inpatient encounters over 30-, 60-, and 90-day windows. |
| Reporting and decision support | Build reusable SQL objects, interactive dashboards, validated analytical datasets, and evidence-informed recommendations. |

## Technology Stack

| Technology | Application |
| --- | --- |
| PostgreSQL / pgAdmin 4 | Relational schema, data imports, validation, analytical SQL, reporting views, functions, and query plans |
| Tableau Public | Interactive dashboards, calculated fields, parameters, and time-based reporting |
| Python / pandas / NumPy | Data preparation, feature engineering, KPI reconciliation, and exploratory analysis |
| SciPy | Hypothesis testing, statistical analysis, and effect-size calculations using test statistics |
| Matplotlib / Seaborn | Analytical visualizations and exported charts |
| SQLAlchemy / psycopg / python-dotenv | PostgreSQL connectivity and local credential configuration |
| Jupyter / VS Code | Notebook-based analytical workflow and development |
| Git / GitHub | Version control, project organization, and documentation |

## End-to-End Analytical Workflow

```mermaid
flowchart TD
    A[11 Synthetic Source CSVs] --> B[PostgreSQL Schema and Import]
    B --> C[Data Quality and Cleaning]
    C --> D[SQL Business Analysis Q1-Q14]
    D --> E[Advanced Analytics Q15-Q23]
    E --> F[SQL-Derived Datasets]
    F --> G[Three Tableau Dashboards]
    C --> H[Appointment-Level Python Extraction]
    H --> I[Validation and SQL KPI Reconciliation]
    I --> J[Exploratory and Statistical Analysis]
    J --> K[Visualizations and Final Report]
    G --> L[Business Interpretation and Recommendations]
    K --> L
```

## Data and Relational Model

The source package contains 11 related CSV tables representing healthcare operational, clinical, and financial records.

The following counts represent the original source datasets. Cleaned database counts may differ where records were corrected or deduplicated.

| Table | Source Rows | Purpose |
| --- | ---: | --- |
| `departments` | 8 | Healthcare departments and specialties |
| `insurance_plans` | 8 | Payers and plan attributes |
| `pat` (source: `patients`) | 1,520 | Synthetic patient demographic and registration records |
| `providers` | 40 | Providers and department assignments |
| `appointments` | 9,200 | Scheduled visits and appointment outcomes |
| `encounters` | 8,477 | Healthcare encounters and visit details |
| `diagnoses` | 14,989 | Encounter-related diagnosis entries |
| `procedures` | 7,344 | Clinical procedures and charges |
| `medications` | 4,489 | Medication orders |
| `claims` | 8,477 | Billing, allowed amounts, responsibilities, and claim status |
| `payments` | 12,386 | Individual claim-level payment transactions |

### Relational Database Structure

- A department has multiple providers and encounters.
- A patient can have multiple appointments and encounters.
- An encounter can be associated with diagnoses, procedures, medication orders, and claims.
- An insurance plan is associated with claims through `claims.plan_id`.
- A claim can have multiple payment transactions.
- Payment records are joined using `claim_id` and `patid` where applicable.

### Implemented Naming Conventions

The PostgreSQL patient table is named `pat`, with `patid` as its patient key and `dob` for date of birth.

Some source data dictionary labels use `patients` and `patient_id`; analytical queries follow the implemented PostgreSQL schema.

The claims foreign key is `plan_id`. The `diagnoses` table was also updated to include `encounter_id`.

### Analytical Grain and Financial Accuracy

Healthcare datasets frequently contain one-to-many relationships that can inflate encounter counts and financial metrics when joined incorrectly.

For example, joining claims directly to multiple payment transactions can duplicate billed and allowed amounts.

To maintain analytical accuracy, the project uses:

- Payment pre-aggregation at the appropriate claim or patient grain.
- Distinct encounter and claim counts where necessary.
- Consistent reporting populations and KPI denominators.
- Separate calculations for insurer payments and patient payments.
- Reconciliation between source records and analytical outputs.

## Database Build, Import, and Data Quality

The database preparation phase established a reliable foundation for downstream analysis.

### Database Implementation

- Created the PostgreSQL database and relational table structures.
- Established primary keys and foreign-key relationships.
- Imported 11 source CSV datasets in dependency-aware order.
- Resolved datatype, column-mapping, and foreign-key issues.
- Modified selected columns and relationships using `ALTER TABLE`.
- Updated appointment and claim status lengths and valid nullable fields.

### Data Cleaning and Validation

Data quality investigations included:

- Source and database row-count validation.
- Missing-value identification.
- Duplicate patient demographic investigation.
- Primary-key and relationship integrity checks.
- Financial-value consistency reviews.
- Standardization of inconsistent city capitalization.
- Review of 13 missing ZIP-code entries.
- Investigation of 20 potentially duplicated patient demographic records.
- Repair of the missing diagnosis-to-encounter relationship.

Meaningful exceptions, including legitimately unscheduled encounters and claims without insurer payments, were retained where appropriate.

### Data Quality Considerations

The diagnosis-to-encounter mapping was reconstructed for this synthetic project.

Diagnosis-specific claim findings therefore reflect synthetic assignments rather than independently validated clinical associations.

Claims may appear in multiple diagnosis categories, meaning those category-level claim counts should not be treated as mutually exclusive or added together without accounting for overlap.

## PostgreSQL Business Analysis

The PostgreSQL phase contains 23 completed analytical questions spanning foundational healthcare reporting, advanced SQL, reusable database objects, longitudinal analysis, and comparative reporting.

### Foundational and Advanced SQL — Q1–Q14

| # | Analysis | Business Purpose | SQL Techniques |
| ---: | --- | --- | --- |
| 1 | Patient volume and encounter trends | Count encounters and distinct patients by month, quarter, and year. | `DATE_TRUNC`, `COUNT`, `COUNT(DISTINCT)`, `GROUP BY` |
| 2 | Department revenue analysis | Compare billed, allowed, insurer-paid, and collected amounts without duplicating claim values. | Multi-table joins, payment pre-aggregation, CTEs, `SUM` |
| 3 | No-show and cancellation analysis | Compare missed and cancelled appointments by department, provider, and appointment type. | `CASE`, conditional aggregation, `GROUPING SETS`, `NULLIF` |
| 4 | Claims denial analysis | Compare denial rates and volumes across payers, departments, and diagnosis categories. | CTEs, joins, conditional `COUNT(DISTINCT)` |
| 5 | Patient responsibility collections | Compare patient responsibility against actual payments and estimate outstanding balances. | CTEs, `LEFT JOIN`, aggregation, `COALESCE` |
| 6 | Provider performance scorecard | Rank providers within departments by encounter volume, collections, and no-show rate. | CTEs, payment pre-aggregation, `RANK`, `PARTITION BY` |
| 7 | High-utilization patients and common diagnoses | Identify frequent patients and associated diagnosis descriptions. | CTEs, `DENSE_RANK`, joins, grouped counts |
| 8 | Repeat acute-care utilization | Identify repeat emergency or inpatient encounters within 30, 60, or 90 days. | Window functions, partitions, date arithmetic |
| 9 | Rolling department trends | Calculate rolling encounter volume and payment collections. | Monthly CTEs, window frames, rolling `SUM` |
| 10 | Leading diagnosis by department and year | Identify leading diagnosis categories within department and year combinations. | CTEs, grouping, ranking functions |
| 11 | Revenue leakage by payer | Quantify differences between billed, allowed, and collected amounts. | Multi-stage aggregation, financial reconciliation |
| 12 | Performance tuning | Inspect execution plans, query revisions, and indexing behavior. | `EXPLAIN (ANALYZE, BUFFERS)`, indexes |
| 13 | Reusable reporting views | Publish patient-utilization and encounter-financial results as queryable views. | `CREATE OR REPLACE VIEW`, joins, aggregation |
| 14 | Reusable KPI function | Package date-filtered business KPI calculations for repeatable reporting. | PostgreSQL functions, parameters, reusable SQL |

### Longitudinal and Comparative Analysis — Q15–Q23

| # | Analysis | Business Purpose |
| ---: | --- | --- |
| 15 | Year-over-year patient and encounter volume | Compare complete-year and like-for-like year-to-date utilization. |
| 16 | Quarterly utilization patterns | Identify changes in healthcare demand across reporting periods. |
| 17 | New versus returning patients | Evaluate patient mix and utilization continuity. |
| 18 | Department revenue growth | Compare billed, allowed, and collected amounts across reporting periods. |
| 19 | No-show and cancellation trends | Monitor scheduling performance by department and period. |
| 20 | Denial-rate trends | Compare claim-denial changes by payer, department, and diagnosis. |
| 21 | Patient collection performance trends | Evaluate patient responsibility and collections over time. |
| 22 | Repeat acute-care utilization trends | Compare repeat encounters across 30-, 60-, and 90-day windows. |
| 23 | Revenue leakage and payer performance | Examine reimbursement gaps, rates, and changes by payer and reporting period. |

### SQL Technical Implementation

#### Financial Grain and Reconciliation

Payment transactions are aggregated before joining to claims to prevent multiplication of billed and allowed amounts.

Claim-level `paid_amount` and summed payment transactions are treated as separate measures and should not automatically be considered interchangeable.

Source-specific payment filters distinguish insurer payments from patient payments.

#### Window Functions and Comparative Analysis

Window functions support:

- Department-relative provider rankings.
- Prior-period comparisons.
- Previous-encounter date calculations.
- Rolling aggregations.
- Revenue and utilization trend analysis.

Provider rankings are evaluated relative to providers within the same department.

#### Reusable Reporting Objects

The reusable reporting views documented in Q13 include:

- `vw_patient_utilization`
- `vw_encounter_financials`

Question 14 packages date-filtered business KPI logic within a PostgreSQL function to support repeatable reporting.

#### Query Performance Analysis

Question 12 evaluates execution plans, buffer usage, join strategies, and indexing behavior.

Recorded query execution times across individual iterations include:

| Execution | Recorded Time |
| --- | ---: |
| Initial observed execution | 110.746 ms |
| Subsequent execution | 78.437 ms |
| Subsequent execution | 76.092 ms |

These observations illustrate query-performance investigation. They do not establish that indexing alone caused the measured differences.

#### Temporal Comparability

The source dataset ends on August 1, 2026.

Complete-year comparisons and year-to-date comparisons are evaluated separately to prevent misleading conclusions from incomplete reporting periods.

Rolling three-observation windows represent three calendar months only when the reporting calendar contains consecutive monthly observations.

## Key Performance Indicators

| KPI | Calculation or Interpretation |
| --- | --- |
| Encounter volume | Number of distinct encounters at the reporting grain |
| Unique patients | Distinct patient identifiers within the reporting period |
| No-show rate | No-show appointments / total appointments × 100 |
| Cancellation rate | Cancelled appointments / total appointments × 100 |
| Appointment disruption rate | (No-shows + cancellations) / total appointments × 100 |
| Claim denial rate | Distinct denied claims / distinct claims × 100 |
| Patient collection rate | Patient payments / patient responsibility × 100 |
| Reimbursement rate | Insurer receipts / allowed amount × 100 |
| Reimbursement gap | Allowed amount minus corresponding insurer receipts |
| Repeat acute-care utilization | Repeat qualifying acute-care encounters within the selected window, using the denominator defined in Q22 |

KPI numerators and denominators must represent consistent reporting populations.

Aggregate rates should be calculated from aggregate counts or amounts rather than averaging subgroup percentages. Zero denominators must also be handled explicitly.

## Tableau Dashboards

Three interactive Tableau dashboards translate SQL-derived analytical datasets into operational, financial, and acute-care reporting.

The dashboards support healthcare leadership in monitoring performance, identifying investigation priorities, and evaluating trends across reporting periods.

See the [Tableau Dashboard Documentation](06Tableau/README.md) for the published Tableau Public destinations and detailed methodology.

### Dashboard 1 — Healthcare Operations and Utilization

**Business focus:** Patient demand, appointment performance, and departmental operations.

Analytical areas include:

- Patient and encounter volume.
- Departmental utilization.
- Appointment outcomes.
- Operational performance.
- Time-based utilization trends.

**Business application:** Support scheduling, capacity planning, and operational performance reviews.

### Dashboard 2 — Revenue Cycle Performance

**Business focus:** Healthcare financial performance and revenue cycle management.

Analytical areas include:

- Billed, allowed, and collected amounts.
- Payer reimbursement performance.
- Reimbursement gaps.
- Department revenue trends.
- Claim denial performance.
- Patient collection performance.

**Business application:** Identify areas requiring reimbursement investigation, claim-denial review, and collection monitoring.

### Dashboard 3 — Repeat Acute-Care Utilization

**Business focus:** Repeat emergency and inpatient encounters.

Analytical areas include:

- 30-day repeat utilization.
- 60-day repeat utilization.
- 90-day repeat utilization.
- Department-level comparisons.
- Reporting-period trends.
- Interactive repeat-window selection.
- Reporting-period granularity selection.

**Business application:** Identify recurring utilization patterns and potential care-coordination or resource-planning opportunities.

Repeat acute-care encounters should not automatically be interpreted as clinical hospital readmissions or avoidable encounters.

### Tableau Data Architecture

Tableau reporting is based on analytical CSV exports from PostgreSQL.

This approach separates SQL business logic and metric development from dashboard presentation and interactive analysis.

The dashboards do not represent a live production healthcare database connection.

## Python Appointment Analytics

The Python phase extends the PostgreSQL appointment analysis, particularly Q19, through appointment-level data validation, exploratory analysis, statistical testing, visualizations, and business reporting.

The objective is to evaluate appointment disruptions and investigate whether operational characteristics are associated with missed and cancelled appointments.

### Python Analytical Stages

| Stage | Notebook | Implementation |
| --- | --- | --- |
| 1 | [Data Validation](07Python/notebooks/01Data_Validation.ipynb) | Database connection, extraction, datatype and integrity checks, feature creation, SQL reconciliation, and CSV exports |
| 2 | [Statistical Analysis](07Python/notebooks/02Stats_Analysis.ipynb) | KPI aggregation, subgroup comparisons, hypothesis testing, effect-size measurement, and multiple-testing correction |
| 3 | [Visualization](07Python/notebooks/03Visualization.ipynb) | Department, month, appointment type, lead time, weekday, and disruption-contribution visualizations |
| 4 | [Final Report](07Python/notebooks/04FinalReport.ipynb) | Analytical findings, business recommendations, methodology, and limitations |

### Stage 1 — Data Validation and Feature Engineering

The saved validation notebook documents the following results.

| Validation Check | Recorded Result |
| --- | ---: |
| Source appointment records | 9,200 |
| Retained appointment records | 9,200 |
| Unique appointment IDs | 9,200 |
| Original columns | 12 |
| Prepared columns | 20 |
| Missing values | 0 |
| Duplicate rows | 0 |
| Duplicate appointment IDs | 0 |
| Negative lead times | 0 |
| Lead-time calculation mismatches | 0 |
| Invalid appointment statuses | 0 |
| Records removed | 0 |

Eight analytical features were derived, including date components, scheduling lead-time groups, and appointment-outcome indicators.

SQL reconciliation confirmed matching appointment, no-show, and cancellation counts between PostgreSQL and Python.

These validation results apply specifically to the extracted appointment dataset rather than every table within the PostgreSQL database.

### Stage 2 — Exploratory and Statistical Analysis

The statistical analysis evaluates relationships between appointment outcomes and operational characteristics.

Analytical methods include:

- Descriptive statistics.
- Grouped KPI calculations.
- Cross-tabulation.
- Chi-square tests of independence.
- Expected-frequency assumption checks.
- Cramér's V effect-size measurement.
- Kruskal–Wallis hypothesis testing.
- Bonferroni correction for multiple comparisons.
- Statistical and practical significance assessment.

#### Statistical Findings

The scheduling lead-time association with no-shows remained statistically significant after multiple-testing correction.

| Statistical Measure | Result |
| --- | ---: |
| Chi-square statistic | 39.2074 |
| Degrees of freedom | 4 |
| Adjusted p-value | Approximately 0.000001 |
| Cramér's V | 0.065282 |
| Effect-size interpretation | Very weak association |

The remaining tested categorical associations did not reach statistical significance after adjustment.

This does not establish that no relationship exists.

Kruskal–Wallis testing also identified differences in scheduling lead times across appointment statuses.

| Statistical Measure | Result |
| --- | ---: |
| Kruskal–Wallis statistic | 39.2277 |
| Eta-squared effect size | 0.00394 |
| Effect-size interpretation | Very small |

The omnibus test does not establish which specific appointment-status groups differ from one another.

Although scheduling lead time demonstrated statistical significance, its very weak effect size limits its practical significance as an isolated operational factor.

These exploratory tests do not establish causality. Repeated appointments involving the same patient may also affect the independence assumption.

### Stage 3 — Python Data Visualization

Six analytical visualizations were produced using Matplotlib and Seaborn.

| Visualization | Analytical Purpose |
| --- | --- |
| Department performance | Compare appointment disruption rates across departments. |
| Monthly appointment trends | Evaluate changes in appointment performance over time. |
| Appointment-type performance | Compare operational outcomes across appointment categories. |
| Scheduling lead-time analysis | Evaluate outcome differences across lead-time groups. |
| Weekday performance | Identify potential differences in appointment outcomes by weekday. |
| Department disruption contribution | Identify departments contributing the greatest volume of disruptions. |

Example visualizations:

- [Departmental Appointment Performance](07Python/outputs/visualizations/01_department_performance.png)
- [Monthly Appointment Trends](07Python/outputs/visualizations/02_monthly_trends.png)

All saved charts are available in the [Python Visualization Outputs](07Python/outputs/visualizations/) directory.

Five exported analytical tables are also available in the [Python Analytical Tables](07Python/outputs/tables/) directory.

### Stage 4 — Final Analytical Report

The final Python report consolidates the validation, exploratory analysis, statistical findings, and visualizations into a business-oriented analytical assessment.

The report emphasizes:

- Appointment disruption performance.
- Departmental operational priorities.
- Scheduling lead-time findings.
- Statistical versus practical significance.
- Business recommendations.
- Analytical limitations.

See the [Final Python Analytical Report](07Python/notebooks/04FinalReport.ipynb) for the complete assessment.

Additional implementation details are documented in the [Python README](07Python/README.md).

Database connectivity investigations and troubleshooting are documented in the [Technical Troubleshooting Log](07Python/TROUBLESHOOTING_LOG.md).

## Documented Business Findings

The following results are preserved from the documented PostgreSQL analyses, business report, and saved Python analytical outputs.

### Appointment Performance

| Metric | Result |
| --- | ---: |
| Total appointments | 9,200 |
| Completed appointments | 7,277 (79.10%) |
| No-shows | 762 (8.28%) |
| Cancellations | 816 (8.87%) |
| Rescheduled appointments | 345 (3.75%) |
| Combined appointment disruptions | 1,578 (17.15%) |

### Department and Provider Performance

| Metric | Documented Result |
| --- | --- |
| Highest departmental no-show rate | Cardiology — 9.38% |
| Highest departmental cancellation rate | Cardiology — 9.93% |
| Most no-shows by department | Emergency Medicine — 173 |
| Highest provider no-show rate | Provider 24 — 11.64% |
| Highest appointment-type no-show rate | Telehealth — 10.37% |
| Highest appointment-type cancellation rate | Follow-up — 9.39% |

Cardiology recorded 280 appointment disruptions across 1,450 appointments, representing a disruption rate of 19.31%.

Emergency Medicine recorded 348 disruptions across 1,985 appointments, representing a disruption rate of 17.53%.

**Business interpretation:** Cardiology demonstrates higher relative exposure, while Emergency Medicine accounts for a greater absolute volume of disruptions.

Both rates and counts should inform operational priorities.

These findings support scheduling and reminder-workflow investigation but do not establish the underlying causes of appointment disruptions.

### Claims and Denial Performance

| Metric | Result |
| --- | ---: |
| Total claims | 8,477 |
| Paid claims | 6,965 |
| Partially paid claims | 746 |
| Pending claims | 289 |
| Denied claims | 477 |
| Overall denial rate | 5.63% |

### Payer and Department Denial Findings

| Metric | Documented Result |
| --- | --- |
| Highest payer denial rate | Apex Health — 6.05% |
| Lowest payer denial rate | CommonCare — 4.67% |
| Highest departmental denial rate | Primary Care — 6.97% |
| Greatest departmental denial count | Emergency Medicine — 144 |
| Highest diagnosis-category denial rate | Gastrointestinal — 6.50% |
| Greatest diagnosis-category denial count | Symptoms — 174 |

**Business interpretation:** Payer and departmental denial rates provide relative performance measures, while denial counts indicate the absolute volume requiring investigation.

Apex Health and Primary Care represent potential rate-based review priorities, while Emergency Medicine represents a volume-based review priority.

Diagnosis-category findings must be interpreted within the limitations of the reconstructed synthetic diagnosis mapping.

### Scheduling Lead-Time Findings

| Appointment Outcome | Mean Scheduling Lead Time |
| --- | ---: |
| Completed | 16.89 days |
| No-show | 20.52 days |

Although no-show appointments demonstrated a longer mean scheduling lead time, the statistical analysis identified only a very weak association.

Lead time should therefore be considered alongside other potential operational factors rather than treated as the primary cause of no-shows.

## Business Recommendations

The following recommendations translate analytical findings into potential healthcare business actions.

| Business Priority | Recommended Action | Performance Measures |
| --- | --- | --- |
| Appointment reliability | Investigate high-rate and high-volume groups; pilot targeted reminders, confirmation workflows, and rescheduling support. | No-show rate, cancellation rate, disruption rate, appointment counts |
| Capacity planning | Use monthly, quarterly, and aligned year-to-date utilization trends to evaluate staffing and appointment availability. | Encounter volume, unique patients, appointment utilization |
| Claim denial management | Review payer and departmental denial patterns; investigate denial reasons before selecting interventions. | Denial rate, denial volume, appeal outcomes |
| Payer reimbursement | Reconcile allowed amounts against insurer receipts and investigate payer-level reimbursement gaps. | Reimbursement rate, reimbursement gap, payment timing |
| Patient collections | Review outstanding patient responsibility and collection trends while distinguishing contractual adjustments from unpaid balances. | Patient collection rate, outstanding responsibility |
| Repeat acute-care utilization | Review recurring encounter cohorts for potential care-coordination and resource-planning opportunities. | Repeat utilization by department, period, and repeat window |

### Potential Business Impact

If evaluated and implemented within an actual healthcare organization, these recommendations could support:

- Improved appointment utilization.
- Reduced scheduling disruptions.
- More informed staffing and capacity decisions.
- Targeted claim-denial investigations.
- Improved visibility into reimbursement and collection performance.
- More effective prioritization of operational resources.
- Better monitoring of recurring acute-care utilization.

These are potential decision-support applications, not measured outcomes.

No real-world intervention was implemented, and no financial savings, revenue recovery, clinical improvement, or avoided readmissions were demonstrated.

## Repository Structure

```text
Capstone-Project/
│
├── 01Database_Setup/
│
├── 02Data_Quality/
│
├── 03Business_Analysis/
│
├── 04Reports/
│
├── 05Advanced_Analytics/
│
├── 06Tableau/
│   └── README.md
│
├── 07Python/
│   ├── data/
│   │   ├── appointments_clean.csv
│   │   └── validated_appointments.csv
│   │
│   ├── notebooks/
│   │   ├── 01Data_Validation.ipynb
│   │   ├── 02Stats_Analysis.ipynb
│   │   ├── 03Visualization.ipynb
│   │   └── 04FinalReport.ipynb
│   │
│   ├── outputs/
│   │   ├── tables/
│   │   └── visualizations/
│   │
│   ├── scripts/
│   │   └── test_connection.py
│   │
│   ├── README.md
│   ├── requirements.txt
│   └── TROUBLESHOOTING_LOG.md
│
└── README.md
```

The repository tree highlights analytical deliverables rather than every configuration or supporting file.

### Directory Documentation

| Directory | Purpose |
| --- | --- |
| [01Database_Setup](01Database_Setup/) | Relational schema, database setup, and source imports |
| [02Data_Quality](02Data_Quality/) | Data quality investigations, corrections, and validation |
| [03Business_Analysis](03Business_Analysis/) | SQL business analyses Q1–Q14 and reusable database objects |
| [04Reports](04Reports/) | Business findings, interpretations, and recommendations |
| [05Advanced_Analytics](05Advanced_Analytics/) | Advanced comparative and trend analyses Q15–Q23 |
| [06Tableau](06Tableau/) | Tableau dashboards and dashboard documentation |
| [07Python](07Python/) | Python datasets, notebooks, analytical outputs, dependencies, and troubleshooting |

## Reproducing the Project

### Prerequisites

- Git
- PostgreSQL
- pgAdmin 4 or another PostgreSQL-compatible client
- Python
- VS Code with Python and Jupyter support, or a compatible notebook environment
- Tableau Public for dashboard reconstruction

### 1. Clone the Repository

The existing Stage 2 and Stage 3 Python notebooks reference the project directory under the user's home directory.

Clone the repository into the home directory to preserve these paths.

```bash
cd ~
git clone https://github.com/Chaygiles/Capstone-Project.git
cd Capstone-Project
```

If the repository is cloned into another location, adjust the notebook's `project_dir` variable accordingly.

### 2. Configure PostgreSQL

Create a PostgreSQL database named `healthcare`.

Apply the final database schema from:

```text
01Database_Setup/
```

Obtain the original 11 synthetic source CSV files if they are not included in the checkout.

The prepared Python appointment datasets are not a substitute for the complete relational healthcare source data.

Import the source datasets in dependency-aware order:

1. Departments and insurance plans.
2. Patients and providers.
3. Appointments and encounters.
4. Dependent clinical records.
5. Claims and payment transactions.

Verify primary-key and foreign-key relationships before completing dependent imports.

### 3. Execute Data Quality Checks

Review and execute the SQL scripts contained in:

```text
02Data_Quality/
```

Validate:

- Source and imported row counts.
- Missing values.
- Duplicate records.
- Datatypes.
- Relationship integrity.
- Financial aggregation grain.
- Required schema and data corrections.

### 4. Execute PostgreSQL Business Analyses

Execute the SQL analyses in:

```text
03Business_Analysis/
```

Complete Q1–Q12 before creating the reusable Q13 views and Q14 function.

Execute the advanced comparative and trend analyses in:

```text
05Advanced_Analytics/
```

Follow the dependencies and exact function signatures documented within the SQL scripts.

### Example Reporting Queries

```sql
SELECT *
FROM vw_patient_utilization;
```

```sql
SELECT *
FROM vw_encounter_financials;
```

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM vw_encounter_financials
WHERE department_id = 1;
```

These examples assume the corresponding reporting views have already been created.

Review the documented business findings in:

```text
04Reports/
```

### 5. Review or Reconstruct Tableau Dashboards

Access the published dashboards through the [Tableau README](06Tableau/README.md).

To reconstruct the reporting workflow:

1. Execute the relevant PostgreSQL analytical queries.
2. Export the analytical results to CSV.
3. Import the CSV datasets into Tableau.
4. Configure the relevant KPI calculations, dimensions, and measures.
5. Reconstruct the dashboard visualizations and interactive parameters.
6. Validate the dashboard results against the corresponding SQL outputs.

The Tableau documentation describes the dashboard objectives and published destinations.

Full workbook reproduction depends on the availability of downloadable Tableau Public assets.

### 6. Configure the Python Environment

The saved validation notebook used Python 3.14.3.

Use a compatible Python environment and install the documented dependencies.

Navigate to the Python directory:

```bash
cd ~/Capstone-Project/07Python
```

Create a virtual environment:

```bash
python3 -m venv .venv
```

Activate the virtual environment on macOS or Linux:

```bash
source .venv/bin/activate
```

Install the required Python libraries:

```bash
python -m pip install -r requirements.txt
```

The activation command and platform-specific dependencies may require adjustment in other operating environments.

### 7. Configure Database Connectivity

For live PostgreSQL extraction, configure a local `.env` file inside `07Python/`.

```dotenv
DB_HOST=localhost
DB_PORT=5432
DB_NAME=healthcare
DB_USER=
DB_PASSWORD=
```

Populate the username and password with your local PostgreSQL credentials.

Database credentials should never be committed to version control.

Run the database connection test from the `07Python/` directory:

```bash
python scripts/test_connection.py
```

Additional connectivity information is available in the [Technical Troubleshooting Log](07Python/TROUBLESHOOTING_LOG.md).

### 8. Execute the Python Notebooks

Open the notebooks in VS Code or another compatible Jupyter environment.

Select the project's virtual environment as the notebook kernel.

Execute the notebooks in the following order:

```text
01Data_Validation.ipynb
02Stats_Analysis.ipynb
03Visualization.ipynb
04FinalReport.ipynb
```

Stage 1 reproduces database extraction and appointment validation.

Stages 2 and 3 execute the statistical analysis and visualization workflow.

Stage 4 consolidates the analytical findings and business interpretation.

Alternatively, use the committed `data/appointments_clean.csv` for downstream analysis without recreating the PostgreSQL connection.

Review the generated analytical tables and visualizations in:

```text
07Python/outputs/tables/
07Python/outputs/visualizations/
```

See the [Python README](07Python/README.md) for additional implementation details.

## Analytical Limitations and Assumptions

### Synthetic Healthcare Data

The source data is entirely synthetic.

The observed distributions and relationships have not been validated against an actual healthcare organization or patient population.

### Partial Reporting Period

The source dataset covers January 1, 2024 through August 1, 2026.

The appointment dataset covers January 2, 2024 through August 1, 2026.

Complete-year and partial-year results must not be compared without appropriate period alignment.

### Diagnosis Relationship Reconstruction

The diagnosis-to-encounter relationship was reconstructed for analytical purposes.

Diagnosis-level findings are directional and may include overlapping claim populations.

### Appointment Dataset Coverage

The Python appointment dataset represents seven of the eight source departments and excludes patient demographic attributes.

Consequently, the statistical analysis does not evaluate all potential patient-level or clinical factors associated with appointment outcomes.

### Statistical Interpretation

Statistical significance does not establish causation or necessarily indicate meaningful operational impact.

Repeated appointments from the same patient may affect statistical independence.

Unmeasured confounding variables are not controlled within the exploratory analysis.

### Repeat Acute-Care Utilization

A repeat emergency or inpatient encounter is not necessarily a hospital readmission or an avoidable encounter.

Additional clinical context would be required to make those determinations.

### Financial Interpretation

Differences between billed, allowed, and received amounts may reflect contractual adjustments, patient responsibility, payment timing, or outstanding balances.

Reimbursement gaps should not automatically be interpreted as recoverable revenue.

### Business Impact

The project identifies analytical patterns and potential improvement opportunities.

It does not demonstrate implemented interventions, actual cost reductions, financial recovery, or improved clinical outcomes.

### Performance Testing

Individual PostgreSQL execution-plan timings provide observations about query behavior but do not constitute a controlled performance benchmark.

### Numerical Reporting

Reported quantitative findings are selective and based on documented analytical results.

Additional trend and financial metrics are not reproduced without corresponding verified numerical outputs.

## Technical Competencies Demonstrated

| Competency | Project Evidence |
| --- | --- |
| Relational data modeling | Multi-table healthcare schema, primary and foreign keys, relationship management, and analytical grain |
| Data preparation | CSV ingestion, datatype corrections, data normalization, and feature engineering |
| Data quality and validation | SQL validation, appointment-level integrity checks, and reconciliation between PostgreSQL and Python |
| Advanced SQL | CTEs, conditional aggregation, window functions, grouping sets, reporting views, functions, and execution plans |
| Longitudinal analytics | Year-over-year comparisons, year-to-date comparisons, quarterly trends, rolling metrics, and cohort analysis |
| Healthcare analytics | Patient utilization, appointment reliability, provider performance, and repeat acute-care utilization |
| Revenue cycle analytics | Claim denials, payer reimbursement, financial reconciliation, and patient collection performance |
| Business intelligence | Interactive Tableau dashboards, calculated fields, reporting parameters, and period comparisons |
| Python analytics | Data preparation, exploratory analysis, grouped KPI calculations, and analytical feature development |
| Statistical analysis | Hypothesis testing, assumption checks, effect-size measurement, and multiple-testing correction |
| Data visualization | Tableau, Matplotlib, Seaborn, and stakeholder-oriented analytical presentations |
| Technical troubleshooting | PostgreSQL connectivity, Python environment configuration, and documented troubleshooting |
| Analytical communication | Business findings, operational recommendations, methodological limitations, and reproducibility documentation |
| Version control | Git, GitHub, organized project directories, and version-controlled analytical artifacts |

## Project Documentation

Supporting technical and business documentation is available throughout the repository.

- [Database Setup](01Database_Setup/)
- [Data Quality and Validation](02Data_Quality/)
- [PostgreSQL Business Analysis](03Business_Analysis/)
- [Business Reports and Recommendations](04Reports/)
- [Advanced Analytics](05Advanced_Analytics/)
- [Tableau Dashboard Documentation](06Tableau/README.md)
- [Python Analytics Documentation](07Python/README.md)
- [Python Final Analytical Report](07Python/notebooks/04FinalReport.ipynb)
- [Python Technical Troubleshooting Log](07Python/TROUBLESHOOTING_LOG.md)

## Conclusion

This healthcare analytics capstone demonstrates an end-to-end analytical workflow integrating relational database design, data quality management, advanced SQL, business intelligence, Python, statistical analysis, and stakeholder-oriented reporting.

The project emphasizes the importance of accurate analytical grain, reproducible calculations, consistent KPI definitions, cross-platform data validation, and responsible interpretation of healthcare operational and financial metrics.

Through 23 SQL analytical questions, three Tableau dashboards, and four Python analytical stages, the project demonstrates the application of technical analytical skills to healthcare business questions and evidence-informed decision support.

---

**Project Status:** PostgreSQL, Tableau, and Python analytical phases completed.

**Portfolio Focus:** Healthcare Analytics | SQL | Business Intelligence | Python | Statistical Analysis | Data Validation | Business Decision Support