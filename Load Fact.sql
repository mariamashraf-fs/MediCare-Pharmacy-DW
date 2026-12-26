USE MediCare_Pharmacy;
GO

INSERT INTO dbo.Fact_Pharmacy_Transactions
(
    Transaction_Key,
    Date_Key,
    Medicine_Key,
    Branch_Key,
    Customer_Key,
    Supplier_Key,
    Quantity_Sold,
    Sales_Amount,
    Discount_Amount,
    Cost_Amount,
    Profit_Amount
)
SELECT
    ROW_NUMBER() OVER (
        ORDER BY st.transaction_date, st.medicine_code
    ) AS Transaction_Key,

    d.Date_Key,
    m.Medicine_Key,
    b.Branch_Key,
    c.Customer_Key,
    s.Supplier_Key,

    st.quantity_sold AS Quantity_Sold,
    st.sales_amount AS Sales_Amount,
    st.discount_amount AS Discount_Amount,
    st.cost_amount AS Cost_Amount,
    st.profit_amount AS Profit_Amount

FROM dbo.stg_pharmacy_sales_dedup st

-- Date
JOIN dbo.Dim_Date d
    ON d.Full_Date = st.transaction_date

-- Medicine
JOIN dbo.Dim_Medicine m
    ON m.Medicine_Code = st.medicine_code

-- Customer (current version only because of SCD Type 2)
JOIN dbo.Dim_Customer c
    ON c.Customer_ID = st.customer_id
   AND c.Is_Current = 'Y'

-- Branch
JOIN dbo.Dim_Branch b
    ON b.Branch_Code = st.branch_code

-- Supplier
JOIN dbo.Dim_Supplier s
    ON s.Supplier_ID = st.supplier_id;
GO

SELECT TOP 20 *
FROM dbo.Fact_Pharmacy_Transactions;

