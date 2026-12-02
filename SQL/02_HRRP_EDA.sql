-- EXPLORATORY DATA ANALYSIS

SELECT *
FROM hrrp_clean;

-- Dataset Overview

-- dataset reporting period

SELECT
    MIN(start_date) AS reporting_period_start,
    MAX(end_date) AS reporting_period_end
FROM hrrp_clean;

-- total unique hospitals in dataset

SELECT 
	COUNT(DISTINCT facility_id) AS unique_facility
FROM hrrp_clean;

-- total records associated with each hospital

SELECT 
	facility_id,
    facility_name,
    COUNT(*) AS total_records
FROM hrrp_clean
GROUP BY facility_id, facility_name
ORDER BY 1;

-- total unique states in the dataset

SELECT 
	COUNT(DISTINCT state) AS unique_state
FROM hrrp_clean;

-- total records associated with each state 

SELECT 
	state,
    COUNT(*) AS total_records
FROM hrrp_clean
GROUP BY state
ORDER BY 1;

-- total unique measures

SELECT
    COUNT(DISTINCT measure_name) AS total_measures
FROM hrrp_clean;

-- number of distinct ERR values

SELECT 
	COUNT(DISTINCT excess_readmission_ratio) AS unique_err_values
FROM hrrp_clean;

-- number of distinct predicted readmission rates

SELECT 
	COUNT(DISTINCT predicted_readmission_rate) AS unique_predicted_rates
FROM hrrp_clean;

-- number of distinct expected readmission rates

SELECT 
	COUNT(DISTINCT expected_readmission_rate) AS unique_expected_rate
FROM hrrp_clean;

-- hospital distribution in each state

SELECT 
	state,
	COUNT(DISTINCT facility_id) AS unique_hospitals
FROM hrrp_clean
GROUP BY state
ORDER BY total_hospitals DESC;

-- completeness of performance statistics

SELECT 
	COUNT(*) AS total_records,
    SUM(CASE
		WHEN excess_readmission_ratio IS NOT NULL
		AND predicted_readmission_rate IS NOT NULL
		AND expected_readmission_rate IS NOT NULL THEN 1 ELSE 0
    END) AS complete_performance_statistics,
    SUM(CASE
		WHEN excess_readmission_ratio IS NULL
		OR predicted_readmission_rate IS NULL
		OR expected_readmission_rate IS NULL THEN 1 ELSE 0
    END) AS incomplete_performance_statistics
FROM hrrp_clean;

SELECT 
	COUNT(*) AS total_count
FROM hrrp_clean
WHERE performance_data_status = 'Available';

-- number of hospital records per readmission measure

SELECT 
	measure_name,
    COUNT(*) AS total_records
FROM hrrp_clean
GROUP BY measure_name
ORDER BY 2 DESC;

-- hospitals represented in all six measures

WITH cte AS (
SELECT 
	facility_id,
    facility_name,
    COUNT(*) AS total_records
FROM hrrp_clean
GROUP BY facility_id, facility_name
)
SELECT 
	COUNT(*) AS hospital_with_6_measures
FROM cte
WHERE count = 6;

-- hospitals represented in fewer than six measures

WITH cte AS (
SELECT 
	facility_id,
    facility_name,
    COUNT(*) AS total_records
FROM hrrp_clean
GROUP BY facility_id, facility_name
)
SELECT 
	COUNT(*) AS hospitals_with_fewer_than_six_measures
FROM cte
WHERE count < 6;

-- total number of hospitals in each category.

SELECT
    measure_name,
    COUNT(DISTINCT facility_id) AS hospitals_with_measure
FROM hrrp_clean
GROUP BY measure_name;

-- Overall Hospital Readmission Performance

-- min and max ERR across all records

SELECT 
	MIN(excess_readmission_ratio) AS min_err,
    MAX(excess_readmission_ratio) AS max_err
FROM hrrp_clean;

-- average ERR

SELECT 
	AVG(excess_readmission_ratio) AS avg_err
FROM hrrp_clean;

-- total record ERR availability
 
SELECT
	COUNT(*) AS total_records,
    COUNT(excess_readmission_ratio) AS available_err_records,
    SUM(CASE
		WHEN excess_readmission_ratio > 1 THEN 1 ELSE 0
    END) AS records_above_expected,
    SUM(CASE
		WHEN excess_readmission_ratio = 1 THEN 1 ELSE 0
    END) AS records_equal_expected,
    SUM(CASE
		WHEN excess_readmission_ratio < 1 THEN 1 ELSE 0
    END) AS records_below_expected,
    SUM(CASE
		WHEN excess_readmission_ratio IS NULL THEN 1 ELSE 0
    END) AS missing_err_records
