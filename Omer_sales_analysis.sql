-- Analysis of Florida sales territory (assigned to Lana Ilana)
-- This script analyzes sales data from the sample_sales database for Florida stores and online sales shipped to Florida.

USE sample_sales;

-- Question 1: What is total revenue overall for sales in the assigned territory, plus the start date and end date that tell you what period the data covers?
-- Analysis area: Overall revenue and date range for Florida territory

-- Question 2: What is the month by month revenue breakdown for the sales territory?
-- Analysis area: Monthly revenue trends for Florida

-- Excel-ready monthly revenue query for Florida territory:
SELECT 
  CONCAT(YEAR(date_val), '-', LPAD(MONTH(date_val), 2, '0')) AS year_month,
  SUM(revenue) AS monthly_revenue
FROM (
  SELECT ss.Transaction_Date AS date_val, ss.Sale_Amount AS revenue
  FROM Store_Sales ss
  JOIN Store_Locations sl ON ss.Store_ID = sl.StoreId
  WHERE sl.State = 'Florida'
  UNION ALL
  SELECT os.Date AS date_val, os.SalesTotal AS revenue
  FROM Online_Sales os
  WHERE os.ShiptoState = 'Florida'
) AS florida_sales
GROUP BY year_month
ORDER BY year_month;

-- Question 3: Provide a comparison of total revenue for the specific sales territory and the region it belongs to.
-- Analysis area: Territory vs region revenue comparison

-- Question 4: What is the number of transactions per month and average transaction size by product category for the sales territory?
-- Analysis area: Transaction analysis by category and month

-- Question 5: Can you provide a ranking of in-store sales performance by each store in the sales territory, or a ranking of online sales performance by state within an online sales territory?
-- Analysis area: Store and online sales performance ranking

-- Question 6: What is your recommendation for where to focus sales attention in the next quarter?
-- Analysis area: Sales focus recommendation (include explanatory comment)
---------------------
-- Question 4: What is total revenue overall for sales in the assigned territory, plus the start date and end date?
---------------------

---------------------
-- FLORIDA TERRITORY ANALYSIS (Assigned to Lana Ilana)
---------------------

-- All Florida territory info in one table:
SELECT 
  (SELECT SUM(ss.Sale_Amount) FROM Store_Sales ss JOIN Store_Locations sl ON ss.Store_ID = sl.StoreId WHERE sl.State = 'FloridaCategories') AS florida_store_sales,
  (SELECT SUM(SalesTotal) FROM Online_Sales WHERE ShiptoState = 'Florida') AS florida_online_sales,
  (SELECT MIN(ss.Transaction_Date) FROM Store_Sales ss JOIN Store_Locations sl ON ss.Store_ID = sl.StoreId WHERE sl.State = 'Florida') AS earliest_store_sale,
  (SELECT MAX(ss.Transaction_Date) FROM Store_Sales ss JOIN Store_Locations sl ON ss.Store_ID = sl.StoreId WHERE sl.State = 'Florida') AS latest_store_sale,
  (SELECT MIN(Date) FROM Online_Sales WHERE ShiptoState = 'Florida') AS earliest_online_sale,
  (SELECT MAX(Date) FROM Online_Sales WHERE ShiptoState = 'Florida') AS latest_online_sale,
  (SELECT SUM(ss.Sale_Amount) FROM Store_Sales ss JOIN Store_Locations sl ON ss.Store_ID = sl.StoreId WHERE sl.State = 'Florida') +
  (SELECT SUM(SalesTotal) FROM Online_Sales WHERE ShiptoState = 'Florida') AS total_revenue,
  (SELECT MIN(date_val) FROM (
    SELECT ss.Transaction_Date AS date_val FROM Store_Sales ss JOIN Store_Locations sl ON ss.Store_ID = sl.StoreId WHERE sl.State = 'Florida'
    UNION ALL
    SELECT Date AS date_val FROM Online_Sales WHERE ShiptoState = 'Florida'
  ) AS florida_dates) AS start_date,
  (SELECT MAX(date_val) FROM (
    SELECT ss.Transaction_Date AS date_val FROM Store_Sales ss JOIN Store_Locations sl ON ss.Store_ID = sl.StoreId WHERE sl.State = 'Florida'
    UNION ALL
    SELECT Date AS date_val FROM Online_Sales WHERE ShiptoState = 'Florida'
  ) AS florida_dates) AS end_date;
  

---------------------
-- Question: What is the month by month revenue breakdown for my sales territory?
---------------------

