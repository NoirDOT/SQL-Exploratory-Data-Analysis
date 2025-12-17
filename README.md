# KCC Database Exploratory Data Analysis (EDA)

## Overview
This SQL script performs an **Exploratory Data Analysis (EDA)** on the `KCC` database, which contains data related to a cookie business. The analysis explores customer orders, product sales, and key performance metrics to understand sales patterns, customer behavior, and product performance. The script is structured into phases, including database exploration, dimension and date analysis, measures exploration, and performance reporting.

## Database
The `KCC` database contains the following tables:
- **Customers**: Stores customer information (e.g., `CustomerID`, `CustomerName`, `Country`).
- **Product**: Contains product details (e.g., `CookieID`, `CookieName`).
- **Orders**: Records order information (e.g., `OrderID`, `CustomerID`, `OrderTotal`, `OrderDate`).
- **Order_Product**: Links orders to products with quantities (e.g., `OrderID`, `CookieID`, `Quantity`).

![Entity-Relationship Diagram](https://github.com/NoirDOT/SQL-Exploratory-Data-Analysis/blob/61650dff51b3f897086e94d0085c468c3987f6c8/KCC-ERD.png)

## Prerequisites
- A SQL database management system (e.g., SQL Server, MySQL, PostgreSQL) with the `KCC` database loaded.
- Access to `INFORMATION_SCHEMA` for table and column metadata.
- Basic SQL knowledge to understand queries like `SELECT`, `JOIN`, `GROUP BY`, and window functions.

## Analysis Structure

### 1. Database Exploration
- **Purpose**: Identify the tables and their column data types in the `KCC` database.
- **Queries**:
  - `SELECT * FROM INFORMATION_SCHEMA.TABLES`: Lists all tables in the database.
  - `SELECT * FROM INFORMATION_SCHEMA.COLUMNS`: Provides details on column names and data types for each table.

### 2. Dimension Exploration
- **Purpose**: Preview the raw data in the main tables to understand their structure and contents.
- **Queries**:
  - `SELECT * FROM customers`: Displays customer data (e.g., names, countries).
  - `SELECT * FROM product`: Shows product details (e.g., cookie names).
  - `SELECT * FROM orders`: Lists order details (e.g., order IDs, totals, dates).
  - `SELECT * FROM order_product`: Shows quantities of products in each order.

### 3. Date Exploration
- **Purpose**: Analyze the range of order dates to understand the time period covered.
- **Query**:
  - Calculates the earliest (`MIN(orderdate)`) and latest (`MAX(orderdate)`) order dates, and the number of days between them (`DATEDIFF`).

### 4. Measures Exploration
- **Purpose**: Compute key metrics to summarize business performance.
- **Queries**:
  - **Total Sales**: `SUM(OrderTotal)` from the `Orders` table.
  - **Quantity Sold**: `SUM(Quantity)` from the `Order_Product` table.
  - **Products**: Lists all cookie names from the `Product` table.
  - **Total Orders**: Counts distinct `OrderID`s from the `Orders` table.
  - **Customers**: Lists customer names and countries from the `Customers` table.

### 5. Key Performance Metrics (KPIs)
- **Purpose**: Generate a summary report of critical business metrics.
- **Query**:
  - Combines metrics using `UNION ALL`:
    - Total orders (`COUNT(DISTINCT OrderID)`).
    - Total order value (`SUM(OrderTotal)`).
    - Total quantity sold (`SUM(Quantity)`).
    - Total product count (`COUNT(*)` from `Product`).
    - Distinct cookie types (`COUNT(DISTINCT CookieName)`).
    - Total customer count (`COUNT(*)` from `Customers`).
    - Number of countries covered (`COUNT(DISTINCT Country)`).

### 6. Magnitude Analysis
- **Purpose**: Analyze sales and quantities by different dimensions (e.g., country, customer, product).
- **Queries**:
  - **Total Sales by Country**: Joins `Orders` and `Customers` to sum `OrderTotal` by customer and country, sorted by total sales.
  - **Quantity Sold by Country**: Joins `Order_Product`, `Orders`, and `Customers` to sum quantities by country, sorted by quantity.
  - **Quantity Sold by Cookie**: Joins `Order_Product` and `Product` to sum quantities by cookie name, sorted by quantity.
  - **Customers Buying the Most Cookies**: Joins `Customers`, `Orders`, `Order_Product`, and `Product` to sum quantities by customer and cookie, sorted by total quantity.
  - **Average Order Value by Cookie**: Calculates the average `OrderTotal` per cookie type.
  - **Average Quantity Sold by Cookie**: Calculates the average quantity sold per cookie type.
  - **Revenue by Cookie**: Sums `OrderTotal` by cookie name, sorted by total revenue.

### 7. Ranking Analysis
- **Purpose**: Rank products, customers, and countries based on sales and quantities using window functions and `TOP`.
- **Queries**:
  - **Top 6 Products by Revenue**: Uses `TOP 6` to list cookies with the highest total `OrderTotal`.
  - **Worst Performing Products**: Uses `TOP 3` to list cookies with the lowest total `OrderTotal`.
  - **Ranking Sales by Cookie**: Uses `ROW_NUMBER()` to rank cookies by total sales.
  - **Ranking Quantity by Cookie**: Uses `ROW_NUMBER()` to rank cookies by total quantity sold.
  - **Top Customers by Sales**: Uses `ROW_NUMBER()` to rank customers by total order value.
  - **Sales by Country**: Uses `ROW_NUMBER()` to rank countries by total sales.
  - **Quantity Sold by Country**: Uses `ROW_NUMBER()` to rank countries by total quantity sold.

![EDA Results Summary](https://github.com/NoirDOT/SQL-Exploratory-Data-Analysis/blob/61650dff51b3f897086e94d0085c468c3987f6c8/KCC-EDA.png)

## Notes
- The script assumes accurate joins between tables (e.g., `CustomerID`, `OrderID`, `CookieID`). However, there’s a potential issue in the "Total Sales by Country" query where `o.OrderID = c.customerid` should likely be `o.CustomerID = c.CustomerID`.
- The "Quantity Sold by Country" query uses `FULL JOIN`, which may include nulls if data...
