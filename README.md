# Hospital Readmissions and Quality Performance Analysis (CMS HRRP)

## Project Overview

This project analyzes hospital readmission performance using data from the **Centers for Medicare & Medicaid Services (CMS) Hospital Readmissions Reduction Program (HRRP)**.

The objective is to examine hospital-level readmission performance across different conditions and procedures, compare performance across U.S. states, identify differences between predicted and expected readmission rates, and investigate the availability of reported performance data.

The project uses **MySQL** for data cleaning and exploratory data analysis (EDA), and **Tableau Public** for data visualization and dashboard development.

## Business Objectives

The analysis focuses on the following questions:

- What does overall hospital readmission performance look like across the dataset?
- How do hospitals perform across the six HRRP measures?
- Which hospitals have the highest and lowest average Excess Readmission Ratios (ERR)?
- How does readmission performance vary across states?
- What proportion of hospital-measure records have available ERR values?
- Which measures and states have the highest and lowest ERR data availability?
- What do the CMS footnotes reveal about unavailable or suppressed performance results?

## Dataset Information

**Source:** Centers for Medicare & Medicaid Services (CMS)

**Dataset:** Hospital Readmissions Reduction Program (HRRP)

**Official dataset:** https://data.cms.gov/provider-data/dataset/9n3s-kdb3

**Reporting period:** July 1, 2021 – June 30, 2024

### Dataset Overview

| Description | Value |
|---|---:|
| Total records | 18,330 |
| Hospitals | 3,055 |
| Measures | 6 |
| States | 51 |
| Original columns | 12 |

Each record represents a hospital's reported result for a particular readmission measure.

### Measures Covered

The dataset contains six readmission measures:

- AMI – Acute Myocardial Infarction
- CABG – Coronary Artery Bypass Graft
- COPD – Chronic Obstructive Pulmonary Disease
- HF – Heart Failure
- HIP-KNEE – Hip/Knee Arthroplasty
- PN – Pneumonia

## Understanding Excess Readmission Ratio (ERR)

The Excess Readmission Ratio is a measure used to compare a hospital's predicted readmission rate with its expected readmission rate.

**ERR = Predicted Readmission Rate / Expected Readmission Rate**

Interpretation:

| ERR Value | Interpretation |
|---|---|
| Greater than 1.00 | Predicted readmissions are above expected |
| Equal to 1.00 | Predicted readmissions equal expected |
| Less than 1.00 | Predicted readmissions are below expected |

For example:
- An ERR of 1.20 indicates a predicted readmission rate 20% above expected.
- An ERR of 0.80 indicates a predicted readmission rate 20% below expected.
- An ERR of 1.00 indicates performance equal to the expected benchmark.

## Tools and Technologies

- **MySQL:** Data cleaning, transformation, data quality checks, and exploratory data analysis.
- **Tableau Public:** Data visualization and interactive dashboard development.
- **Microsoft Excel / Google Sheets:** Supporting data inspection and validation.
- **GitHub:** Project documentation and portfolio presentation.

## Project Workflow

### 1. Data Loading and Inspection

- Imported the original CMS dataset into MySQL.
- Examined the dataset structure, column types, and record counts.
- Identified missing values, special text values, and potential data quality issues.

### 2. Data Cleaning and Preparation

Created a staging table to preserve the original raw data while carrying out cleaning operations.

Key cleaning activities included:

- Removed unnecessary leading and trailing whitespace using `TRIM()`.
- Standardized text values using `UPPER()`.
- Checked for duplicate hospital-measure records using `ROW_NUMBER()`.
- Investigated missing and special values, including `N/A` and `Too Few to Report`.
- Created data availability status fields before converting placeholders to `NULL`.
- Investigated zero-discharge records and retained valid reported zeros.
- Converted numeric columns and date columns to appropriate data types.
- Conducted validation checks after cleaning.

### 3. Exploratory Data Analysis (EDA)

Performed SQL-based analysis across five major areas:

1. **Dataset Overview:** Examined the number of hospitals, states, measures, and records.
2. **Overall Readmission Performance:** Investigated ERR distribution, averages, and performance categories.
3. **Hospital-Level Performance:** Examined hospital rankings and ERR threshold categories.
4. **State-Level Performance:** Compared average ERR and hospital distribution across states.
5. **Data Availability and Limitations:** Investigated missing performance data, measure-level availability, state-level availability, and CMS footnotes.

## Key Findings

### Overall Readmission Performance

- Minimum ERR: **0.4698**
- Maximum ERR: **1.6297**
- Average ERR: **1.0018**
- Available ERR records: **11,720**
- Missing ERR records: **6,610**

Among the 11,720 records with available ERR:

| Performance Category | Records | Percentage |
|---|---:|---:|
| Below Expected | 6,070 | 51.79% |
| Above Expected | 5,643 | 48.15% |
| Equal to Expected | 7 | 0.06% |

