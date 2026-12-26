
/*1*/
/* Which medicines have the highest sales frequency across branches? */
proc sql outobs=10;
    select
        m.medicine_name,
        count(*) as sales_frequency
    from pharm.fact_pharmacy_transactions as f

    inner join pharm.dim_medicine as m
        on f.medicine_key = m.medicine_key

    group by m.medicine_name
    order by sales_frequency desc;
quit;

/*************************** */
/*2*/
/* Which products generate strong sales but low profit margins? */
proc sql outobs=10;
    select
        m.medicine_name,

        sum(f.sales_amount) as total_sales,
        sum(f.profit_amount) as total_profit,

        calculated total_profit /
        calculated total_sales as profit_margin format=percent8.2

    from pharm.fact_pharmacy_transactions as f

    inner join pharm.dim_medicine as m
        on f.medicine_key = m.medicine_key

    group by m.medicine_name

    order by total_sales desc;
quit;

/**********************/
/*3*/
/* Which branches frequently fall below reorder level? */

proc sql;
    select 
        branch_code,
        branch_name,
        count(*) as Below_Reorder_Count
    from pharm.stg_pharmacy_sales_dedup
    where stock_quantity < reorder_level
    group by branch_code, branch_name
    order by Below_Reorder_Count desc;
quit;


/*******************************************/
/*4*/
/* Which medicines are nearing expiry and may require urgent action? */

proc sql;
    select 
        medicine_code,
        medicine_name,
        branch_code,
        branch_name,
        expiry_date format=yymmdd10.,
        stock_quantity,
        expiry_date - today() as Days_To_Expiry
    from pharm.stg_pharmacy_sales_dedup
    where expiry_date is not null
      and expiry_date >= today()
      and expiry_date <= today() + 30
    order by Days_To_Expiry asc, stock_quantity desc;
quit;


/*****************/
/*5*/
/* How do customer loyalty levels relate to purchasing activity? */

proc sql;
    select 
        c.loyalty_level,
        count(distinct c.customer_id) as Number_Of_Customers,
        count(*) as Number_Of_Transactions,
        sum(f.quantity_sold) as Total_Quantity_Sold,
        sum(f.sales_amount) as Total_Sales,
        sum(f.profit_amount) as Total_Profit
    from pharm.fact_pharmacy_transactions as f
    inner join pharm.dim_customer as c
        on f.customer_key = c.customer_key
    group by c.loyalty_level
    order by Total_Sales desc;
quit;


/**************************************/
/*6*/
/* Which regions show stronger demand for specific medicine categories? */

proc sql;
    select 
        b.region,
        m.category,
        sum(f.quantity_sold) as Total_Quantity_Sold,
        sum(f.sales_amount) as Total_Sales
    from pharm.fact_pharmacy_transactions as f
    inner join pharm.dim_branch as b
        on f.branch_key = b.branch_key
    inner join pharm.dim_medicine as m
        on f.medicine_key = m.medicine_key
    group by b.region, m.category
    order by b.region, Total_Quantity_Sold desc;
quit;


/***********************************/
/*7*/
/* Which suppliers are associated with medicines that sell consistently well? */

proc sql;
    select 
        s.supplier_id,
        s.supplier_name,
        count(distinct m.medicine_code) as Number_Of_Medicines,
        sum(f.quantity_sold) as Total_Quantity_Sold,
        sum(f.sales_amount) as Total_Sales,
        sum(f.profit_amount) as Total_Profit
    from pharm.fact_pharmacy_transactions as f
    inner join pharm.dim_supplier as s
        on f.supplier_key = s.supplier_key
    inner join pharm.dim_medicine as m
        on f.medicine_key = m.medicine_key
    group by s.supplier_id, s.supplier_name
    order by Total_Quantity_Sold desc, Total_Sales desc;
quit;


/**********************************************************/
/*8*/
/* How does branch performance vary over time in terms of revenue, quantity, and margin? */

proc sql;
    select 
        d.year,
        d.month,
        b.branch_code,
        b.branch_name,
        sum(f.sales_amount) as Total_Revenue,
        sum(f.quantity_sold) as Total_Quantity_Sold,
        sum(f.profit_amount) as Total_Profit,
        case 
            when sum(f.sales_amount) = 0 then 0
            else round((sum(f.profit_amount) * 100) / sum(f.sales_amount), 0.01)
        end as Profit_Margin_Percentage
    from pharm.fact_pharmacy_transactions as f
    inner join pharm.dim_date as d
        on f.date_key = d.date_key
    inner join pharm.dim_branch as b
        on f.branch_key = b.branch_key
    group by d.year, d.month, b.branch_code, b.branch_name
    order by d.year, d.month, Total_Revenue desc;
quit;


/***************************/
/*9*/
/* Which medicine categories generate the highest revenue and profit? */

proc sql;
    select 
        m.category,
        sum(f.sales_amount) as Total_Revenue,
        sum(f.profit_amount) as Total_Profit,
        sum(f.quantity_sold) as Total_Quantity_Sold
    from pharm.fact_pharmacy_transactions as f
    inner join pharm.dim_medicine as m
        on f.medicine_key = m.medicine_key
    group by m.category
    order by Total_Revenue desc, Total_Profit desc;
quit;


/**********************/
/*10*/
/* Which customer cities contribute the most to pharmacy sales? */

proc sql;
    select 
        c.customer_city,
        count(distinct c.customer_id) as Number_Of_Customers,
        count(*) as Number_Of_Transactions,
        sum(f.quantity_sold) as Total_Quantity_Sold,
        sum(f.sales_amount) as Total_Sales,
        sum(f.profit_amount) as Total_Profit
    from pharm.fact_pharmacy_transactions as f
    inner join pharm.dim_customer as c
        on f.customer_key = c.customer_key
    group by c.customer_city
    order by Total_Sales desc;
quit;


