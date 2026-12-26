USE MediCare_Pharmacy;
GO

IF OBJECT_ID('dbo.stg_pharmacy_sales_clean', 'U') IS NOT NULL
    DROP TABLE dbo.stg_pharmacy_sales_clean;
GO

SELECT
    -- ================= TRANSACTION =================
    NULLIF(LTRIM(RTRIM(transaction_id)), '') AS transaction_id,

    COALESCE(
        TRY_CONVERT(DATE, LTRIM(RTRIM(transaction_date)), 120), -- yyyy-mm-dd
        TRY_CONVERT(DATE, LTRIM(RTRIM(transaction_date)), 111), -- yyyy/mm/dd
        TRY_CONVERT(DATE, LTRIM(RTRIM(transaction_date)), 103), -- dd/mm/yyyy
        TRY_CONVERT(DATE, LTRIM(RTRIM(transaction_date)), 107), -- Mon dd, yyyy
        TRY_CONVERT(DATE, LTRIM(RTRIM(transaction_date)))       -- fallback
    ) AS transaction_date,

    -- ================= CUSTOMER =================
    CASE
        WHEN customer_id IS NULL OR LTRIM(RTRIM(customer_id)) IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null')
            THEN 'UNKNOWN'
        ELSE UPPER(LTRIM(RTRIM(customer_id)))
    END AS customer_id,

    CASE
        WHEN LOWER(LTRIM(RTRIM(gender))) IN ('male', 'm') THEN 'Male'
        WHEN LOWER(LTRIM(RTRIM(gender))) IN ('female', 'f') THEN 'Female'
        ELSE 'Unknown'
    END AS gender,

    CASE
        WHEN TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(customer_age)), '')) IS NULL THEN NULL
        WHEN TRY_CONVERT(INT, LTRIM(RTRIM(customer_age))) < 0 THEN NULL
        WHEN TRY_CONVERT(INT, LTRIM(RTRIM(customer_age))) > 100 THEN NULL
        ELSE TRY_CONVERT(INT, LTRIM(RTRIM(customer_age)))
    END AS customer_age,

    CASE
        WHEN TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(customer_age)), '')) IS NULL THEN 'Unknown'
        WHEN TRY_CONVERT(INT, LTRIM(RTRIM(customer_age))) BETWEEN 18 AND 24 THEN '18-24'
        WHEN TRY_CONVERT(INT, LTRIM(RTRIM(customer_age))) BETWEEN 25 AND 40 THEN '25-40'
        WHEN TRY_CONVERT(INT, LTRIM(RTRIM(customer_age))) BETWEEN 41 AND 60 THEN '41-60'
        WHEN TRY_CONVERT(INT, LTRIM(RTRIM(customer_age))) > 60 THEN '60+'
        ELSE 'Unknown'
    END AS age_group,

    CASE
        WHEN customer_city IS NULL OR LTRIM(RTRIM(customer_city)) IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null')
            THEN 'Unknown'
        ELSE UPPER(LTRIM(RTRIM(customer_city)))
    END AS customer_city,

    CASE
        WHEN loyalty_level IS NULL OR LTRIM(RTRIM(loyalty_level)) IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null')
            THEN 'Unknown'
        ELSE LTRIM(RTRIM(loyalty_level))
    END AS loyalty_level,

    -- ================= MEDICINE =================
    CASE
        WHEN medicine_code IS NULL OR LTRIM(RTRIM(medicine_code)) IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null')
            THEN NULL
        ELSE UPPER(LTRIM(RTRIM(medicine_code)))
    END AS medicine_code,

    CASE
        WHEN medicine_name IS NULL OR LTRIM(RTRIM(medicine_name)) IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null')
            THEN 'Unknown'
        ELSE UPPER(LTRIM(RTRIM(medicine_name)))
    END AS medicine_name,

    CASE
        WHEN brand IS NULL OR LTRIM(RTRIM(brand)) IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null')
            THEN 'Unknown'
        ELSE LTRIM(RTRIM(brand))
    END AS brand,

    CASE
        WHEN category IS NULL OR LTRIM(RTRIM(category)) IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null')
            THEN 'Unknown'
        ELSE LTRIM(RTRIM(category))
    END AS category,

    CASE
        WHEN subcategory IS NULL OR LTRIM(RTRIM(subcategory)) IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null')
            THEN 'General'
        ELSE LTRIM(RTRIM(subcategory))
    END AS subcategory,

    CASE
        WHEN medicine_type IS NULL OR LTRIM(RTRIM(medicine_type)) IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null')
            THEN 'Unknown'
        ELSE LTRIM(RTRIM(medicine_type))
    END AS medicine_type,

    CASE
        WHEN dosage_form IS NULL OR LTRIM(RTRIM(dosage_form)) IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null')
            THEN 'Unknown'
        ELSE LTRIM(RTRIM(dosage_form))
    END AS dosage_form,

    -- ================= BRANCH =================
    CASE
        WHEN branch_code IS NULL OR LTRIM(RTRIM(branch_code)) IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null')
            THEN NULL
        ELSE UPPER(LTRIM(RTRIM(branch_code)))
    END AS branch_code,

    CASE
        WHEN branch_name IS NULL OR LTRIM(RTRIM(branch_name)) IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null')
            THEN 'Unknown'
        ELSE LTRIM(RTRIM(branch_name))
    END AS branch_name,

    CASE
        WHEN region IS NULL OR LTRIM(RTRIM(region)) IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null')
            THEN 'Unknown'
        ELSE LTRIM(RTRIM(region))
    END AS region,

    CASE
        WHEN manager_name IS NULL OR LTRIM(RTRIM(manager_name)) IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null')
            THEN 'Not Assigned'
        ELSE LTRIM(RTRIM(manager_name))
    END AS manager_name,

    CASE
        WHEN pharmacist_name IS NULL OR LTRIM(RTRIM(pharmacist_name)) IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null')
            THEN 'Unknown'
        ELSE LTRIM(RTRIM(pharmacist_name))
    END AS pharmacist_name,

    -- ================= SUPPLIER =================
    CASE
        WHEN supplier_id IS NULL OR LTRIM(RTRIM(supplier_id)) IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null')
            THEN 'UNKNOWN'
        ELSE UPPER(LTRIM(RTRIM(supplier_id)))
    END AS supplier_id,

    CASE
        WHEN supplier_name IS NULL OR LTRIM(RTRIM(supplier_name)) IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null')
            THEN 'Unknown'
        ELSE LTRIM(RTRIM(supplier_name))
    END AS supplier_name,

    CASE
        WHEN supplier_type IS NULL OR LTRIM(RTRIM(supplier_type)) IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null')
            THEN 'Unknown'
        ELSE LTRIM(RTRIM(supplier_type))
    END AS supplier_type,

    CASE
        WHEN supplier_city IS NULL OR LTRIM(RTRIM(supplier_city)) IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null')
            THEN 'Unknown'
        ELSE LTRIM(RTRIM(supplier_city))
    END AS supplier_city,

    -- ================= NUMERIC =================
    CASE
        WHEN TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(quantity_sold)), '')) IS NULL THEN 1
        WHEN TRY_CONVERT(INT, LTRIM(RTRIM(quantity_sold))) <= 0 THEN 1
        ELSE TRY_CONVERT(INT, LTRIM(RTRIM(quantity_sold)))
    END AS quantity_sold,

    CASE
        WHEN TRY_CONVERT(DECIMAL(10,2), NULLIF(LTRIM(RTRIM(unit_price)), '')) IS NULL THEN 0
        WHEN TRY_CONVERT(DECIMAL(10,2), LTRIM(RTRIM(unit_price))) < 0 THEN 0
        ELSE TRY_CONVERT(DECIMAL(10,2), LTRIM(RTRIM(unit_price)))
    END AS unit_price,

    CASE
        WHEN TRY_CONVERT(DECIMAL(10,2), NULLIF(LTRIM(RTRIM(unit_cost)), '')) IS NULL THEN 0
        WHEN TRY_CONVERT(DECIMAL(10,2), LTRIM(RTRIM(unit_cost))) < 0 THEN 0
        ELSE TRY_CONVERT(DECIMAL(10,2), LTRIM(RTRIM(unit_cost)))
    END AS unit_cost,

    CASE
        WHEN discount IS NULL OR LTRIM(RTRIM(discount)) IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null')
            THEN 0
        WHEN TRY_CONVERT(DECIMAL(10,2), REPLACE(LTRIM(RTRIM(discount)), '%', '')) IS NULL
            THEN 0
        WHEN TRY_CONVERT(DECIMAL(10,2), REPLACE(LTRIM(RTRIM(discount)), '%', '')) < 0
            THEN 0
        ELSE TRY_CONVERT(DECIMAL(10,2), REPLACE(LTRIM(RTRIM(discount)), '%', ''))
    END AS discount,

    CASE
        WHEN TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(stock_quantity)), '')) IS NULL THEN 0
        WHEN TRY_CONVERT(INT, LTRIM(RTRIM(stock_quantity))) < 0 THEN 0
        ELSE TRY_CONVERT(INT, LTRIM(RTRIM(stock_quantity)))
    END AS stock_quantity,

    CASE
        WHEN TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(reorder_level)), '')) IS NULL THEN 0
        WHEN TRY_CONVERT(INT, LTRIM(RTRIM(reorder_level))) < 0 THEN 0
        ELSE TRY_CONVERT(INT, LTRIM(RTRIM(reorder_level)))
    END AS reorder_level,

    COALESCE(
        TRY_CONVERT(DATE, LTRIM(RTRIM(expiry_date)), 120),
        TRY_CONVERT(DATE, LTRIM(RTRIM(expiry_date)), 111),
        TRY_CONVERT(DATE, LTRIM(RTRIM(expiry_date)), 103),
        TRY_CONVERT(DATE, LTRIM(RTRIM(expiry_date)), 107),
        TRY_CONVERT(DATE, LTRIM(RTRIM(expiry_date)))
    ) AS expiry_date,

    -- ================= DERIVED =================

	/*sales_amount= quantity_sold *  unit_price*/
    (
        CASE
            WHEN TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(quantity_sold)), '')) IS NULL THEN 1
            WHEN TRY_CONVERT(INT, LTRIM(RTRIM(quantity_sold))) <= 0 THEN 1
            ELSE TRY_CONVERT(INT, LTRIM(RTRIM(quantity_sold)))
        END
        *
        CASE
            WHEN TRY_CONVERT(DECIMAL(10,2), NULLIF(LTRIM(RTRIM(unit_price)), '')) IS NULL THEN 0
            WHEN TRY_CONVERT(DECIMAL(10,2), LTRIM(RTRIM(unit_price))) < 0 THEN 0
            ELSE TRY_CONVERT(DECIMAL(10,2), LTRIM(RTRIM(unit_price)))
        END
    ) AS sales_amount, 



    CASE
        WHEN discount IS NULL OR LTRIM(RTRIM(discount)) IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null')
            THEN 0
        WHEN TRY_CONVERT(DECIMAL(10,2), REPLACE(LTRIM(RTRIM(discount)), '%', '')) IS NULL
            THEN 0
        WHEN TRY_CONVERT(DECIMAL(10,2), REPLACE(LTRIM(RTRIM(discount)), '%', '')) < 0
            THEN 0
        ELSE TRY_CONVERT(DECIMAL(10,2), REPLACE(LTRIM(RTRIM(discount)), '%', ''))
    END AS discount_amount,
	
	/*cost_amount= quantity_sold *  unit_cost*/

    (
        CASE
            WHEN TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(quantity_sold)), '')) IS NULL THEN 1
            WHEN TRY_CONVERT(INT, LTRIM(RTRIM(quantity_sold))) <= 0 THEN 1
            ELSE TRY_CONVERT(INT, LTRIM(RTRIM(quantity_sold)))
        END
        *
        CASE
            WHEN TRY_CONVERT(DECIMAL(10,2), NULLIF(LTRIM(RTRIM(unit_cost)), '')) IS NULL THEN 0
            WHEN TRY_CONVERT(DECIMAL(10,2), LTRIM(RTRIM(unit_cost))) < 0 THEN 0
            ELSE TRY_CONVERT(DECIMAL(10,2), LTRIM(RTRIM(unit_cost)))
        END
    ) AS cost_amount,


	/*Profit Amount = Sales Amount - Cost Amount - Discount Amount*/
    (
        (
            CASE
                WHEN TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(quantity_sold)), '')) IS NULL THEN 1
                WHEN TRY_CONVERT(INT, LTRIM(RTRIM(quantity_sold))) <= 0 THEN 1
                ELSE TRY_CONVERT(INT, LTRIM(RTRIM(quantity_sold)))
            END
            *
            CASE
                WHEN TRY_CONVERT(DECIMAL(10,2), NULLIF(LTRIM(RTRIM(unit_price)), '')) IS NULL THEN 0
                WHEN TRY_CONVERT(DECIMAL(10,2), LTRIM(RTRIM(unit_price))) < 0 THEN 0
                ELSE TRY_CONVERT(DECIMAL(10,2), LTRIM(RTRIM(unit_price)))
            END
        )
        -
        (
            CASE
                WHEN TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(quantity_sold)), '')) IS NULL THEN 1
                WHEN TRY_CONVERT(INT, LTRIM(RTRIM(quantity_sold))) <= 0 THEN 1
                ELSE TRY_CONVERT(INT, LTRIM(RTRIM(quantity_sold)))
            END
            *
            CASE
                WHEN TRY_CONVERT(DECIMAL(10,2), NULLIF(LTRIM(RTRIM(unit_cost)), '')) IS NULL THEN 0
                WHEN TRY_CONVERT(DECIMAL(10,2), LTRIM(RTRIM(unit_cost))) < 0 THEN 0
                ELSE TRY_CONVERT(DECIMAL(10,2), LTRIM(RTRIM(unit_cost)))
            END
        )
        -
        CASE
            WHEN discount IS NULL OR LTRIM(RTRIM(discount)) IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null')
                THEN 0
            WHEN TRY_CONVERT(DECIMAL(10,2), REPLACE(LTRIM(RTRIM(discount)), '%', '')) IS NULL
                THEN 0
            WHEN TRY_CONVERT(DECIMAL(10,2), REPLACE(LTRIM(RTRIM(discount)), '%', '')) < 0
                THEN 0
            ELSE TRY_CONVERT(DECIMAL(10,2), REPLACE(LTRIM(RTRIM(discount)), '%', ''))
        END
    ) AS profit_amount

INTO dbo.stg_pharmacy_sales_clean
FROM dbo.raw_pharmacy_data
WHERE
    medicine_code IS NOT NULL
    AND LTRIM(RTRIM(medicine_code)) NOT IN ('', 'N/A', 'n/a', 'NA', 'na', 'NULL', 'null');
GO