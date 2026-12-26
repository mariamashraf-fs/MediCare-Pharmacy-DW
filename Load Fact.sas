/*load fact*/
proc sql;
    create table pharm.fact_pharmacy_transactions as
    select
        monotonic() as transaction_key,

        d.date_key,
        m.medicine_key,
        b.branch_key,
        c.customer_key,
        s.supplier_key,

        st.quantity_sold,
        st.sales_amount,
        st.discount_amount,
        st.cost_amount,
        st.profit_amount

    from pharm.stg_pharmacy_sales_dedup as st

    inner join pharm.dim_date as d
        on st.transaction_date = d.full_date

    inner join pharm.dim_medicine as m
        on st.medicine_code = m.medicine_code

    inner join pharm.dim_branch as b
        on st.branch_code = b.branch_code

    inner join pharm.dim_customer as c
        on st.customer_id = c.customer_id
       and c.is_current = 'Y'

    inner join pharm.dim_supplier as s
        on st.supplier_id = s.supplier_id

    where st.transaction_date is not null;
quit;

proc sql;
    select count(*) as fact_count
    from pharm.fact_pharmacy_transactions;
quit;

proc print data=pharm.fact_pharmacy_transactions(obs=20);
run;

