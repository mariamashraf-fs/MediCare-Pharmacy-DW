/*Step 1*/

/* Simulate Change in Source */

data pharm.stg_pharmacy_sales_dedup;
    set pharm.stg_pharmacy_sales_dedup;

    if customer_id='CUST1021' then customer_city = 'ALEXANDRIA';
run;
/*Step 2  */
/* Close Old Version */

data pharm.dim_customer;
    set pharm.dim_customer;

    if customer_id='CUST1021'
       and is_current='Y'
    then do;
        end_date = today();
        is_current='N';
    end;
run;
/* Step 3 — Insert New Version Preparation */

proc sql;
    create table work.new_customer_version as
    select distinct
        (select max(customer_key) from pharm.dim_customer) + 1 as customer_key,
        s.customer_id,
        s.gender,
        s.customer_city,
        s.loyalty_level,
        s.age_group,
        s.customer_age,
        today() as start_date format=yymmdd10.,
        . as end_date,
        'Y' as is_current
    from pharm.stg_pharmacy_sales_dedup as s
    where s.customer_id = 'CUST1021';
quit;
/*Step 4*/
proc append
    base=pharm.dim_customer
    data=work.new_customer_version
    force;
run;
/*Step 5 */
proc print data=pharm.dim_customer;
    where customer_id='CUST1021';
run;