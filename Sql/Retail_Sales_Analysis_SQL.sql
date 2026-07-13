SELECT * FROM retail_sales_project.retail_sales_cleaned;


CREATE TABLE retail_sales (
    InvoiceNo VARCHAR(20),
    StockCode VARCHAR(20),
    Description VARCHAR(255),
    Quantity INT,
    InvoiceDate DATETIME,
    UnitPrice DECIMAL(10,2),
    CustomerID DOUBLE,
    Country VARCHAR(100),
    Revenue DECIMAL(12,2),
    Year INT,
    Month INT,
    Month_Name VARCHAR(20),
    Day INT,
    Weekday VARCHAR(20),
    Hour INT
);

LOAD DATA LOCAL INFILE 'C:/Users/ABHISHEK MEENA/Online_Retail_Analytics_Project/Data/cleaned/retail_sales_cleaned.csv'
INTO TABLE retail_sales
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    UnitPrice,
    CustomerID,
    Country,
    Revenue,
    Year,
    Month,
    Month_Name,
    Day,
    Weekday,
    Hour
);

use retail_sales_project;

-- Total Rows
SELECT COUNT(*) AS Total_Rows
FROM retail_sales;

-- Preview Rows
SELECT *
FROM retail_sales
LIMIT 5;      

-- Check Structure
DESCRIBE retail_sales;


/*=========================================================
Retail Sales Analysis using SQL

Objective:
Analyze retail sales data to generate business insights
using SQL queries. The analysis includes KPIs, customer,
product, country, and time-based performance metrics.

Author: Abhishek Meena
=========================================================*/

/*=========================================================
01. Executive KPI Summary
=========================================================*/
-- What is the total revenue generated?

SELECT
    ROUND(SUM(Revenue), 2) AS Total_Revenue
FROM retail_sales;


-- How many unique orders were placed?

SELECT
    COUNT(DISTINCT InvoiceNo) AS Total_Orders
FROM retail_sales;


-- How many unique customers made purchases?

SELECT
    COUNT(DISTINCT CustomerID) AS Total_Customers
FROM retail_sales;


-- How many products were sold?

SELECT
    SUM(Quantity) AS Products_Sold
FROM retail_sales;


-- How many countries generated sales?

SELECT
    COUNT(DISTINCT Country) AS Countries
FROM retail_sales;

/*=========================================================
02. Country Analysis
=========================================================*/

SELECT
    Country,
    ROUND(SUM(Revenue),2) AS Total_Revenue
FROM retail_sales
GROUP BY Country
ORDER BY Total_Revenue DESC
LIMIT 10;
-- Insight:
-- Identify the top 10 revenue-generating countries.
-- This helps understand the most valuable markets.


SELECT
    Country,
    ROUND(SUM(Revenue),2) AS Revenue,
    ROUND(
        SUM(Revenue) * 100 /
        (SELECT SUM(Revenue) FROM retail_sales),
        2
    ) AS Revenue_Percentage
FROM retail_sales
GROUP BY Country
ORDER BY Revenue DESC
LIMIT 10;
-- Insight:
-- Calculate each country's contribution to total revenue.
-- Helps identify market dependency and expansion opportunities.


SELECT
    Country,
    ROUND(
        SUM(Revenue) /
        COUNT(DISTINCT CustomerID),
        2
    ) AS Avg_Revenue_Per_Customer
FROM retail_sales
GROUP BY Country
HAVING COUNT(DISTINCT CustomerID) > 10
ORDER BY Avg_Revenue_Per_Customer DESC;
-- Average Revenue per Customer by Country


/*=========================================================
03. Product Analysis
=========================================================*/
SELECT
    Description,
    SUM(Quantity) AS Total_Quantity
FROM retail_sales
GROUP BY Description
ORDER BY Total_Quantity DESC
LIMIT 10;
-- Insight:
-- Identifies the most demanded products based on quantity sold.


SELECT
    Description,
    ROUND(SUM(Revenue),2) AS Total_Revenue
FROM retail_sales
WHERE Description NOT IN ('DOTCOM POSTAGE','POSTAGE','Manual')
GROUP BY Description
ORDER BY Total_Revenue DESC
LIMIT 10;
-- Insight:
-- Identifies products contributing the highest revenue.

SELECT
    Description,
    ROUND(AVG(UnitPrice),2) AS Avg_UnitPrice
FROM retail_sales
GROUP BY Description
HAVING COUNT(*) >= 20
ORDER BY Avg_UnitPrice DESC
LIMIT 10;
-- Insight:
-- Highlights premium-priced products.


SELECT
    Description,
    SUM(Quantity) AS Total_Quantity,
    ROUND(AVG(UnitPrice),2) AS Avg_UnitPrice
