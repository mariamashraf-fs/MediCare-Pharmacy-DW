/* Load Dim_Date */

proc sql;
    create table pharm.dim_date as
    select distinct
        input(put(transaction_date, yymmddn8.), 8.) as date_key,
        transaction_date as full_date format=yymmdd10.,
        day(transaction_date) as day,
        month(transaction_date) as month,
        qtr(transaction_date) as quarter,
        year(transaction_date) as year,
        put(transaction_date, downame.) as weekday
    from pharm.stg_pharmacy_sales_dedup
    where transaction_date is not null;
quit;


/* Load Dim_Medicine */
proc sort data=pharm.stg_pharmacy_sales_dedup
          out=work.medicine_latest;
    by medicine_code descending transaction_date;
run;

data pharm.dim_medicine;
    set work.medicine_latest;
    by medicine_code;

    if first.medicine_code;

    medicine_key + 1;

    keep medicine_key medicine_code medicine_name brand category subcategory
         medicine_type dosage_form unit_price unit_cost expiry_date reorder_level;
run;


/* Load Dim_Customer */
proc sort data=pharm.stg_pharmacy_sales_dedup
          out=work.customer_latest;
    by customer_id descending transaction_date;
run;

data pharm.dim_customer;
    set work.customer_latest;
    by customer_id;

    if first.customer_id;

    customer_key + 1;

    keep customer_key customer_id gender customer_age age_group customer_city loyalty_level;
run;


/* Load Dim_Branch */
proc sort data=pharm.stg_pharmacy_sales_dedup
          out=work.branch_latest;
    by branch_code descending transaction_date;
run;

data pharm.dim_branch;
    set work.branch_latest;
    by branch_code;

    if first.branch_code;

    branch_key + 1;

    keep branch_key branch_code branch_name region manager_name pharmacist_name;
run;


/* Load Dim_Supplier */
proc sort data=pharm.stg_pharmacy_sales_dedup
          out=work.supplier_latest;
    by supplier_id descending transaction_date;
run;

data pharm.dim_supplier;
    set work.supplier_latest;
    by supplier_id;

    if first.supplier_id;

    supplier_key + 1;

    keep supplier_key supplier_id supplier_name supplier_type supplier_city;
run;


/* Check Dimension Counts */
proc sql;
    select count(*) as date_count from pharm.dim_date;
    select count(*) as medicine_count from pharm.dim_medicine;
    select count(*) as customer_count from pharm.dim_customer;
    select count(*) as branch_count from pharm.dim_branch;
    select count(*) as supplier_count from pharm.dim_supplier;
quit;