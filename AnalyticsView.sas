libname pharm "/export/viya/homes/mariamashrafhassnin_sd2024@fcis.bsu.edu.eg/pharmacy_dw";

/* Create Final Analytics View */

proc sql;

create table pharm.analytics_view as

select
    f.transaction_key,
    
    d.full_date,
    d.year,
    d.month,

    m.medicine_name,
    m.category,

    b.branch_name,
    b.region,

    c.customer_city,
    c.loyalty_level,

    s.supplier_name,

    f.quantity_sold,
    f.sales_amount,
    f.profit_amount

from pharm.fact_pharmacy_transactions f

left join pharm.dim_date d
    on f.date_key = d.date_key

left join pharm.dim_medicine m
    on f.medicine_key = m.medicine_key

left join pharm.dim_branch b
    on f.branch_key = b.branch_key

left join pharm.dim_customer c
    on f.customer_key = c.customer_key

left join pharm.dim_supplier s
    on f.supplier_key = s.supplier_key
;

quit;