FROM retail_sales
GROUP BY Description
ORDER BY Total_Quantity DESC
LIMIT 10;
-- Insight:
-- Compare product demand with average selling price.
-- Helps determine whether bulk-selling products are lower-priced.


SELECT
    CustomerID,
    SUM(Quantity) AS Total_Quantity,
    ROUND(AVG(UnitPrice),2) AS Avg_UnitPrice,
    ROUND(SUM(Revenue),2) AS Total_Revenue,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders
FROM retail_sales
GROUP BY CustomerID
ORDER BY Total_Quantity DESC
LIMIT 10;
-- Insight:
-- Identifies high-volume customers and compares
-- their purchasing behavior with average prices.


/*=========================================================
04. Time Analysis
=========================================================*/
SELECT
    Year,
    Month,
    Month_Name,
    ROUND(SUM(Revenue),2) AS Total_Revenue
FROM retail_sales
GROUP BY Year, Month, Month_Name
ORDER BY Year, Month;
-- Insight:
-- Analyze monthly sales trends to identify
-- seasonal peaks and low-performing months.


SELECT
    Weekday,
    ROUND(SUM(Revenue),2) AS Total_Revenue
FROM retail_sales
GROUP BY Weekday
ORDER BY Total_Revenue DESC;
-- Insight:
-- Identify the best-performing weekdays
-- for sales and customer activity.

SELECT
    Hour,
    ROUND(SUM(Revenue),2) AS Total_Revenue
FROM retail_sales
GROUP BY Hour
ORDER BY Hour;
-- Insight:
-- Understand customer purchasing patterns
-- throughout the day for better staffing
-- and operational planning.


SELECT
    Year,
    Month,
    Month_Name,
    ROUND(
        SUM(Revenue) / COUNT(DISTINCT InvoiceNo),
        2
    ) AS Avg_Order_Value
FROM retail_sales
GROUP BY Year, Month, Month_Name
ORDER BY Year, Month;
-- Insight:
-- Compare monthly customer spending
-- to identify high-value shopping periods.


-- Business Recommendation:
-- Revenue peaks between 10 AM and 3 PM.
-- Consider allocating additional staff and inventory
-- during these hours to improve customer service,
-- reduce wait times, and maximize sales opportunities.


/*=========================================================
05. Customer Analysis
=========================================================*/
SELECT
    CustomerID,
    ROUND(SUM(Revenue),2) AS Total_Revenue,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    SUM(Quantity) AS Total_Quantity
FROM retail_sales
GROUP BY CustomerID
ORDER BY Total_Revenue DESC
LIMIT 10;
-- Insight:
-- Identify the highest-value customers based on revenue.
-- These customers should be prioritized for retention
-- and loyalty programs.


SELECT
    CustomerID,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    ROUND(SUM(Revenue),2) AS Total_Revenue
FROM retail_sales
GROUP BY CustomerID
ORDER BY Total_Orders DESC
LIMIT 10;
-- Insight:
-- Customers with frequent purchases indicate strong loyalty
-- and recurring business.


SELECT
    CustomerID,
    SUM(Quantity) AS Total_Quantity,
    ROUND(AVG(UnitPrice),2) AS Avg_UnitPrice,
    ROUND(SUM(Revenue),2) AS Total_Revenue
FROM retail_sales
GROUP BY CustomerID
ORDER BY Total_Quantity DESC
LIMIT 10;
-- Insight:
-- High-volume customers may represent wholesale buyers
-- or valuable business accounts.

SELECT
    ROUND(AVG(Customer_Revenue),2) AS Avg_Customer_Spending
FROM (
    SELECT
        CustomerID,
        SUM(Revenue) AS Customer_Revenue
    FROM retail_sales
    GROUP BY CustomerID
) AS customer_summary;
-- Insight:
-- Shows the average lifetime revenue generated per customer.

SELECT
    Country,
    ROUND(
        SUM(Revenue) /
        COUNT(DISTINCT CustomerID),
        2
    ) AS Avg_Revenue_Per_Customer
FROM retail_sales
GROUP BY Country
HAVING COUNT(DISTINCT CustomerID) > 10
ORDER BY Avg_Revenue_Per_Customer DESC;
-- Insight:
-- Countries with higher average customer spending
-- represent premium markets for future growth.


-- Which customers have an average order value above the overall average?
SELECT
    CustomerID,
    ROUND(
        SUM(Revenue) / COUNT(DISTINCT InvoiceNo),
        2
    ) AS Avg_Order_Value
FROM retail_sales
GROUP BY CustomerID
HAVING Avg_Order_Value >
(
    SELECT
        SUM(Revenue) / COUNT(DISTINCT InvoiceNo)
    FROM retail_sales
)
ORDER BY Avg_Order_Value DESC;












































