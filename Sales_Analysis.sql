-- Drop the table if it already exists to start with a clean slate
DROP TABLE IF EXISTS dbo.Superstore;

-- Step 1: Create a staging table with all columns as NVARCHAR.
-- This is a good practice to avoid conversion errors during the bulk load.
CREATE TABLE dbo.Superstore (
    [Row ID] NVARCHAR(50),
    [Order ID] NVARCHAR(50),
    [Order Date] NVARCHAR(50),
    [Ship Date] NVARCHAR(50),
    [Ship Mode] NVARCHAR(50),
    [Customer ID] NVARCHAR(50),
    [Customer Name] NVARCHAR(100),
    [Segment] NVARCHAR(50),
    [Country] NVARCHAR(50),
    [City] NVARCHAR(100),
    [State] NVARCHAR(100),
    [Postal Code] NVARCHAR(20),
    [Region] NVARCHAR(50),
    [Product ID] NVARCHAR(50),
    [Category] NVARCHAR(50),
    [Sub-Category] NVARCHAR(50),
    [Product Name] NVARCHAR(255),
    [Sales] NVARCHAR(50),
    [Quantity] NVARCHAR(50),
    [Discount] NVARCHAR(50),
    [Profit] NVARCHAR(50)
);

-- Step 2: Bulk insert with an ERRORFILE to handle bad rows.
-- The ERRORFILE option instructs SQL Server to log problematic rows
-- and continue the bulk load process instead of failing.
BULK INSERT dbo.Superstore
FROM 'C:\Temp\superstore_sales.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0d0a',
    CODEPAGE = '65001',
    TABLOCK,
    ERRORFILE = 'C:\Temp\superstore_error.log' -- This is the key change
);

-- Step 3: Clean up numeric fields (remove blanks or bad chars).
-- This step now runs successfully after the bulk load.
-- ISNUMERIC() is used to check for valid numbers before conversion.
UPDATE dbo.Superstore
SET [Quantity] = CASE WHEN ISNUMERIC([Quantity]) = 1 THEN [Quantity] ELSE '0' END,
    [Discount] = CASE WHEN ISNUMERIC([Discount]) = 1 THEN [Discount] ELSE '0' END,
    [Sales]    = CASE WHEN ISNUMERIC([Sales]) = 1 THEN [Sales] ELSE '0' END,
    [Profit]   = CASE WHEN ISNUMERIC([Profit]) = 1 THEN [Profit] ELSE '0' END;

-- Step 4: Convert column types.
-- The data is now clean, so these conversions will succeed.
ALTER TABLE dbo.Superstore ALTER COLUMN [Row ID] INT;
ALTER TABLE dbo.Superstore ALTER COLUMN [Order Date] DATE;
ALTER TABLE dbo.Superstore ALTER COLUMN [Ship Date] DATE;
ALTER TABLE dbo.Superstore ALTER COLUMN [Sales] FLOAT;
ALTER TABLE dbo.Superstore ALTER COLUMN [Quantity] INT;
ALTER TABLE dbo.Superstore ALTER COLUMN [Discount] FLOAT;
ALTER TABLE dbo.Superstore ALTER COLUMN [Profit] FLOAT;

-- Step 5: Verify
SELECT TOP 10 [Order ID], [Order Date], [Sales], [Quantity], [Discount], [Profit]
FROM dbo.Superstore;

                                -- BASIC ANALYSIS
--1. Count the total number of orders.
SELECT COUNT([Order ID]) AS TotalOrders FROM dbo.Superstore;

--2. Calculate the total sales and profit.This query provides a high-level summary of the company's financial performanc
SELECT SUM(Sales) AS TotalSales, SUM(Profit) AS TotalProfit FROM dbo.Superstore;

--3. Find the average profit per order.This helps you understand the average profitability of each transaction.
SELECT AVG(Profit) AS AverageProfit FROM dbo.Superstore;

--4. Identify the top 5 most profitable products.This query can highlight which products are driving the most profit
SELECT TOP 5 [Product Name], SUM(Profit) AS TotalProfit
FROM dbo.Superstore
GROUP BY [Product Name]
ORDER BY TotalProfit DESC;

--5. Calculate total sales by region.This breaks down sales performance geographically
SELECT Region, SUM(Sales) AS TotalSales
FROM dbo.Superstore
GROUP BY Region
ORDER BY TotalSales DESC;

--6. Find the number of orders and average quantity per customer.This query gives you insights into customer buying habits.
SELECT [Customer Name], COUNT([Order ID]) AS NumberOfOrders, AVG(Quantity) AS AverageQuantity
FROM dbo.Superstore
GROUP BY [Customer Name]
ORDER BY NumberOfOrders DESC;

--7. Calculate total sales and profit for each category.This helps you understand which product categories are most successful
SELECT Category, SUM(Sales) AS TotalSales, SUM(Profit) AS TotalProfit
FROM dbo.Superstore
GROUP BY Category
ORDER BY TotalSales DESC;

--1. Time-Based Analysis. 
--Monthly Sales and Profit Trends: This helps you identify seasonality and overall performance trends over time.
SELECT
    YEAR([Order Date]) AS OrderYear,
    MONTH([Order Date]) AS OrderMonth,
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit
FROM dbo.Superstore
GROUP BY
    YEAR([Order Date]),
    MONTH([Order Date])
ORDER BY
    OrderYear,
    OrderMonth;

--2. Geographical Analysis
--Top 10 Cities by Total Sales: This can pinpoint your most important urban markets.
SELECT TOP 10
    City,
    State,
    SUM(Sales) AS TotalSales
FROM dbo.Superstore
GROUP BY
    City,
    State
ORDER BY
    TotalSales DESC;

--3. Customer Segmentation
--Most Valuable Customers (by Total Sales): Find the customers who contribute the most to your revenue.
SELECT TOP 10
    [Customer Name],
    SUM(Sales) AS TotalSales,
    COUNT([Order ID]) AS NumberOfOrders
FROM dbo.Superstore
GROUP BY
    [Customer Name]
ORDER BY
    TotalSales DESC;

--4. Profitability and Discount Analysis. 
--Identify Products with Negative Profit: This is crucial for finding products that are losing money, even if they have high sales.
SELECT
    [Product Name],
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit,
    AVG(Discount) AS AverageDiscount
FROM dbo.Superstore
WHERE Profit < 0
GROUP BY
    [Product Name]
ORDER BY
    TotalProfit ASC;

--5. Product Performance
--Sales and Profit by Sub-Category: A more granular view of your product performance.
SELECT
    [Sub-Category],
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit
FROM dbo.Superstore
GROUP BY
    [Sub-Category]
ORDER BY
    TotalSales DESC;

--6. Shipping Efficiency
--Average Shipping Time by Ship Mode: This helps you assess the efficiency of different shipping methods.
SELECT
    [Ship Mode],
    AVG(DATEDIFF(day, [Order Date], [Ship Date])) AS AverageShippingTimeDays
FROM dbo.Superstore
GROUP BY
    [Ship Mode]
ORDER BY
    AverageShippingTimeDays ASC;

--7. Correlation Analysis
--Relationship between Sales and Quantity: This simple query can show if higher quantities sold generally result in higher sales.
SELECT
    SUM(Sales) AS TotalSales,
    SUM(Quantity) AS TotalQuantity
FROM dbo.Superstore;
