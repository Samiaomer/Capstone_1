-- List all transactions on January 15, 2024, sorted by sale amount from highest to lowest
SELECT 
  'Store' AS source,
  ss.Transaction_Date AS sale_date,
  ss.Store_ID AS store_id,
  ss.Prod_Num AS product,
  ss.Sale_Amount AS sale_amount,
  sl.StoreLocation AS location
FROM Store_Sales ss
JOIN Store_Locations sl ON ss.Store_ID = sl.StoreId
WHERE ss.Transaction_Date = '2024-01-15'
UNION ALL
SELECT 
  'Online' AS source,
  os.Date AS sale_date,
  NULL AS store_id,
  os.ProdNum AS product,
  os.SalesTotal AS sale_amount,
  os.ShiptoState AS location
FROM Online_Sales os
WHERE os.Date = '2024-01-15'
ORDER BY sale_amount DESC;

-- Transactions with a sale amount greater than $500:
SELECT 
  Transaction_Date,
  Store_ID,
  Prod_Num,
  Sale_Amount
FROM Store_Sales
WHERE Sale_Amount > 500
ORDER BY Sale_Amount DESC;

-- Find products whose product number begins with 105250 and show their category:
SELECT 
  p.ProdNum,
  p.Product,
  p.Categoryid,
  ic.Category
FROM Products p
JOIN Inventory_Categories ic ON p.Categoryid = ic.Categoryid
WHERE p.ProdNum LIKE '105250%'
ORDER BY p.ProdNum;

