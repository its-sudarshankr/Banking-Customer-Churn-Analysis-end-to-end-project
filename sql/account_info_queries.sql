SELECT * FROM customer_churn.account_info;

# to drop unwanted columns
ALTER TABLE account_info
DROP COLUMN `Unnamed: 7`,
DROP COLUMN `Unnamed: 8` ;

# to check number of columns
SELECT COUNT(*) FROM account_info ;
# matched with original table

# to check for NULL values in each columns
SELECT COUNT(*) - COUNT(customerid) AS null_count,
       COUNT(*) - COUNT(balance) AS null_count,
       COUNT(*) - COUNT(numofproducts) AS null_count,
       COUNT(*) - COUNT(hascrcard) AS null_count,
       COUNT(*) - COUNT(tenure) AS null_count,
       COUNT(*) - COUNT(isactivemember) AS null_count,
       COUNT(*) - COUNT(exited) AS null_count
FROM account_info ;
# no null found

# to clean 'Balance' column -- removing EURO symbol
UPDATE account_info
SET balance = REGEXP_REPLACE(balance, '[^0-9.]', '');

# changing data type of 'Balance' column
ALTER TABLE account_info
MODIFY COLUMN balance DECIMAL(10, 2);

# checking 'HasCrCard' and 'IsActiveMember' column for any inconsistency
SELECT DISTINCT hascrcard, isactivemember
FROM account_info ;

UPDATE account_info
SET hascrcard = TRIM(hascrcard),
    isactivemember = TRIM(isactivemember)
WHERE hascrcard <> TRIM(hascrcard) 
OR isactivemember <> TRIM(isactivemember) ;

# checking 'Exited' column for any inconsistent values
SELECT DISTINCT exited
FROM account_info ;

# checking for any duplicate values
WITH ranked AS(
	SELECT *,
           ROW_NUMBER() OVER(PARTITION BY customerid, balance, hascrcard, tenure 
           ORDER BY (SELECT NULL) ) AS row_num
	FROM account_info
)
SELECT *
FROM ranked
WHERE row_num > 1 ;

     # Physically verifying duplicate records
SELECT *
FROM account_info
WHERE customerid IN (15628319 , 15634602) ;

# Deduplicating and creating a new cleaned table
CREATE TABLE account_info_cleaned AS
SELECT customerid, balance, numofproducts, hascrcard, tenure, isactivemember, exited
FROM(
	SELECT *,
           ROW_NUMBER() OVER(PARTITION BY customerid, balance, hascrcard, tenure 
           ORDER BY (SELECT NULL) ) AS row_num
	FROM account_info
) AS ranked
WHERE row_num = 1 ;

# Verifying new table
SELECT COUNT(*) FROM account_info_cleaned ;

SELECT * FROM account_info_cleaned ;

DROP TABLE account_info ;

