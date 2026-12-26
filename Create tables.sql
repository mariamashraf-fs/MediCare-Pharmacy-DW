USE MediCare_Pharmacy;
GO

/* ===================== DIM DATE ===================== */
CREATE TABLE dbo.Dim_Date (
    Date_Key INT PRIMARY KEY,
    Full_Date DATE,
    Day INT,
    Month INT,
    Quarter INT,
    Year INT,
    Weekday VARCHAR(20)
);
GO

/* ===================== DIM MEDICINE ===================== */
CREATE TABLE dbo.Dim_Medicine (
    Medicine_Key INT PRIMARY KEY,
    Medicine_Code VARCHAR(50),
    Medicine_Name VARCHAR(100),
    Brand VARCHAR(50),
    Category VARCHAR(50),
    Subcategory VARCHAR(50),
    Medicine_Type VARCHAR(50),
    Dosage_Form VARCHAR(50),
    Unit_Price DECIMAL(10,2),
    Unit_Cost DECIMAL(10,2),
    Expiry_Date DATE,
    Reorder_Level INT
);
GO

/* ===================== DIM CUSTOMER ===================== */
CREATE TABLE dbo.Dim_Customer (
    Customer_Key INT PRIMARY KEY,
    Customer_ID VARCHAR(50),
    Gender VARCHAR(10),
    Customer_Age INT,
    Age_Group VARCHAR(20),
    Customer_City VARCHAR(50),
    Loyalty_Level VARCHAR(50)
);
GO

/* ===================== DIM BRANCH ===================== */
CREATE TABLE dbo.Dim_Branch (
    Branch_Key INT PRIMARY KEY,
    Branch_Code VARCHAR(50),
    Branch_Name VARCHAR(100),
    Region VARCHAR(50),
    Manager_Name VARCHAR(100),
    Pharmacist_Name VARCHAR(100)
);
GO

/* ===================== DIM SUPPLIER ===================== */
CREATE TABLE dbo.Dim_Supplier (
    Supplier_Key INT PRIMARY KEY,
    Supplier_ID VARCHAR(50),
    Supplier_Name VARCHAR(100),
    Supplier_Type VARCHAR(50),
    Supplier_City VARCHAR(50)
);
GO

/* ===================== FACT PHARMACY TRANSACTIONS ===================== */
CREATE TABLE dbo.Fact_Pharmacy_Transactions (
    Transaction_Key INT PRIMARY KEY,
	/****Forgin Keys***/
    Date_Key INT,
    Medicine_Key INT,
    Branch_Key INT,
    Customer_Key INT,
    Supplier_Key INT,
	/***Measures****/
    Quantity_Sold INT,
    Sales_Amount DECIMAL(12,2),
    Discount_Amount DECIMAL(12,2),
    Cost_Amount DECIMAL(12,2),
    Profit_Amount DECIMAL(12,2),

    FOREIGN KEY (Date_Key) REFERENCES dbo.Dim_Date(Date_Key),
    FOREIGN KEY (Medicine_Key) REFERENCES dbo.Dim_Medicine(Medicine_Key),
    FOREIGN KEY (Branch_Key) REFERENCES dbo.Dim_Branch(Branch_Key),
    FOREIGN KEY (Customer_Key) REFERENCES dbo.Dim_Customer(Customer_Key),
    FOREIGN KEY (Supplier_Key) REFERENCES dbo.Dim_Supplier(Supplier_Key)
);
GO