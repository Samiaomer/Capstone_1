-- Analysis of Florida sales territory (assigned to Lana Ilana)
-- This script analyzes sales data from the sample_sales database for Florida stores and online sales shipped to Florida.

USE sample_sales;

-- Question 1: What is total revenue overall for sales in the assigned territory, plus the start date and end date that tell you what period the data covers?
-- Analysis area: Overall revenue and date range for Florida territory

-- Question 2: What is the month by month revenue breakdown for the sales territory?
-- Analysis area: Monthly revenue trends for Florida

-- Question 3: Provide a comparison of total revenue for the specific sales territory and the region it belongs to.
-- Analysis area: Territory vs region revenue comparison

-- Question 4: What is the number of transactions per month and average transaction size by product category for the sales territory?
-- Analysis area: Transaction analysis by category and month

-- Question 5: Can you provide a ranking of in-store sales performance by each store in the sales territory, or a ranking of online sales performance by state within an online sales territory?
-- Analysis area: Store and online sales performance ranking

-- Question 6: What is your recommendation for where to focus sales attention in the next quarter?
-- Analysis area: Sales focus recommendation (include explanatory comment)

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

