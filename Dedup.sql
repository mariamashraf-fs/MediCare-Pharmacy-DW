USE MediCare_Pharmacy;
GO

SELECT DISTINCT *
INTO dbo.stg_pharmacy_sales_dedup
FROM dbo.stg_pharmacy_sales_clean;
GO

