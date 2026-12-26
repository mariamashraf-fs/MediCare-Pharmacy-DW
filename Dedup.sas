/* Dedup*/

proc sort data=pharm.stg_pharmacy_sales_clean
          out=pharm.stg_pharmacy_sales_dedup
          noduprecs;
    by _all_;
run;

/* Check */
proc sql;
    select count(*) as clean_count
    from pharm.stg_pharmacy_sales_clean;

    select count(*) as dedup_count
    from pharm.stg_pharmacy_sales_dedup;
quit;

/*check transaction_date is null*/
proc sql;
    select count(*) as total_rows
    from pharm.stg_pharmacy_sales_dedup;

    select count(*) as null_transaction_date
    from pharm.stg_pharmacy_sales_dedup
    where transaction_date is null;
quit;


