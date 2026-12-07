# Healthcare Analytics Capstone — Python

## Project Overview

This phase extends the PostgreSQL healthcare analytics capstone through Python-based data validation, exploratory data analysis, statistical hypothesis testing, effect-size measurement, and data visualization.

The analysis focuses on appointment utilization, patient no-shows, cancellations, and operational scheduling performance.

The underlying healthcare dataset is synthetic and contains no real patient protected health information (PHI).

## Business Question

Which patient, departmental, and scheduling characteristics are associated with higher appointment no-show and cancellation rates, and what operational improvements could reduce missed appointments?

## Business Objectives

- Validate appointment-level data extracted from PostgreSQL.
- Reconcile Python performance metrics with SQL analysis.
- Evaluate appointment no-show and cancellation patterns.
- Assess statistical associations between appointment characteristics and outcomes.
- Measure the practical significance of observed associations.
- Translate analytical findings into operational recommendations.

## Technology Stack

| Technology | Purpose |
|---|---|
| PostgreSQL | Relational data storage and extraction |
| Python | Data analysis and automation |
| Pandas | Data manipulation and aggregation |
| NumPy | Numerical operations |
| SciPy | Statistical hypothesis testing |
| Matplotlib | Data visualization |
| Seaborn | Statistical visualization |
| SQLAlchemy | PostgreSQL connectivity |
| Jupyter Notebook | Reproducible analytical workflow |
| VS Code | Development environment |
| Git/GitHub | Version control and portfolio documentation |

## Analytical Workflow

### Stage 1 — Data Extraction and Validation

- Establish a PostgreSQL database connection.
- Extract appointment-level records.
- Inspect dataset structure and data types.
- Evaluate missing values and duplicate records.
- Validate appointment-level grain.
- Prepare analytical features.
- Export validated data for downstream analysis.

### Stage 2 — Exploratory and Statistical Analysis

- Calculate appointment performance indicators.
- Evaluate outcome distributions across relevant characteristics.
- Conduct chi-square tests of independence.
- Evaluate statistical significance.
- Calculate Cramér's V to measure association strength.
- Interpret statistical findings within their operational context.

### Stage 3 — Data Visualization

- Visualize appointment outcome distributions.
- Compare no-show and cancellation performance.
- Examine scheduling and departmental patterns.
- Communicate statistical findings through analytical visualizations.
- Export analytical tables and visualizations.

### Stage 4 — Final Reporting and Documentation

- Consolidate analytical findings.
- Document methodology and limitations.
- Develop evidence-informed business recommendations.
- Review reproducibility and deliverable integrity.

## Key Performance Indicators

| Metric | Result |
|---|---:|
| Total Appointments | 9,200 |
| No-Shows | 762 |
| No-Show Rate | 8.28% |
| Cancellations | 816 |
| Cancellation Rate | 8.87% |
| Combined Appointment Disruptions | 1,578 |
| Appointment Disruption Rate | 17.15% |

Rates are calculated using the total appointment population as the denominator.

## Statistical Methodology

Chi-square tests of independence were used to evaluate associations between categorical appointment characteristics and appointment outcomes.

Cramér's V was used to evaluate the strength of observed associations.

Statistical significance and practical significance were evaluated separately. Statistical associations were not interpreted as evidence of causation.

## Key Business Insights

- Approximately one in six appointments resulted in a no-show or cancellation.
- Appointment disruptions represent potential inefficiencies in scheduling capacity and patient access.
- Statistical testing supports evaluating the practical importance of observed relationships before recommending operational changes.
- Appointment reminders and scheduling interventions should be evaluated using measurable pilot programs rather than unsupported causal assumptions.

## Repository Structure

```text
07Python/
├── data/
│   ├── appointments_clean.csv
│   └── validated_appointments.csv
├── notebooks/
├── outputs/
├── scripts/
├── .gitignore
├── README.md
├── requirements.txt
└── TROUBLESHOOTING_LOG.md
```

Local environment directories and database credentials are excluded from version control.

## Reproducing the Analysis

1. Clone the project repository.
2. Navigate to the `07Python` directory.
3. Create a Python virtual environment.
4. Install the dependencies listed in `requirements.txt`.
5. Configure PostgreSQL credentials locally if reproducing the database extraction stage.
6. Select the configured Python environment as the Jupyter kernel.
7. Execute the analytical notebooks in numerical order.
8. Review the generated analytical outputs and final report.

Database credentials must not be committed to version control.

## Analytical Limitations

- The dataset is synthetic and does not represent verified real-world patient behavior.
- The 2026 reporting period is incomplete.
- Patient demographic characteristics are not included in the appointment analysis.
- Seven of eight source departments are represented in the appointment dataset.
- Statistical associations do not establish causation.
- Statistical significance does not necessarily indicate operational importance.
- Actual financial losses associated with missed appointments were not quantified.
- KPI denominators must remain consistent with the corresponding SQL analysis.

## Business Value

This project demonstrates an end-to-end analytical workflow integrating relational database extraction, data quality validation, exploratory analysis, statistical inference, visualization, and stakeholder-oriented reporting.

The analysis establishes a measurable appointment performance baseline and provides a foundation for evaluating future healthcare scheduling interventions.

## Related Project Phases

- PostgreSQL database design and SQL business analysis
- Advanced SQL trend analysis
- Tableau business intelligence dashboards

See the [main project README](../README.md) for the complete healthcare analytics capstone overview.