# Joining both tables using common 'Customerid' column
CREATE TABLE bank_records AS
SELECT a.*, b.balance, b.numofproducts, b.hascrcard, b.isactivemember, b.exited
FROM customer_info_cleaned a
JOIN account_info_cleaned b
ON a.customerid = b.customerid ;

# Verifying the new table
SELECT COUNT(*) FROM bank_records;
SELECT * FROM bank_records;

# identifying outliers
SELECT MAX(estimatedsalary) AS max_salary,
       MIN(estimatedsalary) AS min_salary
FROM bank_records;
# 999999.00	11.58  --> both are outliers

# identifying outliers using IQR method -- as there are extreme values
WITH quartile_blocks AS(
	SELECT customerid,
		   estimatedsalary,
           NTILE(4) OVER(ORDER BY estimatedsalary) AS quartile
	FROM bank_records
)
SELECT quartile, 
       MIN(estimatedsalary) AS min_in_quartile,
       MAX(estimatedsalary) AS max_in_quartile
FROM quartile_blocks
GROUP BY quartile ;

SET @Q1 = 50974.57;   # 25th quartile
SET @Q3 = 149402.59;  # 75th quartile

SET @IQR = @Q3 - @Q1;
SELECT @IQR ;
SET @lower_bound = @Q1 - 1.5 * @IQR ; 
SET @upper_bound = @Q3 + 1.5 * @IQR ;

SELECT @lower_bound AS lower_bound,
	   @upper_bound AS upper_bound;
# -96667.460	297044.620  -- negative value as lower bound
# estimatedsalary column data is heavily skewed
# so, estimatedsalary is not going to be used







