SELECT * FROM customer_churn.customer_info;

SELECT COUNT(*) FROM customer_info;

ALTER TABLE customer_info
DROP COLUMN `Unnamed: 9`,
DROP COLUMN `Unnamed: 10`, 
DROP COLUMN `Unnamed: 11`, 
DROP COLUMN `Unnamed: 12`, 
DROP COLUMN `Unnamed: 13` ;

UPDATE customer_info
SET estimatedsalary = REGEXP_REPLACE(estimatedsalary, '[^0-9.]', '') ;


ALTER TABLE customer_info
MODIFY COLUMN estimatedsalary DECIMAL(10,2),
MODIFY COLUMN tenure INT,
MODIFY COLUMN age INT ;

# checking for NULL values
SELECT COUNT(*) - COUNT(customerid) AS null_count,
       COUNT(*) - COUNT(surname) AS null_count,
       COUNT(*) - COUNT(creditscore) AS null_count,
	   COUNT(*) - COUNT(Geography) AS null_count,
	   COUNT(*) - COUNT(gender) AS null_count,
	   COUNT(*) - COUNT(age) AS null_count,
	   COUNT(*) - COUNT(tenure) AS null_count,
	   COUNT(*) - COUNT(estimatedsalary) AS null_count
FROM customer_info ;

SELECT * 
FROM customer_info
WHERE surname IS NULL
OR age IS NULL ;
-- 03 rows found with NULL values in AGE, SURNAME columns
-- also their ESTIMATEDSALARY column is suspicious
-- Leaving NULL in 'surname' as it is because other fields are available for analysis

-- Imputing NULL values in AGE column with their respective country's median values
WITH ranked AS(
	SELECT
		geography,
        age,
        ROW_NUMBER() OVER(PARTITION BY geography
        ORDER BY age) AS rn,
        COUNT(age) OVER(PARTITION BY geography) AS   -- as null value is present in AGE column
        geo_count
	FROM customer_info_cleaned
),
medians AS (
	SELECT
		geography,
		ROUND(AVG(age)) AS median_age
	FROM ranked
	WHERE rn BETWEEN
	geo_count/2 AND geo_count/2 + 1
	GROUP BY geography 
)              
UPDATE customer_info_cleaned c
JOIN medians m
ON c.geography = m.geography
SET c.age = m.median_age
WHERE c.age IS NULL ; 

# checking for NULL in AGE columns
SELECT COUNT(*) - COUNT(age) AS null_count
FROM customer_info_cleaned ;           
# Output : 0

# checking for negative numbers in estimatedsalary column
SELECT *
FROM customer_info
WHERE estimatedsalary <= 0
OR creditscore <= 0
OR age <= 0
OR tenure < 0 ;
# nothing found

# checking for inconsistencies of names in SURNAME, GEOGRAPHY, GENDER columns
SELECT DISTINCT gender
FROM customer_info ;

SELECT DISTINCT geography
FROM customer_info ;
#FRA, Spain, French, France, Germany

# changing FRA and French --> France
UPDATE customer_info
SET geography = 'France'
WHERE geography = 'FRA'
OR geography = 'French' ;

# checking names for unwanted characters
SELECT *
FROM customer_info
WHERE surname REGEXP'[^A-Za-z ]' ;
# leaving characters as they are -- as each record is unique
# customerids' are unique -- surnames don't matter that much

# removing leading and trailing spaces
UPDATE customer_info
SET surname = TRIM(surname) 
WHERE surname <> TRIM(surname) ;

-- checking for exact duplicate records
WITH ranked AS(
	SELECT *,
           ROW_NUMBER() OVER(PARTITION BY customerid, surname, age, creditscore 
           ORDER BY (SELECT NULL) ) AS row_num
	FROM customer_info
)
SELECT *
FROM ranked
WHERE row_num > 1 ;
# 15628319	Walker	792	French	Female	28	4	38190.78	2

# deduplicating and creating a new cleaned table
CREATE TABLE customer_info_cleaned AS
SELECT customerid, surname, creditscore, geography, gender, age, tenure, estimatedsalary
FROM (
	SELECT *,
           ROW_NUMBER() OVER(PARTITION BY customerid, surname, age, creditscore 
           ORDER BY (SELECT NULL) ) AS row_num
	FROM customer_info
) AS ranked
WHERE row_num = 1 ;

# viewing new table
SELECT COUNT(*) FROM customer_info_cleaned ;

SELECT * FROM customer_info_cleaned;

DROP TABLE customer_info ;





