/* Add SCD Columns */

data pharm.dim_customer;
    set pharm.dim_customer;

    format start_date end_date yymmdd10.;

    start_date = today();
    end_date = .;
    is_current = 'Y';
run;
/*check*/
proc print data=pharm.dim_customer(obs=10);
run;