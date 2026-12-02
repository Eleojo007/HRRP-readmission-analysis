-- INSPECT DATA

SELECT *
FROM hrrp_raw;

-- Total rows 18330
-- Total columns 12

-- creating staging table for cleaning

CREATE TABLE hrrp_staging AS
SELECT *
FROM hrrp_raw;

-- inspect staging table

SELECT *
FROM hrrp_staging;

-- FIXING FORMAT

SELECT
	*,
	TRIM(UPPER(facility_name)) AS cleaned_facility_name,
    TRIM(facility_id) AS cleaned_facility_id,
    TRIM(UPPER(state)) AS cleaned_state,
    TRIM(UPPER(measure_name)) AS cleaned_measure_name,
    TRIM(number_of_discharges) AS cleaned_num_discharge,
    TRIM(footnote) AS cleaned_footnote,
    TRIM(excess_readmission_ratio) AS cleaned_excess_readmission_ratio,
    TRIM(predicted_readmission_rate) AS cleaned_predicted_readmission_rate,
    TRIM(expected_readmission_rate) AS cleaned_expected_readmission_rate,
    TRIM(number_of_readmissions) AS cleaned_number_of_readmissions,
    TRIM(start_date) AS cleaned_start_date,
    TRIM(end_date) AS cleaned_end_date
FROM hrrp_staging;

-- implement changes

UPDATE hrrp_staging
SET facility_name = TRIM(facility_name),
    facility_id = TRIM(facility_id),
    state = TRIM(state),
    measure_name = TRIM(measure_name),
    number_of_discharges = TRIM(number_of_discharges),
    footnote = TRIM(footnote),
    excess_readmission_ratio = TRIM(excess_readmission_ratio),
    predicted_readmission_rate = TRIM(predicted_readmission_rate),
    expected_readmission_rate = TRIM(expected_readmission_rate),
    number_of_readmissions = TRIM(number_of_readmissions),
    start_date = TRIM(start_date),
    end_date = TRIM(end_date);
    
-- zero rows affected which means now rows had extra white spaces

UPDATE hrrp_staging
SET facility_name = UPPER(facility_name),
	state = UPPER(state),
    measure_name = UPPER(measure_name);
    
-- 90 rows affected

-- REMOVING DUPLICATES
-- checking for duplicates

WITH duplicateCTE AS (
SELECT
	*,
	ROW_NUMBER() OVER(PARTITION BY facility_name, facility_id, measure_name ORDER BY start_date) AS row_rank
FROM hrrp_staging
)
SELECT *
FROM duplicateCTE
WHERE row_rank > 1;

-- zero duplicates found

-- FIXING BLANK CELLS AND INVALID VALUES
-- checking for blank and null cells

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN facility_name IS NULL
        OR facility_name = '' THEN 1 ELSE 0 END) AS facility_name_missing,
    SUM(CASE WHEN facility_id IS NULL
        OR facility_id = '' THEN 1 ELSE 0 END) AS facility_id_missing,
    SUM(CASE WHEN state IS NULL
        OR state = '' THEN 1 ELSE 0 END) AS state_missing,
    SUM(CASE WHEN measure_name IS NULL
        OR measure_name = '' THEN 1 ELSE 0 END) AS measure_name_missing,
    SUM(CASE WHEN number_of_discharges IS NULL
        OR number_of_discharges = '' THEN 1 ELSE 0 END) AS discharges_missing,
    SUM(CASE WHEN footnote IS NULL
        OR footnote = '' THEN 1 ELSE 0 END) AS footnote_missing,
    SUM(CASE WHEN excess_readmission_ratio IS NULL
        OR excess_readmission_ratio = '' THEN 1 ELSE 0 END) AS err_missing,
    SUM(CASE WHEN predicted_readmission_rate IS NULL
        OR predicted_readmission_rate = '' THEN 1 ELSE 0 END) AS predicted_rate_missing,
    SUM(CASE WHEN expected_readmission_rate IS NULL
        OR expected_readmission_rate = '' THEN 1 ELSE 0 END) AS expected_rate_missing,
    SUM(CASE WHEN number_of_readmissions IS NULL
        OR number_of_readmissions = '' THEN 1 ELSE 0 END) AS readmissions_missing,
    SUM(CASE WHEN start_date IS NULL
        OR start_date = '' THEN 1 ELSE 0 END) AS start_date_missing,
    SUM(CASE WHEN end_date IS NULL
        OR end_date = '' THEN 1 ELSE 0 END) AS end_date_missing
