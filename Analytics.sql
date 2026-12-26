/*1*/
/* Which medicines have the highest sales frequency across branches? */

SELECT 
    m.Medicine_Code,
    m.Medicine_Name,
    COUNT(*) AS Sales_Frequency,
    COUNT(DISTINCT b.Branch_Key) AS Branch_Count,
    SUM(f.Quantity_Sold) AS Total_Quantity_Sold
FROM dbo.Fact_Pharmacy_Transactions f
JOIN dbo.Dim_Medicine m
    ON f.Medicine_Key = m.Medicine_Key
JOIN dbo.Dim_Branch b
    ON f.Branch_Key = b.Branch_Key
GROUP BY 
    m.Medicine_Code,
    m.Medicine_Name
ORDER BY Sales_Frequency DESC, Total_Quantity_Sold DESC;

/****************************/
/*2*/
/* Which products generate strong sales but low profit margins? */

SELECT 
    m.Medicine_Code,
    m.Medicine_Name,
    SUM(f.Sales_Amount) AS Total_Sales,
    SUM(f.Profit_Amount) AS Total_Profit,
    CASE 
        WHEN SUM(f.Sales_Amount) = 0 THEN 0
        ELSE ROUND((SUM(f.Profit_Amount) * 100.0) / SUM(f.Sales_Amount), 2)
    END AS Profit_Margin_Percentage
FROM dbo.Fact_Pharmacy_Transactions f
JOIN dbo.Dim_Medicine m
    ON f.Medicine_Key = m.Medicine_Key
GROUP BY 
    m.Medicine_Code,
    m.Medicine_Name
HAVING SUM(f.Sales_Amount) > 0
ORDER BY Total_Sales DESC, Profit_Margin_Percentage ASC;

/**********************/
/*3*/
/* Which branches frequently fall below reorder level? */

SELECT 
    branch_code,
    branch_name,
    COUNT(*) AS Below_Reorder_Count
FROM dbo.stg_pharmacy_sales_dedup
WHERE stock_quantity < reorder_level
GROUP BY 
    branch_code,
    branch_name
ORDER BY Below_Reorder_Count DESC;
/*******************************************/
/*4*/
/* Which medicines are nearing expiry and may require urgent action? */

SELECT 
    medicine_code,
    medicine_name,
    branch_code,
    branch_name,
    expiry_date,
    stock_quantity,
    DATEDIFF(DAY, GETDATE(), expiry_date) AS Days_To_Expiry
FROM dbo.stg_pharmacy_sales_dedup
WHERE expiry_date IS NOT NULL
  AND expiry_date >= CAST(GETDATE() AS DATE)
  AND expiry_date <= DATEADD(DAY, 30, CAST(GETDATE() AS DATE))
ORDER BY Days_To_Expiry ASC, stock_quantity DESC;
/*****************/
/*5*/
/* How do customer loyalty levels relate to purchasing activity? */

SELECT 
    c.Loyalty_Level,
    COUNT(DISTINCT c.Customer_ID) AS Number_Of_Customers,
    COUNT(*) AS Number_Of_Transactions,
    SUM(f.Quantity_Sold) AS Total_Quantity_Sold,
    SUM(f.Sales_Amount) AS Total_Sales,
    SUM(f.Profit_Amount) AS Total_Profit
FROM dbo.Fact_Pharmacy_Transactions f
JOIN dbo.Dim_Customer c
    ON f.Customer_Key = c.Customer_Key
GROUP BY c.Loyalty_Level
ORDER BY Total_Sales DESC;
/**************************************/
/*6*/
/* Which regions show stronger demand for specific medicine categories? */

SELECT 
    b.Region,
    m.Category,
    SUM(f.Quantity_Sold) AS Total_Quantity_Sold,
    SUM(f.Sales_Amount) AS Total_Sales
FROM dbo.Fact_Pharmacy_Transactions f
JOIN dbo.Dim_Branch b
    ON f.Branch_Key = b.Branch_Key
JOIN dbo.Dim_Medicine m
    ON f.Medicine_Key = m.Medicine_Key
GROUP BY 
    b.Region,
    m.Category
ORDER BY 
    b.Region,
    Total_Quantity_Sold DESC;
	/***********************************/
	/*7*/
	/* Which suppliers are associated with medicines that sell consistently well? */

SELECT 
    s.Supplier_ID,
    s.Supplier_Name,
    COUNT(DISTINCT m.Medicine_Code) AS Number_Of_Medicines,
    SUM(f.Quantity_Sold) AS Total_Quantity_Sold,
    SUM(f.Sales_Amount) AS Total_Sales,
    SUM(f.Profit_Amount) AS Total_Profit
FROM dbo.Fact_Pharmacy_Transactions f
JOIN dbo.Dim_Supplier s
    ON f.Supplier_Key = s.Supplier_Key
JOIN dbo.Dim_Medicine m
    ON f.Medicine_Key = m.Medicine_Key
GROUP BY 
    s.Supplier_ID,
    s.Supplier_Name
ORDER BY Total_Quantity_Sold DESC, Total_Sales DESC;
/**********************************************************/
/*8*/
/* How does branch performance vary over time in terms of revenue, quantity, and margin? */

SELECT 
    d.Year,
    d.Month,
    b.Branch_Code,
    b.Branch_Name,
    SUM(f.Sales_Amount) AS Total_Revenue,
    SUM(f.Quantity_Sold) AS Total_Quantity_Sold,
    SUM(f.Profit_Amount) AS Total_Profit,
    CASE 
        WHEN SUM(f.Sales_Amount) = 0 THEN 0
        ELSE ROUND((SUM(f.Profit_Amount) * 100.0) / SUM(f.Sales_Amount), 2)
    END AS Profit_Margin_Percentage
FROM dbo.Fact_Pharmacy_Transactions f
JOIN dbo.Dim_Date d
    ON f.Date_Key = d.Date_Key
JOIN dbo.Dim_Branch b
    ON f.Branch_Key = b.Branch_Key
GROUP BY 
    d.Year,
    d.Month,
    b.Branch_Code,
    b.Branch_Name
ORDER BY 
    d.Year,
    d.Month,
    Total_Revenue DESC;
	/***************************/
	/*9*/
	/* Which medicine categories generate the highest revenue and profit? */

SELECT 
    m.Category,
    SUM(f.Sales_Amount) AS Total_Revenue,
    SUM(f.Profit_Amount) AS Total_Profit,
    SUM(f.Quantity_Sold) AS Total_Quantity_Sold
FROM dbo.Fact_Pharmacy_Transactions f
JOIN dbo.Dim_Medicine m
    ON f.Medicine_Key = m.Medicine_Key
GROUP BY m.Category
ORDER BY Total_Revenue DESC, Total_Profit DESC;

/**********************/
/*10*/
/* Which customer cities contribute the most to pharmacy sales? */

SELECT 
    c.Customer_City,
    COUNT(DISTINCT c.Customer_ID) AS Number_Of_Customers,
    COUNT(*) AS Number_Of_Transactions,
    SUM(f.Quantity_Sold) AS Total_Quantity_Sold,
    SUM(f.Sales_Amount) AS Total_Sales,
    SUM(f.Profit_Amount) AS Total_Profit
FROM dbo.Fact_Pharmacy_Transactions f
JOIN dbo.Dim_Customer c
    ON f.Customer_Key = c.Customer_Key
GROUP BY c.Customer_City
ORDER BY Total_Sales DESC;