The number of records below expected exceeded the number above expected by 427.

### Performance by Measure

All six measures had average ERR values slightly above 1.00.

| Measure | Average ERR |
|---|---:|
| HIP-KNEE | 1.00399 |
| CABG | 1.00179 |
| AMI | 1.00176 |
| PN | 1.00149 |
| HF | 1.00144 |
| COPD | 1.00113 |

HIP-KNEE had the highest average ERR, while COPD had the lowest.

CABG had the highest proportion of missing ERR records, while PN had the lowest.

### State-Level Performance

- Massachusetts, New Jersey, Florida, Illinois, and Mississippi were among the five states with the highest average ERR.
- Idaho, North Dakota, Maine, Montana, and Utah were among the five states with the lowest average ERR.
- Ohio had the highest maximum ERR among states.
- California had the lowest minimum ERR among states.

State-level data availability also varied, demonstrating differences in the completeness of reported performance records.

### Data Availability and CMS Footnotes

The analysis identified 6,610 records without available ERR values.

The footnote investigation showed that:

- 3,255 records were classified as Result Not Available.
- 3,150 records were classified as Cases Too Few to Report.
- 205 records were classified as No Cases Met Criteria.
- 377 records had Partial Performance Period Data.
- 11,343 records had no footnote recorded.

The 377 records with Partial Performance Period Data and the 11,343 records with no footnote recorded had available ERR values in this dataset.

## Tableau Dashboards

Four interactive dashboards were developed to communicate the findings.

### 1. Executive Overview

Provides a summary of the dataset and overall readmission performance, including:

- Total hospitals, states, and measures.
- ERR distribution.
- Average ERR by measure.
- Overall ERR data availability.

![Executive Overview](Dashboard_Images/Executive_Overview.png)

### 2. Hospital-Level Performance

Explores differences in hospital-level readmission performance through:

- Top five hospitals by average ERR for each selected measure.
- Bottom five hospitals by average ERR for each selected measure.
- ERR threshold distribution.
- Hospital-level performance details.

![Hospital-Level Performance](Dashboard_Images/Hospital_Level_Performance.png)

### 3. State-Level Performance

Examines geographic differences in hospital readmission performance through:

- Average ERR by state.
- Top five and bottom five states by average ERR.
- Hospital distribution across states.
- Top ten states by hospital count.

![State-Level Performance](Dashboard_Images/State_Level_Performance.png)

### 4. Data Availability and Limitations

Examines the completeness of reported ERR performance data through:

- Overall ERR data availability.
- ERR availability by measure.
- ERR availability by state.
- CMS footnote analysis.

![Data Availability and Limitations](Dashboard_Images/Data_Availability_and_Limitations.png)

## Limitations and Considerations

- The dataset represents U.S. hospital readmission performance under CMS HRRP and should not be treated as representative of hospitals in other healthcare systems.
- ERR is a risk-adjusted performance measure, not a direct count of readmissions or a national readmission rate.
- The overall average ERR in this project is an unweighted descriptive average of available hospital-measure records. It is not a national patient-level readmission rate.
- Missing, suppressed, or unavailable performance values should not be interpreted as zero.
- Hospital rankings are based on the selected ERR measure and should not be interpreted as rankings of overall hospital quality.
- Differences in data availability should be considered when comparing hospitals, measures, and states.
- The analysis is descriptive and does not establish causal relationships between hospital characteristics and readmission performance.

## Repository Structure

The repository is organized to make the analytical workflow easy to follow.

```text
Hospital-Readmissions-Analysis/
│
├── SQL/
│   ├── 01_HRRP_data_cleaning.sql
│   ├── 02_HRRP_EDA.sql
│
├── Tableau/
│   └── [HRRP_Readmission_Analysis.twbx]
│
├── Dashboard_Screenshots/
│   ├── Executive_Overview.png
│   ├── Hospital_Level_Performance.png
│   ├── State_Level_Performance.png
│   └── Data_Availability_and_Limitations.png
│
└── README.md
```

## How to Explore the Project

1. Review the SQL scripts to understand the data inspection, cleaning, and EDA processes.
2. Visit the official CMS dataset source to access the original data.
3. Open the Tableau workbook using Tableau Public or compatible Tableau software.
4. Explore the four dashboards to examine hospital performance, state comparisons, and data availability.

## Conclusion

This project demonstrates the use of SQL for data cleaning and exploratory data analysis, alongside Tableau for developing interactive dashboards.

The analysis explored hospital readmission performance across six measures and 51 states, identified differences in ERR performance, and examined the availability of reported data.

Beyond identifying performance patterns, the project highlights the importance of data quality, analytical context, and responsible interpretation when working with healthcare performance indicators.