FROM hrrp_staging;

-- all other columns have zero blank and null rows except for footnote
-- footnote has 11343 

SELECT 
	COUNT(*) as blank_rows
FROM hrrp_staging
WHERE footnote = '';

-- all 11343 for footnote are blanks
-- we'll convert all blank rows under footnote to NULL

SELECT 
	footnote, 
    CASE WHEN footnote = '' THEN NULL ELSE footnote END AS corrected
FROM hrrp_staging;
 
-- implement change

UPDATE hrrp_staging
SET footnote = CASE WHEN footnote = '' THEN NULL ELSE footnote END;

-- 11343 rows were changed from blanks to NULL to be investigated later
-- investigating N/A and too few to report

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN facility_name = 'N/A' THEN 1 ELSE 0 END) AS facility_name_invalid,
    SUM(CASE WHEN facility_id = 'N/A' THEN 1 ELSE 0 END) AS facility_id_invalid,
    SUM(CASE WHEN state = 'N/A' THEN 1 ELSE 0 END) AS state_invalid,
    SUM(CASE WHEN measure_name = 'N/A' THEN 1 ELSE 0 END) AS measure_name_invalid,
    SUM(CASE WHEN number_of_discharges = 'N/A' THEN 1 ELSE 0 END) AS discharges_invalid,
    SUM(CASE WHEN footnote = 'N/A' THEN 1 ELSE 0 END) AS footnote_invalid,
    SUM(CASE WHEN excess_readmission_ratio = 'N/A' THEN 1 ELSE 0 END) AS err_invalid,
    SUM(CASE WHEN predicted_readmission_rate = 'N/A' THEN 1 ELSE 0 END) AS predicted_rate_invalid,
    SUM(CASE WHEN expected_readmission_rate = 'N/A' THEN 1 ELSE 0 END) AS expected_rate_invalid,
    SUM(CASE WHEN number_of_readmissions = 'N/A' THEN 1 ELSE 0 END) AS readmissions_invalid,
    SUM(CASE WHEN start_date = 'N/A' THEN 1 ELSE 0 END) AS start_date_invalid,
    SUM(CASE WHEN end_date = 'N/A' THEN 1 ELSE 0 END) AS end_date_invalid
FROM hrrp_staging;

-- number_of_discharges has 10088 N/A rows
-- excess_readmission_ratio has 6610 N/A rows
-- predicted_readmission_rate has 6610 N/A rows
-- expected_readmission_rate has 6610 N/A rows
-- number_of_readmissions has 6610 N/A rows

SELECT 
	excess_readmission_ratio,
    predicted_readmission_rate,
    expected_readmission_rate,
    number_of_readmissions
FROM hrrp_staging
WHERE expected_readmission_rate = 'N/A';

-- all 6610 rows had N/A for excess_readmission_ratio, predicted_readmission_rate, expected_readmission_rate, number_of_readmissions
-- all rows are interlinked so N/A rows for these columns result in N/A for others
-- if predicted_readmission_rate and expected_readmission_rate are N/A then excess_readmission_ratio will be missing so N/A 

-- investigating N/A values for ERR, predicted_readmission_rate, expected_readmission_rate
-- going through the hospital dataset dictionary, i discovered N/A readmission statistics are linked with footnote
-- footnote explains why that row has N/A values

SELECT 
	footnote,
	excess_readmission_ratio,
    predicted_readmission_rate,
    expected_readmission_rate
FROM hrrp_staging
WHERE expected_readmission_rate = 'N/A';

-- every N/A row had a footnote explaining why

-- investigating footnote with values

SELECT 
	footnote,  
    excess_readmission_ratio,
    predicted_readmission_rate,
    expected_readmission_rate
FROM hrrp_staging
WHERE footnote IS NOT NULL;

-- not every footnote with values is N/A, value 29 contains values and in some number_of_readmission column, it shows to few to report

SELECT 
	DISTINCT footnote
FROM hrrp_staging;

-- footnote 1 means the number of cases/patients is too few to report
-- footnote 5 means results are not available for this reporting period
-- footnote 7 means no cases met the criteria for this measure
-- footnote 29 means this measure was calculated using partial performance period data due to a CMS-approved exception
-- NULL footnote means no footnote was recorded
-- Investigation confirmed that records without footnotes have complete performance statistics