FROM hrrp_clean;

-- summary by measure name

SELECT
	measure_name,
    AVG(excess_readmission_ratio) AS avg_err,
    MIN(excess_readmission_ratio) AS min_err,
    MAX(excess_readmission_ratio) AS max_err,
    COUNT(excess_readmission_ratio) AS available_records,
    COUNT(*) AS total_records
FROM hrrp_clean
GROUP BY measure_name;

-- Hospital-Level ERR Rankings and Threshold Analysis

-- top five hospitals with the highest ERR across the entire dataset

SELECT 
	facility_id,
    facility_name,
    state,
    measure_name,
    excess_readmission_ratio
FROM hrrp_clean
WHERE excess_readmission_ratio IS NOT NULL
ORDER BY excess_readmission_ratio DESC
LIMIT 5;

-- top five hospitals by highest ERR for each measure

WITH rank_cte AS (
    SELECT 
        facility_id,
        facility_name,
        state,
        measure_name,
        excess_readmission_ratio,
        ROW_NUMBER() OVER(
            PARTITION BY measure_name
            ORDER BY excess_readmission_ratio DESC
        ) AS rank_ed
    FROM hrrp_clean
    WHERE excess_readmission_ratio IS NOT NULL
)
SELECT *
FROM rank_cte
WHERE rank_ed <= 5
ORDER BY measure_name, rank_ed;

-- top five hospitals with the lowest ERR across the entire dataset

SELECT 
	facility_id,
    facility_name,
    state,
    measure_name,
    excess_readmission_ratio
FROM hrrp_clean
WHERE excess_readmission_ratio IS NOT NULL
ORDER BY excess_readmission_ratio ASC
LIMIT 5;

-- top five hospitals by lowest ERR for each measure

WITH rank_cte AS (
    SELECT 
        facility_id,
        facility_name,
        state,
        measure_name,
        excess_readmission_ratio,
        ROW_NUMBER() OVER(
            PARTITION BY measure_name
            ORDER BY excess_readmission_ratio ASC
        ) AS rank_ed
    FROM hrrp_clean
    WHERE excess_readmission_ratio IS NOT NULL
)
SELECT *
FROM rank_cte
WHERE rank_ed <= 5
ORDER BY measure_name, rank_ed;

-- hospitals with ERR more than 20% above expected

SELECT 
	facility_id,
    facility_name,
    state,
    measure_name,
    excess_readmission_ratio
FROM hrrp_clean
WHERE excess_readmission_ratio > 1.20;

-- hospitals with ERR at least 20% below expected

SELECT 
	facility_id,
    facility_name,
    state,
    measure_name,
    excess_readmission_ratio
FROM hrrp_clean
WHERE excess_readmission_ratio < 0.80;

SELECT
	SUM(CASE
		WHEN excess_readmission_ratio IS NOT NULL THEN 1 ELSE 0 
	END) AS available_err,
    COUNT(CASE 
        WHEN excess_readmission_ratio > 1.20 THEN 1 
    END) AS percent20_above,
    COUNT(CASE 
        WHEN excess_readmission_ratio > 1 
         AND excess_readmission_ratio <= 1.20 THEN 1 
    END) AS above_expected,
    COUNT(CASE 
        WHEN excess_readmission_ratio = 1 THEN 1 
    END) AS equal_to_expected,
    COUNT(CASE 
        WHEN excess_readmission_ratio > 0.80 
         AND excess_readmission_ratio < 1 THEN 1 
    END) AS below_expected,
    COUNT(CASE 
        WHEN excess_readmission_ratio <= 0.80 THEN 1 
    END) AS percent20_below,
    SUM(CASE
		WHEN excess_readmission_ratio IS NULL THEN 1 ELSE 0 
	END) AS missing_err
FROM hrrp_clean;

-- State-Level Performance
-- hospital distribution by state

-- top 5 states with the highest number of hospitals

SELECT 
	state,
    COUNT(DISTINCT facility_id) AS total_hospitals
FROM hrrp_clean
GROUP BY state
ORDER BY num_hospitals DESC
LIMIT 5;

-- top 5 states with the lowest number of hospitals

SELECT 
	state,
    COUNT(DISTINCT facility_id) AS total_hospitals
FROM hrrp_clean
GROUP BY state
ORDER BY num_hospitals ASC
LIMIT 5;

-- total unique hospitals represented across all states

SELECT 
	COUNT(DISTINCT facility_id) AS total_hospitals
FROM hrrp_clean;

-- average, min and max ERR for each state

