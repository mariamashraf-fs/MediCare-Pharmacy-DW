USE MediCare_Pharmacy;
GO
/***Date***/

INSERT INTO dbo.Dim_Date
(
    Date_Key,
    Full_Date,
    Day,
    Month,
    Quarter,
    Year,
    Weekday
)
SELECT DISTINCT
    CAST(CONVERT(VARCHAR(8), transaction_date, 112) AS INT) AS Date_Key,
    transaction_date AS Full_Date,
    DAY(transaction_date) AS Day,
    MONTH(transaction_date) AS Month,
    DATEPART(QUARTER, transaction_date) AS Quarter,
    YEAR(transaction_date) AS Year,
    DATENAME(WEEKDAY, transaction_date) AS Weekday
FROM dbo.stg_pharmacy_sales_dedup
WHERE transaction_date IS NOT NULL;
GO
/******Medicine********/

INSERT INTO dbo.Dim_Medicine
(
    Medicine_Key,
    Medicine_Code,
    Medicine_Name,
    Brand,
    Category,
    Subcategory,
    Medicine_Type,
    Dosage_Form,
    Unit_Price,
    Unit_Cost,
    Expiry_Date,
    Reorder_Level
)
SELECT
    ROW_NUMBER() OVER (ORDER BY medicine_code) AS Medicine_Key,
    medicine_code AS Medicine_Code,
    medicine_name AS Medicine_Name,
    brand,
    category,
    subcategory,
    medicine_type AS Medicine_Type,
    dosage_form AS Dosage_Form,
    unit_price AS Unit_Price,
    unit_cost AS Unit_Cost,
    expiry_date AS Expiry_Date,
    reorder_level AS Reorder_Level
FROM
(
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY medicine_code
               ORDER BY transaction_date DESC
           ) AS rn
    FROM dbo.stg_pharmacy_sales_dedup
    WHERE medicine_code IS NOT NULL
) t
WHERE rn = 1;
GO
/*******Customer*********/
INSERT INTO dbo.Dim_Customer
(
    Customer_Key,
    Customer_ID,
    Gender,
    Customer_Age,
    Age_Group,
    Customer_City,
    Loyalty_Level
)
SELECT
    ROW_NUMBER() OVER (ORDER BY customer_id) AS Customer_Key,
    customer_id AS Customer_ID,
    gender,
    customer_age AS Customer_Age,
    age_group AS Age_Group,
    customer_city AS Customer_City,
    loyalty_level AS Loyalty_Level
FROM
(
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY customer_id
               ORDER BY transaction_date DESC
           ) AS rn
    FROM dbo.stg_pharmacy_sales_dedup
    WHERE customer_id IS NOT NULL
) t
WHERE rn = 1;
GO

/********Branch************/

INSERT INTO dbo.Dim_Branch
(
    Branch_Key,
    Branch_Code,
    Branch_Name,
    Region,
    Manager_Name,
    Pharmacist_Name
)
SELECT
    ROW_NUMBER() OVER (ORDER BY branch_code) AS Branch_Key,
    branch_code AS Branch_Code,
    branch_name AS Branch_Name,
    region AS Region,
    manager_name AS Manager_Name,
    pharmacist_name AS Pharmacist_Name
FROM
(
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY branch_code
               ORDER BY transaction_date DESC
           ) AS rn
    FROM dbo.stg_pharmacy_sales_dedup
    WHERE branch_code IS NOT NULL
) t
WHERE rn = 1;
GO

/*****Supplier********/

INSERT INTO dbo.Dim_Supplier
(
    Supplier_Key,
    Supplier_ID,
    Supplier_Name,
    Supplier_Type,
    Supplier_City
)
SELECT
    ROW_NUMBER() OVER (ORDER BY supplier_id) AS Supplier_Key,
    supplier_id AS Supplier_ID,
    supplier_name AS Supplier_Name,
    supplier_type AS Supplier_Type,
    supplier_city AS Supplier_City
FROM
(
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY supplier_id
               ORDER BY transaction_date DESC
           ) AS rn
    FROM dbo.stg_pharmacy_sales_dedup
    WHERE supplier_id IS NOT NULL
) t
WHERE rn = 1;
GO


SELECT COUNT(*) AS date_count FROM dbo.Dim_Date;
SELECT COUNT(*) AS medicine_count FROM dbo.Dim_Medicine;
SELECT COUNT(*) AS customer_count FROM dbo.Dim_Customer;
SELECT COUNT(*) AS branch_count FROM dbo.Dim_Branch;
SELECT COUNT(*) AS supplier_count FROM dbo.Dim_Supplier;