-------------------------------------------------
-- SELECTING DATABASE
-------------------------------------------------
USE DATABASE KCC

-------------------------------------------------
-- What tables exist in the database and their corresponding datatypes?
-------------------------------------------------
SELECT *
FROM INFORMATION_SCHEMA.TABLES

SELECT *
FROM INFORMATION_SCHEMA.COLUMNS

-------------------------------------------------
-- EXPLORATORY DATA ANALYSIS
-------------------------------------------------
-- phase 2
-- dimension exploration
-------------------------------------------------

Select *
FROM customers

select *
from product

select *
from orders

select *
from order_product

-------------------------------------------------
-- PHASE 3
-- DATE EXPLORATION
-------------------------------------------------

SELECT 
    MIN(orderdate) AS first_order_date,
    MAX(orderdate) AS last_order_date,
    DATEDIFF(day, MIN(orderdate), MAX(orderdate)) AS days_between_orders
FROM orders


-------------------------------------------------
-- PHASE 4 
-- MEASURES EXPLORATION
-------------------------------------------------

-------------------------------------------------
-- Total Sales
-------------------------------------------------

SELECT SUM(OrderTotal)
FROM Orders

-------------------------------------------------
-- Quantity sold
-------------------------------------------------

SELECT SUM(Quantity)
from Order_Product

-------------------------------------------------
-- Products
-------------------------------------------------

SELECT CookieName
FROM Product

-------------------------------------------------
-- Total Orders
-------------------------------------------------

SELECT COUNT(DISTINCT Orderid)
FROM ORDERS

-------------------------------------------------
-- Customers
-------------------------------------------------

select CustomerName, Country
from Customers


-------------------------------------------------
-- GENERATING REPORT THAT SHOWS KEY PERFORMANCE METRICS (KPIs)
-------------------------------------------------

-------------------------------------------------
-- Orders Summary
-------------------------------------------------

SELECT 'Total Orders' AS Summary, COUNT(DISTINCT OrderID) AS Total FROM Orders
UNION ALL
SELECT 'Total Order Value', SUM(OrderTotal) FROM Orders
UNION ALL
SELECT 'Total Quantity Sold', SUM(Quantity) FROM Order_Product
UNION ALL
SELECT 'Product Count' , COUNT(*) FROM Product                          -- Products Summary
UNION ALL
SELECT 'Distinct Cookies', COUNT(DISTINCT CookieName) FROM Product
UNION ALL
SELECT 'Customer Count' , COUNT(*)  FROM Customers                      -- Customers Summary
UNION ALL
SELECT 'Countries Covered', COUNT(DISTINCT Country) FROM Customers



-------------------------------------------------
-- MAGNITUDE ANALYSIS
-------------------------------------------------

-------------------------------------------------
-- Total Sales by Country
-------------------------------------------------

SELECT c.CustomerName,c.Country,SUM(o.OrderTotal) as TotalSales
FROM Orders o
JOIN Customers c
ON o.OrderID = c.customerid
GROUP BY c.CustomerName,c.Country
ORDER BY TotalSales desc


-------------------------------------------------
-- Quantity Sold by Country
-------------------------------------------------

Select 
c.customername,
c.country, 
SUM(t.Quantity) AS Quantity
FROM 
    Order_Product t
JOIN 
    Orders o ON t.OrderID = o.OrderID  -- Link order_product to orders
JOIN 
    Customers c ON o.CustomerID = c.CustomerID  -- Link orders to customers
GROUP BY c.CustomerName,c.Country
ORDER BY Quantity desc



-------------------------------------------------
-- Quantity Sold wrt Cookie Name
-------------------------------------------------

SELECT
    t.CookieId,
    p.CookieName,
SUM(t.Quantity) AS Quantity
FROM 
    Order_Product t
JOIN 
    product p ON t.CookieID = p.CookieID  -- Link order_product to orders
GROUP BY t.CookieId,p.CookieName 
ORDER BY Quantity desc


-------------------------------------------------
-- Customers who bought the most cookies
-------------------------------------------------

SELECT 
c.CustomerName,
CookieName,
SUM(t.Quantity) AS Total_Quantity
FROM Customers c
JOIN Orders o
ON c.CustomerID = o.CustomerID
JOIN Order_Product t
ON o.OrderID = t.OrderID
JOIN Product p
ON t.CookieID = p.CookieID
GROUP BY c.CustomerName, p.CookieName
ORDER BY CustomerNAme,Total_Quantity DESC


-------------------------------------------------
-- AVERAGE ORDER FOR COOKIES
-------------------------------------------------


