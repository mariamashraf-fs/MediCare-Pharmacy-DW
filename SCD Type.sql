USE MediCare_Pharmacy;
GO
-- 1. Add SCD Type 2 tracking columns

IF COL_LENGTH('dbo.Dim_Customer', 'Start_Date') IS NULL
BEGIN
    ALTER TABLE dbo.Dim_Customer
    ADD Start_Date DATE NULL;
END
GO

IF COL_LENGTH('dbo.Dim_Customer', 'End_Date') IS NULL
BEGIN
    ALTER TABLE dbo.Dim_Customer
    ADD End_Date DATE NULL;
END
GO

IF COL_LENGTH('dbo.Dim_Customer', 'Is_Current') IS NULL
BEGIN
    ALTER TABLE dbo.Dim_Customer
    ADD Is_Current CHAR(1) NULL;
END
GO
/********************/
-- 2. Initialize existing records as active

UPDATE dbo.Dim_Customer
SET Start_Date = ISNULL(Start_Date, CAST(GETDATE() AS DATE)),
    End_Date = NULL,
    Is_Current = ISNULL(Is_Current, 'Y');
GO
/*3*/
/***********************/
-- 3. Extract latest customer records from staging

IF OBJECT_ID('tempdb..#LatestCustomer', 'U') IS NOT NULL
    DROP TABLE #LatestCustomer;
GO

SELECT
    customer_id,
    gender,
    customer_age,
    age_group,
    customer_city,
    loyalty_level,
    transaction_date
INTO #LatestCustomer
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
/*4*/
/*********************/
-- 4. Expire old records (Set Is_Current = 'N') if data changed

UPDATE d
SET
    d.End_Date = CAST(GETDATE() AS DATE),
    d.Is_Current = 'N'
FROM dbo.Dim_Customer d
INNER JOIN #LatestCustomer s
    ON d.Customer_ID = s.customer_id
WHERE d.Is_Current = 'Y'

  AND (
        ISNULL(d.Gender, '') <> ISNULL(s.gender, '')
     OR ISNULL(d.Customer_Age, -1) <> ISNULL(s.customer_age, -1)
     OR ISNULL(d.Age_Group, '') <> ISNULL(s.age_group, '')
     OR ISNULL(d.Customer_City, '') <> ISNULL(s.customer_city, '')
     OR ISNULL(d.Loyalty_Level, '') <> ISNULL(s.loyalty_level, '')
  );
GO
/*5*/
/***************/
-- 5. Insert new active records

INSERT INTO dbo.Dim_Customer
(
    Customer_Key,
    Customer_ID,
    Gender,
    Customer_Age,
    Age_Group,
    Customer_City,
    Loyalty_Level,
    Start_Date,
    End_Date,
    Is_Current
)
SELECT
    ROW_NUMBER() OVER (ORDER BY s.customer_id)
    + ISNULL((SELECT MAX(Customer_Key) FROM dbo.Dim_Customer), 0) AS Customer_Key,
    s.customer_id,
    s.gender,
    s.customer_age,
    s.age_group,
    s.customer_city,
    s.loyalty_level,
    CAST(GETDATE() AS DATE) AS Start_Date,
    NULL AS End_Date,
    'Y' AS Is_Current
FROM #LatestCustomer s
LEFT JOIN dbo.Dim_Customer d
    ON d.Customer_ID = s.customer_id
   AND d.Is_Current = 'Y'

WHERE d.Customer_ID IS NULL
   OR (
        ISNULL(d.Gender, '') <> ISNULL(s.gender, '')
     OR ISNULL(d.Customer_Age, -1) <> ISNULL(s.customer_age, -1)
     OR ISNULL(d.Age_Group, '') <> ISNULL(s.age_group, '')
     OR ISNULL(d.Customer_City, '') <> ISNULL(s.customer_city, '')
     OR ISNULL(d.Loyalty_Level, '') <> ISNULL(s.loyalty_level, '')
   );
GO
/***************************/
-- 6. Validation: Ensure only one active record per customer

SELECT Customer_ID, COUNT(*) AS current_count
FROM dbo.Dim_Customer
WHERE Is_Current = 'Y'
GROUP BY Customer_ID
HAVING COUNT(*) > 1;



/***********/
SELECT TOP 20 *
FROM dbo.Dim_Customer
ORDER BY Customer_ID, Start_Date;

/**EX1***/


UPDATE dbo.stg_pharmacy_sales_dedup
SET loyalty_level = 'Gold'
WHERE customer_id = 'CUST1006';

SELECT *
FROM dbo.Dim_Customer
WHERE Customer_ID = 'CUST1006'
  AND Is_Current = 'Y';
  /********EX2***********/
  UPDATE dbo.stg_pharmacy_sales_dedup
SET customer_city = 'ALEXANDRIA'
WHERE customer_id = 'CUST1021';

  /********************/
SELECT *
FROM dbo.Dim_Customer
WHERE Customer_ID IN
(
    SELECT Customer_ID
    FROM dbo.Dim_Customer
    GROUP BY Customer_ID
    HAVING COUNT(*) > 1
)
ORDER BY Customer_ID, Start_Date;

