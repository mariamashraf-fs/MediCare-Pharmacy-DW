SELECT COUNT(*) AS raw_count FROM dbo.raw_pharmacy_data;
SELECT COUNT(*) AS clean_count FROM dbo.stg_pharmacy_sales_clean;

SELECT TOP 500 * FROM dbo.stg_pharmacy_sales_clean;

SELECT DISTINCT medicine_type, dosage_form, category, subcategory
FROM dbo.stg_pharmacy_sales_clean;