-- investigating footnote special case like 29

SELECT 
	footnote,  
    excess_readmission_ratio,
    predicted_readmission_rate,
    expected_readmission_rate
FROM hrrp_staging
WHERE footnote = '29';

-- all 377 rows contains complete values 

-- we'll create column explaining each footnote for this

ALTER TABLE hrrp_staging
ADD COLUMN footnote_explanation VARCHAR(255);

-- 

SELECT
	*,
    CASE 
    WHEN footnote = '1' THEN 'Cases Too Few to Report' 
    WHEN footnote = '5' THEN 'Result Not Available'
    WHEN footnote = '7' THEN 'No Cases Met Criteria'
    WHEN footnote = '29' THEN 'Partial Performance Period Data'
    ELSE 'No Footnote Recorded' END AS footnote_text
FROM hrrp_staging;

-- Implement changes

UPDATE hrrp_staging
SET footnote_explanation = CASE 
    WHEN footnote = '1' THEN 'Cases Too Few to Report' 
    WHEN footnote = '5' THEN 'Result Not Available'
    WHEN footnote = '7' THEN 'No Cases Met Criteria'
    WHEN footnote = '29' THEN 'Partial Performance Period Data'
    ELSE 'No Footnote Recorded' END;

-- Investigating N/A and Too Few to report values for number_of_discharges and number_of_readmissions

SELECT 
	footnote,
    number_of_discharges,
    number_of_readmissions
FROM hrrp_staging
WHERE number_of_discharges LIKE 'n/a';

-- 10088 rows returned for N/A number_of_discharges
-- Some of thses rows contains footnote value while others have null footnote values

SELECT
    number_of_readmissions,
    COUNT(*) AS record_count
FROM hrrp_staging
WHERE number_of_discharges = 'N/A'
GROUP BY number_of_readmissions
ORDER BY record_count DESC;

-- all 10088 rows contains N/A number_of_discharges had two distinct values for number_of_readmissions
-- 6405 rows has N/A values while the remaining 3683 rows contains Too Few to Report 

SELECT
    COUNT(*) AS total_discharge_na,
    SUM(CASE
        WHEN number_of_readmissions = 'N/A'
        THEN 1 ELSE 0
    END) AS readmissions_na,
    SUM(CASE
        WHEN number_of_readmissions = 'Too Few to Report'
        THEN 1 ELSE 0
    END) AS readmissions_too_few,
    SUM(CASE
        WHEN number_of_readmissions IS NULL
             OR number_of_readmissions = ''
        THEN 1 ELSE 0
    END) AS readmissions_blank
FROM hrrp_staging
WHERE number_of_discharges = 'N/A';

-- confirming total rows with N/A and Too Few to Report
-- total N/A for number_of_discharges is 10088
-- total N/A for number_of_readmissions is 6405
-- total Too Few to Report for number of readmmissions is 3683
-- total blank rows are zero

-- Investigating performance statistics for all 10088 rows

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN excess_readmission_ratio <> 'N/A'
        THEN 1 ELSE 0 END) AS err_available,
    SUM(CASE WHEN predicted_readmission_rate <> 'N/A'
        THEN 1 ELSE 0 END) AS predicted_rate_available,
    SUM(CASE WHEN expected_readmission_rate <> 'N/A'
        THEN 1 ELSE 0 END) AS expected_rate_available
FROM hrrp_staging
WHERE number_of_discharges = 'N/A';

-- out of all 10088 rows, only 3683 rows had values for performance statistics

-- Investigating footnote related to all 3683 rows

SELECT
    footnote,
    COUNT(*) AS record_count
FROM hrrp_staging
WHERE number_of_discharges = 'N/A'
AND excess_readmission_ratio <> 'N/A'
GROUP BY footnote;

-- footnote value 29 had 138 rows with performance statistics
-- footnote value NULL had 3545 count with performnace statistics
-- the total is 3683 

-- invvestigating NULL footnote group for N/A number_of_discharges

SELECT
    number_of_readmissions,
    COUNT(*) AS record_count
FROM hrrp_staging
WHERE number_of_discharges = 'N/A'
AND footnote IS NULL
GROUP BY number_of_readmissions;

--  Contains only 'Too few to report' value which has 3545 count. This is for footnote value NULL

SELECT
    number_of_readmissions,
    COUNT(*) AS record_count
