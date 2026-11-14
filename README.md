## RETAIL BANKING & CUSTOMER CHURN ANALYSIS


## Objective
This project deals with a banking dataset taken from Mavens analytics. We are going to identify the main factors that lead to the **customer churn out**. And using those factors, we will be devising data-driven customer retention strategies.

## Tools Used
- *Dataset loading in SQL using* **Python** : 
Imported the datasets from local folder and loaded in MySQL database using python **sqlalchemy**. In this way, there is no need to create table manually in MySQL.

- *Data Transformation using* **MySQL** : 
Cleaned, merged, and prepared the raw data for analysis by handling blanks, removing duplicate rows, and merging 02 tables namely CUSTOMER_INFO & ACCOUNT_INFO into a unified table called BANK_RECORDS.

- *Data analysis and reporting using* **Power BI** : 
Analyzed the customer churn data using various visualizations in Power BI. Created many measures and calculated columns. And finally created an analytical **reporting dashboard**.

![Dashboard](/images/Dashboard.png)

This is the control panel to view all the most important metrics which highlight the customer churn behaviour. It showcases key KPIs like overall churn rate and median account balance of churned customers to give a quick glance of what's happening in this bank.


## Key Insights
1. **Geography** : Germany drives churn at 32.44% more than double the rate seen in France and Spain

2. **Gender** : Female customers churn at 25.07% versus 16.46% for male customers 

3. **Age** : Customers aged 41-50 years represent the highest churn group with 788 customers exited

4. **Credit Score** : Customers with credit scores below 650 account for 1,049 churned customers

5. **Product Usage** : Customers using 3 or more products exhibit dramatically elevated churn rates exceeding 82%

6. **Activity Status** : Inactive customers churn at 26.85% versus active customers. Notably, no inactive customers hold credit cards - a clear cross-selling opportunity for retention.


## Business Recommendations
1. **High-Value Customer Outreach** : Establish proactive outreach campaigns for customers aged 41-60 years maintaining account balances of €100K+. This group represents the highest wealth-at-risk segment. Personalized relationship manager contact and loyalty incentives should be prioritized to prevent migration to competitors.

2. **Improve Multi-Product Bundling** : Investigate root causes behind the 82%+ churn rate for customers holding 3-4 products. Audit product fee structures, identify friction points in multi-product management, and implement UX or pricing design changes. The current bundling model appears to be driving dissatisfaction rather than loyalty.

3. **Credit Card Cross-Sell Campaign** : Target the 3,547 existing inactive customers with personalized re-engagement services. Prioritize credit card offerings for those with credit scores above 650 - converting inactive account holders into engaged.  

4. **Targeted Retention in Germany** : Deploy localized customer retention campaigns in the German market to directly address the 32.44% attrition rate. Given the €118K median balance of churned German customers, even modest retention improvements yield substantial AUM preservation .








