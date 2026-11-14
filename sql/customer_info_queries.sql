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
# 03 rows found with NULL values in AGE, SURNAME columns
# also their ESTIMATEDSALARY column is suspicious
# leaving NULL values as they are -- as SURNAME is not a problem at all --
# AGE may be problem -- but we have other useful information like CREDIT SCORE, TENURE, GEOGRAPHY, GENDER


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

# checking for exact duplicate records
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