FROM hrrp_staging
WHERE number_of_discharges = 'N/A'
AND footnote = '29'
GROUP BY number_of_readmissions;

-- Contains only 'Too few to report' value which has 138 count. This is for footnote value 29

-- Investigating zero values in number_of_discharges

SELECT 
	number_of_discharges,
    footnote,
    excess_readmission_ratio,
    predicted_readmission_rate,
    expected_readmission_rate,
    number_of_readmissions
FROM hrrp_staging
WHERE number_of_discharges = '0';

-- 205 rows contain zero values
-- All 205 rows contain N/A for performance statistics
-- All 205 rows contain N/A for number_of_readmissions
-- All 205 rows contain value 7 for footnote

SELECT 
	footnote,
	COUNT(*) AS footnote_count
FROM hrrp_staging
GROUP BY footnote;

-- footnote value 7 has 205 count, so every footnote value 7 row has number_of_discharge value 0
-- 205 zero-discharge records retained because investigation linked them to footnote 7

-- confirming rows with value zero for number of discharges

SELECT 
	SUM(CASE 
    WHEN number_of_discharges = '0' THEN 1 ELSE 0 END) AS discharge_zero,
    SUM(CASE 
    WHEN footnote = '7' THEN 1 ELSE 0 END) AS footnote_7,
	SUM(CASE 
    WHEN excess_readmission_ratio = 'N/A' THEN 1 ELSE 0 END) AS discharge_na,
	SUM(CASE 
    WHEN predicted_readmission_rate = 'N/A' THEN 1 ELSE 0 END) AS predicted_na,
	SUM(CASE 
    WHEN expected_readmission_rate = 'N/A' THEN 1 ELSE 0 END) AS expected_na,
	SUM(CASE 
    WHEN number_of_readmissions = 'N/A' THEN 1 ELSE 0 END) AS readmissions_na,
    SUM(CASE 
    WHEN number_of_readmissions = 'Too Few to Report' THEN 1 ELSE 0 END) AS readmissions_too_few
FROM hrrp_staging
WHERE number_of_discharges = '0';

-- 0 value discharges is 205
-- 7 value footnote is 205
-- N/A discharge value is 205
-- N/A predicted valuee is 205
-- N/A expected value is 205
-- N/A readmissions value is 205
-- Too few to report readmissions value is 0

--  Data quality checks will be created for some columns to make it easier to understand

ALTER TABLE hrrp_staging
ADD COLUMN discharge_data_status VARCHAR(255),
ADD COLUMN readmission_data_status VARCHAR(255),
ADD COLUMN performance_data_status VARCHAR(255);

-- number_of_discharges quality check

SELECT 
	*,
    CASE 
    WHEN number_of_discharges = 'N/A' THEN 'Unavailable'
    ELSE 'Available'
    END AS discharge_status
FROM hrrp_staging;

-- Implement changes

UPDATE hrrp_staging
SET discharge_data_status = CASE 
    WHEN number_of_discharges = 'N/A' THEN 'Unavailable'
    ELSE 'Available'
    END;
    
-- number_of_readmissions quality check

SELECT 
	*,
    CASE 
    WHEN number_of_readmissions = 'N/A' THEN 'Unavailable'
    WHEN number_of_readmissions = 'Too Few to Report' THEN 'Supressed'
    ELSE 'Available'
    END AS readmissions_status
FROM hrrp_staging;

-- Implement changes

UPDATE hrrp_staging
SET readmission_data_status = CASE 
    WHEN number_of_readmissions = 'N/A' THEN 'Unavailable'
    WHEN number_of_readmissions = 'Too Few to Report' THEN 'Supressed'
    ELSE 'Available'
    END;

-- performance statistics quality check

SELECT 
	*,
    CASE
    WHEN excess_readmission_ratio = 'N/A'
      OR predicted_readmission_rate = 'N/A'
      OR expected_readmission_rate = 'N/A'
    THEN 'Unavailable'
    ELSE 'Available'
END AS performance_status
FROM hrrp_staging;

-- Implement changes

UPDATE hrrp_staging
SET performance_data_status = CASE
    WHEN excess_readmission_ratio = 'N/A'
      OR predicted_readmission_rate = 'N/A'
      OR expected_readmission_rate = 'N/A'
    THEN 'Unavailable'
    ELSE 'Available'
END;
    
-- Converting all special values like N/A and Too Few to Report to NULL so datatype for each column can be set

