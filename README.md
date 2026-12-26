# MediCare Pharmacy — Data Warehouse Project

An end-to-end Data Warehouse, ETL, and reporting pipeline for **MediCare Pharmacy**, consolidating data across multiple branches and operational sources to support business intelligence, reporting, and decision-making.

## Tech Stack & Implementation
- **Database & Data Warehouse:** SQL Server (Enhanced Star Schema)
- **ETL & Analytics:** SAS Studio
- **Key Features:** Data cleansing, Slowly Changing Dimension (SCD Type 2) history tracking, and 10 analytical reporting queries

## Operational Data Sources
- **Transaction System** — Daily medicine sales per branch
- **Inventory File** — Stock quantities, reorder levels, and expiry dates
- **Customer File** — Customer demographics and loyalty levels
- **Medicine Master File** — Medicine name, brand, category, subcategory, and dosage form
- **Branch Administration File** — Branch names, regions, managers, and pharmacists
- **Supplier File** — Supplier details and supplier type

## Schema Design (Enhanced Star Schema)

### Fact Table
- **`Fact_Pharmacy_Transactions`**
  - **Grain:** One medicine sold per customer, branch, and date
  - **Measures:** `Quantity_Sold`, `Sales_Amount`, `Discount_Amount`, `Cost_Amount`, `Profit_Amount`
  - **Foreign Keys:** `Date_Key`, `Medicine_Key`, `Branch_Key`, `Customer_Key`, `Supplier_Key`

### Dimension Tables
- **`Dim_Date`** — `Date_Key`, `Full_Date`, `Day`, `Month`, `Quarter`, `Year`, `Weekday`
- **`Dim_Medicine`** — `Medicine_Key`, `Medicine_Code`, `Medicine_Name`, `Brand`, `Category`, `Subcategory`, `Medicine_Type`, `Dosage_Form`, `Unit_Price`, `Unit_Cost`, `Expiry_Date`, `Reorder_Level`
- **`Dim_Branch`** — `Branch_Key`, `Branch_Code`, `Branch_Name`, `Region`, `Manager_Name`, `Pharmacist_Name`
- **`Dim_Customer`** — `Customer_Key`, `Customer_ID`, `Gender`, `Customer_Age`, `Age_Group`, `Customer_City`, `Loyalty_Level`
- **`Dim_Supplier`** — `Supplier_Key`, `Supplier_ID`, `Supplier_Name`, `Supplier_Type`, `Supplier_City`

## Analytical Focus Areas
1. **Sales & Demand Analysis** — Fast- vs. slow-moving medicines, regional demand, and high-volume/low-margin products over time (daily, monthly, yearly).
2. **Inventory Risk Monitoring** — Medicines approaching expiry and branches frequently falling below reorder levels.
3. **Customer & Supplier Insights** — Purchasing behavior by loyalty level and supplier contribution to high-demand medicines.
