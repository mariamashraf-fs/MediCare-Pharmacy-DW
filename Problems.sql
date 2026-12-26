SELECT DISTINCT customer_age
FROM raw_pharmacy_data
WHERE TRY_CONVERT(INT, customer_age) < 0
   OR TRY_CONVERT(INT, customer_age) > 100;
/***********/
 SELECT DISTINCT discount
FROM raw_pharmacy_data;
/***********/
SELECT DISTINCT branch_code
FROM raw_pharmacy_data;
/***********/
SELECT *
FROM raw_pharmacy_data
WHERE medicine_code IS NULL
   OR branch_code IS NULL
   OR customer_id IS NULL;