UPDATE hrrp_staging
SET number_of_discharges = NULL
WHERE number_of_discharges = 'N/A';

-- All 10088 rows with N/A values converted to NULL

SELECT
	footnote,
    number_of_discharges,
    excess_readmission_ratio,
    predicted_readmission_rate,
    expected_readmission_rate,
    number_of_readmissions
FROM hrrp_staging
WHERE number_of_readmissions IN ('N/A', 'Too Few to Report');

UPDATE hrrp_staging
SET excess_readmission_ratio = NULL
WHERE excess_readmission_ratio = 'N/A';

-- All 6610 rows with N/A values converted to NULL

UPDATE hrrp_staging
SET predicted_readmission_rate = NULL
WHERE predicted_readmission_rate = 'N/A';

-- All 6610 rows with N/A values converted to NULL

UPDATE hrrp_staging
SET expected_readmission_rate = NULL
WHERE expected_readmission_rate = 'N/A';

-- All 6610 rows with N/A values converted to NULL
-- converted 6,610 N/A performance values to NULL after investigating their associated footnotes

UPDATE hrrp_staging
SET number_of_readmissions = NULL
WHERE number_of_readmissions IN ('N/A', 'Too Few to Report');

-- All 10293 rows with N/A and Too few to report values converted to NULL
-- converted 10,293 N/A and Too Few to Report readmission counts to NULL while preserving their original availability classifications

-- inspecting changes

SELECT *
FROM hrrp_staging;

-- Changing data format for start_date and end_date

UPDATE hrrp_staging
SET start_date = STR_TO_DATE(start_date, '%m/%d/%Y');

-- 18330 rows converted

UPDATE hrrp_staging
SET end_date = STR_TO_DATE(end_date, '%m/%d/%Y');

-- 18330 rows converted

-- CHANGING DATATYPES 

DESCRIBE hrrp_staging;

ALTER TABLE hrrp_staging
MODIFY COLUMN number_of_discharges INT,
MODIFY COLUMN footnote INT,
MODIFY COLUMN excess_readmission_ratio DECIMAL(10, 4),
MODIFY COLUMN predicted_readmission_rate DECIMAL(10, 4),
MODIFY COLUMN expected_readmission_rate DECIMAL(10, 4),
MODIFY COLUMN number_of_readmissions INT,
MODIFY COLUMN start_date DATE,
MODIFY COLUMN end_date DATE;

-- Columns datatypes were converted to correct datatype

DESCRIBE hrrp_staging;

-- datatypes confirmed

-- Checking end_date and start_date

SELECT 
	start_date,
    end_date
FROM hrrp_staging;

-- All 18330 rows share the same start_date and end_date
-- This is explained in the data dictionary
-- start_date and end_date indicate the measurement period for each measure name in eaach facility
-- All measurement period lasted 36 months

-- checking for duplicates one final time

WITH duplicateCTE AS (
SELECT
	*,
	ROW_NUMBER() OVER(PARTITION BY facility_name, facility_id, measure_name ORDER BY start_date) AS row_rank
FROM hrrp_staging
)
SELECT *
FROM duplicateCTE
WHERE row_rank > 1;

-- zero duplicates found

-- create clean table for data

CREATE TABLE hrrp_clean AS
SELECT *
FROM hrrp_staging;

-- FINAL INSPECTION

SELECT *
FROM hrrp_clean;

-- FINAL REPORT
-- Rows before cleaning was 18330
-- Rows after cleaning is 18330
-- Columns before cleaning was 12
-- Columns after cleaning is 16
-- Duplicate rows before cleaning was 0
-- Duplicate rows after cleaning is 0
-- 10088 rows with N/A values in number_of_discharges column converted to NULL
-- Data quality flag check was created for number_of_discharges status
-- 11343 rows with Blanks in footnote column converted to NULL
-- Data quality flag check was created for footnote explanation 
-- 6610 rows with N/A values in excess_readmission_ratio column was converted to NULL
-- 6610 rows with N/A values in predicted_readmission_rate column was converted to NULL
-- 6610 rows with N/A values in expected_readmission_rate column was converted to NULL
-- Data quality flag check was created for performance_data_statistics (ERR, Predicted rate and expected rate)
-- 10293 rows with N/A and Too Few to Report values in number_of_readmissions column was converted to NULL
-- Data quality flag check was created for number_of_readmissions status