SELECT 
p.CookieName, 
AVG(t.OrderTotal) AS Avg_Total_Sales
FROM Product p
JOIN Order_Product o
ON p.CookieID = o.CookieID
JOIN Orders t
ON o.OrderID = t.OrderID
GROUP BY p.CookieName
ORDER BY Avg_Total_Sales DESC


-------------------------------------------------
-- Average Quantity Sold
-------------------------------------------------


SELECT 
p.CookieName, 
AVG(o.Quantity) AS Avg_Qty_Sold
FROM Product p
JOIN Order_Product o
ON p.CookieID = o.CookieID
JOIN Orders t
ON o.OrderID = t.OrderID
GROUP BY p.CookieName
ORDER BY Avg_Qty_Sold DESC


-------------------------------------------------
-- Revenue by Cookies
-------------------------------------------------


SELECT 
p.CookieName, 
SUM(t.OrderTotal) as total
FROM Product p
JOIN Order_Product o
ON p.CookieID = o.CookieID
JOIN Orders t
ON o.OrderID = t.OrderID
GROUP BY p.CookieName
ORDER BY Total DESC


-------------------------------------------------
-- RANKING 
-- Utilizing TOP, RANK, DENSE RANK AND ROW NUMBER
-------------------------------------------------



-------------------------------------------------
-- Which products generate the highest revenue?
-------------------------------------------------


SELECT TOP 6
p.CookieName, 
SUM(t.OrderTotal) as total
FROM Product p
JOIN Order_Product o
ON p.CookieID = o.CookieID
JOIN Orders t
ON o.OrderID = t.OrderID
GROUP BY p.CookieName
ORDER BY Total DESC



-------------------------------------------------
-- What are the worst performing products in terms of sales?
-------------------------------------------------



SELECT TOP 3
p.CookieName, 
SUM(t.OrderTotal) as total
FROM Product p
JOIN Order_Product o
ON p.CookieID = o.CookieID
JOIN Orders t
ON o.OrderID = t.OrderID
GROUP BY p.CookieName
ORDER BY Total 





-------------------------------------------------
-- WINDOW FUNCTIONS ARE BEST TO GET RANKING
-------------------------------------------------

-------------------------------------------------
-- Ranking Total Sales made wrt Cookie Name
-------------------------------------------------


SELECT p.CookieName, 
SUM(t.OrderTotal) as total,
ROW_NUMBER() OVER (ORDER BY SUM(t.OrderTotal) DESC) AS rank_orders
FROM Product p
JOIN Order_Product o
ON p.CookieID = o.CookieID
JOIN Orders t
ON o.OrderID = t.OrderID
GROUP BY p.CookieName


-------------------------------------------------
-- ranks wrt qty of cookie sold
-------------------------------------------------


SELECT
    t.CookieId,
    p.CookieName,
SUM(t.Quantity) AS Quantity,
ROW_NUMBER() OVER (ORDER BY SUM(t.Quantity) DESC) AS rank_qty
FROM 
    Order_Product t
JOIN 
    product p ON t.CookieID = p.CookieID  -- Link order_product to orders
GROUP BY t.CookieId,p.CookieName 



-------------------------------------------------
-- Customers who sold the most cookies
-------------------------------------------------


SELECT 
c.CustomerName,
SUM(o.OrderTotal) AS Total_Orders,
ROW_NUMBER() OVER (ORDER BY SUM(o.OrderTotal) DESC) AS rank_cust_total
FROM Customers c
JOIN Orders o
ON c.CustomerID = o.CustomerID
JOIN Order_Product t
ON o.OrderID = t.OrderID
JOIN Product p
ON t.CookieID = p.CookieID
GROUP BY c.CustomerName


-------------------------------------------------
-- Total Sales by Country
-------------------------------------------------


SELECT 
c.Country,
SUM(o.OrderTotal) as TotalSales,
ROW_NUMBER() OVER (ORDER BY SUM(o.OrderTotal) DESC) AS rank_cust_total
FROM Orders o
JOIN Customers c
ON o.OrderID = c.customerid
GROUP BY c.Country


-------------------------------------------------
-- Quantity Sold by country
-------------------------------------------------


Select DISTINCT c.Country,
SUM(t.Quantity) as TotalSales,
ROW_NUMBER() OVER (ORDER BY SUM(t.Quantity) DESC) as Totalqty
FROM Customers c
FULL JOIN Orders o 
ON c.CustomerID = o.CustomerID  -- Link orders to customer
FULL JOIN Order_Product t
ON o.OrderID = t.OrderID  -- Link order_product to orders
GROUP BY c.Country



-------------------------------------------------