-- Month by month revenue for Florida territory (store + online combined):
SELECT 
  YEAR(date_val) AS year,
  MONTH(date_val) AS month,
  SUM(revenue) AS monthly_revenue
FROM (
  SELECT Transaction_Date AS date_val, Sale_Amount AS revenue
  FROM Store_Sales ss
  JOIN Store_Locations sl ON ss.Store_ID = sl.StoreId
  WHERE sl.State = 'Florida'
  UNION ALL
  SELECT Date AS date_val, SalesTotal AS revenue
  FROM Online_Sales
  WHERE ShiptoState = 'Florida'
) AS florida_sales
GROUP BY YEAR(date_val), MONTH(date_val)
ORDER BY year, month;

---------------------
-- Question: Provide a comparison of total revenue for my sales territory and the region it belongs to.
---------------------

-- Comparison of Florida territory vs South region total revenue:
SELECT 
  'Florida Territory' AS territory,
  (SELECT SUM(ss.Sale_Amount) FROM Store_Sales ss JOIN Store_Locations sl ON ss.Store_ID = sl.StoreId WHERE sl.State = 'Florida') +
  (SELECT SUM(SalesTotal) FROM Online_Sales WHERE ShiptoState = 'Florida') AS total_revenue
UNION ALL
SELECT 
  'South Region (FL + SC + TX)' AS territory,
  (SELECT SUM(ss.Sale_Amount) FROM Store_Sales ss JOIN Store_Locations sl ON ss.Store_ID = sl.StoreId WHERE sl.State IN ('Florida', 'South Carolina', 'Texas')) +
  (SELECT SUM(SalesTotal) FROM Online_Sales WHERE ShiptoState IN ('Florida', 'South Carolina', 'Texas')) AS total_revenue;


-- What is the number of transactions per month and average transaction size by product category
-- for the sales territory?

-- First, let's get transactions from Florida stores by month and category:
SELECT 
  YEAR(ss.Transaction_Date) AS year,
  MONTH(ss.Transaction_Date) AS month,
  ic.Category,
  COUNT(*) AS num_store_transactions,
  AVG(ss.Sale_Amount) AS avg_store_transaction
FROM Store_Sales ss
JOIN Store_Locations sl ON ss.Store_ID = sl.StoreId
JOIN Products p ON ss.Prod_Num = p.ProdNum
JOIN Inventory_Categories ic ON p.Categoryid = ic.Categoryid
WHERE sl.State = 'Florida'
GROUP BY YEAR(ss.Transaction_Date), MONTH(ss.Transaction_Date), ic.Category
ORDER BY year, month, ic.Category;

-- Second, let's get transactions from Florida online sales by month and category:
SELECT 
  YEAR(os.Date) AS year,
  MONTH(os.Date) AS month,
  ic.Category,
  COUNT(*) AS num_online_transactions,
  AVG(os.SalesTotal) AS avg_online_transaction
FROM Online_Sales os
JOIN Products p ON os.ProdNum = p.ProdNum
JOIN Inventory_Categories ic ON p.Categoryid = ic.Categoryid
WHERE os.ShiptoState = 'Florida'
GROUP BY YEAR(os.Date), MONTH(os.Date), ic.Category
ORDER BY year, month, ic.Category;

-- Ranking of in-store sales performance by each Florida store:
SELECT 
  sl.StoreLocation,
  sl.State,
  COUNT(*) AS num_transactions,
  SUM(ss.Sale_Amount) AS total_store_sales,
  AVG(ss.Sale_Amount) AS avg_store_sale
FROM Store_Sales ss
JOIN Store_Locations sl ON ss.Store_ID = sl.StoreId
WHERE sl.State = 'Florida'
GROUP BY sl.StoreLocation, sl.State
ORDER BY total_store_sales DESC;

-- Ranking of online sales performance by state for Florida online territory:
SELECT 
  os.ShiptoState,
  COUNT(*) AS num_transactions,
  SUM(os.SalesTotal) AS total_online_sales,
  AVG(os.SalesTotal) AS avg_online_sale
FROM Online_Sales os
WHERE os.ShiptoState = 'Florida'
GROUP BY os.ShiptoState
ORDER BY total_online_sales DESC;

-- Recommendation for next quarter:
-- Focus sales attention on the top-performing Florida stores and online customers
-- because they are the best sources of current revenue. If certain stores
-- have much higher total sales, support those stores with promotions, inventory,
-- and local marketing. If online sales to Florida are strong, improve online
-- fulfillment and digital outreach so the territory keeps growing.
-- This recommendation is based on the idea that the strongest channels and
-- locations are usually the best place to invest next.