SELECT 
    state,
    AVG(excess_readmission_ratio) AS avg_err,
    MAX(excess_readmission_ratio) AS max_err,
    MIN(excess_readmission_ratio) AS min_err,
    COUNT(excess_readmission_ratio) AS available_err
FROM hrrp_clean
GROUP BY state
ORDER BY avg_err DESC;

-- state performance classification

WITH state_err AS (
SELECT
	state,
    AVG(excess_readmission_ratio) AS avg_state_err
FROM hrrp_clean
GROUP BY state
HAVING COUNT(excess_readmission_ratio) > 0
),
state_classification AS (
SELECT
	state,
    avg_state_err,
	CASE 
		WHEN avg_state_err > 1 THEN 'Above expected'
		WHEN avg_state_err = 1 THEN 'Equal to expected'
        WHEN avg_state_err < 1 THEN 'Below expected'
	END AS classification
FROM state_err
)
SELECT
	classification,
    COUNT(*) AS state_count
FROM state_classification
GROUP BY classification;

-- Data Availability and Limitations

-- ERR availability for total record

WITH summary AS (
SELECT
	COUNT(*) AS total_records,
    SUM(CASE 
		WHEN excess_readmission_ratio IS NOT NULL THEN 1 ELSE 0
    END) AS available_err,
    SUM(CASE
		WHEN excess_readmission_ratio IS NULL THEN 1 ELSE 0
	END) AS missing_err
FROM hrrp_clean
)
SELECT
	*,
    ROUND(available_err / total_records * 100.0, 2) AS available_percent,
    ROUND(missing_err / total_records * 100.0, 2) AS missing_percent
FROM summary;

-- ERR availability by measure name

WITH summary AS (
SELECT
	measure_name,
	COUNT(*) AS total_records,
    SUM(CASE 
		WHEN excess_readmission_ratio IS NOT NULL THEN 1 ELSE 0
    END) AS available_err,
    SUM(CASE
		WHEN excess_readmission_ratio IS NULL THEN 1 ELSE 0
	END) AS missing_err
FROM hrrp_clean
GROUP BY measure_name
)
SELECT
	*,
    ROUND(available_err / total_records * 100.0, 2) AS available_percent,
    ROUND(missing_err / total_records * 100.0, 2) AS missing_percent
FROM summary;

-- top five states with the highest ERR availability

WITH summary AS (
    SELECT
        state,
        COUNT(*) AS total_records,
        COUNT(excess_readmission_ratio) AS available_err,
        COUNT(*) - COUNT(excess_readmission_ratio) AS missing_err
    FROM hrrp_clean
    GROUP BY state
)
SELECT
    *,
    ROUND(available_err / total_records * 100.0, 2) AS available_percent,
    ROUND(missing_err / total_records * 100.0, 2) AS missing_percent
FROM summary
ORDER BY available_percent DESC
LIMIT 5;

-- top five states with the lowest ERR availability

WITH summary AS (
SELECT
	state,
	COUNT(*) AS total_records,
    SUM(CASE 
		WHEN excess_readmission_ratio IS NOT NULL THEN 1 ELSE 0
    END) AS available_err,
    SUM(CASE
		WHEN excess_readmission_ratio IS NULL THEN 1 ELSE 0
	END) AS missing_err
FROM hrrp_clean
GROUP BY state
)
SELECT
	*,
    ROUND(available_err / total_records * 100.0, 2) AS available_percent,
    ROUND(missing_err / total_records * 100.0, 2) AS missing_percent
FROM summary
ORDER BY available_percent ASC
LIMIT 5;

-- footnote data check

SELECT 
	footnote,
    footnote_explanation,
	COUNT(*) AS total_records,
    SUM(CASE
		WHEN excess_readmission_ratio IS NOT NULL THEN 1 ELSE 0
	END) AS available_err,
    SUM(CASE
		WHEN excess_readmission_ratio IS NULL THEN 1 ELSE 0
	END) AS missing_err
FROM hrrp_clean
GROUP BY footnote, footnote_explanation;

-- ERR availability by footnote

SELECT
    footnote,
    footnote_explanation,
    COUNT(*) AS total_records,
    COUNT(excess_readmission_ratio) AS available_err,
    COUNT(*) - COUNT(excess_readmission_ratio) AS missing_err,
    ROUND(
        COUNT(excess_readmission_ratio) / COUNT(*) * 100.0, 2
    ) AS available_percent,
    ROUND(
        (COUNT(*) - COUNT(excess_readmission_ratio)) / COUNT(*) * 100.0, 2
    ) AS missing_percent
FROM hrrp_clean
GROUP BY footnote, footnote_explanation
ORDER BY footnote;
