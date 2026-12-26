/* Create Library */
libname pharm "/export/viya/homes/mariamashrafhassnin_sd2024@fcis.bsu.edu.eg/pharmacy_dw";

/* Transform: Clean Raw Pharmacy Data */

data pharm.stg_pharmacy_sales_clean;
    set pharm.raw_pharmacy_data;

    length 
        age_group $20
        sales_amount discount_amount cost_amount profit_amount 8
        transaction_date_clean expiry_date_clean 8;

    format transaction_date_clean expiry_date_clean yymmdd10.;

    /* Clean Text */
    transaction_id  = strip(transaction_id);
    customer_id     = upcase(strip(customer_id));
    medicine_code   = upcase(strip(medicine_code));
    branch_code     = upcase(strip(branch_code));
    supplier_id     = upcase(strip(supplier_id));

    if missing(customer_city) or upcase(strip(customer_city)) in ('N/A','NA','NULL') then customer_city='Unknown';
    else customer_city = upcase(strip(customer_city));

    if missing(loyalty_level) or upcase(strip(loyalty_level)) in ('N/A','NA','NULL') then loyalty_level='Unknown';
    else loyalty_level = propcase(strip(loyalty_level));

    if missing(brand) or upcase(strip(brand)) in ('N/A','NA','NULL') then brand='Unknown';
    else brand = propcase(strip(brand));

    if missing(category) or upcase(strip(category)) in ('N/A','NA','NULL') then category='Unknown';
    else category = propcase(strip(category));

    if missing(subcategory) or upcase(strip(subcategory)) in ('N/A','NA','NULL') then subcategory='General';
    else subcategory = propcase(strip(subcategory));

    if missing(medicine_type) or upcase(strip(medicine_type)) in ('N/A','NA','NULL') then medicine_type='Unknown';
    else medicine_type = propcase(strip(medicine_type));

    if missing(dosage_form) or upcase(strip(dosage_form)) in ('N/A','NA','NULL') then dosage_form='Unknown';
    else dosage_form = propcase(strip(dosage_form));

    if missing(region) or upcase(strip(region)) in ('N/A','NA','NULL') then region='Unknown';
    else region = propcase(strip(region));

    if missing(manager_name) or upcase(strip(manager_name)) in ('N/A','NA','NULL') then manager_name='Not Assigned';
    else manager_name = propcase(strip(manager_name));

    if missing(pharmacist_name) or upcase(strip(pharmacist_name)) in ('N/A','NA','NULL') then pharmacist_name='Unknown';
    else pharmacist_name = propcase(strip(pharmacist_name));

    if missing(supplier_name) or upcase(strip(supplier_name)) in ('N/A','NA','NULL') then supplier_name='Unknown';
    else supplier_name = propcase(strip(supplier_name));

    if missing(supplier_type) or upcase(strip(supplier_type)) in ('N/A','NA','NULL') then supplier_type='Unknown';
    else supplier_type = propcase(strip(supplier_type));

    if missing(supplier_city) or upcase(strip(supplier_city)) in ('N/A','NA','NULL') then supplier_city='Unknown';
    else supplier_city = propcase(strip(supplier_city));

    if lowcase(strip(gender)) in ('male','m') then gender='Male';
    else if lowcase(strip(gender)) in ('female','f') then gender='Female';
    else gender='Unknown';

    /* Numeric Conversion */
    customer_age_num = input(strip(customer_age), ?? best.);
    quantity_sold_num = input(strip(quantity_sold), ?? best.);
    unit_price_num = input(strip(unit_price), ?? best.);
    unit_cost_num = input(strip(unit_cost), ?? best.);
    stock_quantity_num = input(strip(stock_quantity), ?? best.);
    reorder_level_num = input(strip(reorder_level), ?? best.);

    discount_clean = compress(strip(discount), '%');
    discount_amount = input(discount_clean, ?? best.);

    if customer_age_num < 0 or customer_age_num > 100 then customer_age_num = .;

    if quantity_sold_num = . or quantity_sold_num <= 0 then quantity_sold_num = 1;
    if unit_price_num = . or unit_price_num < 0 then unit_price_num = 0;
    if unit_cost_num = . or unit_cost_num < 0 then unit_cost_num = 0;
    if discount_amount = . or discount_amount < 0 then discount_amount = 0;
    if stock_quantity_num = . or stock_quantity_num < 0 then stock_quantity_num = 0;
    if reorder_level_num = . or reorder_level_num < 0 then reorder_level_num = 0;

    /* Age Group */
    if customer_age_num = . then age_group='Unknown';
    else if 18 <= customer_age_num <= 24 then age_group='18-24';
    else if 25 <= customer_age_num <= 40 then age_group='25-40';
    else if 41 <= customer_age_num <= 60 then age_group='41-60';
    else if customer_age_num > 60 then age_group='60+';
    else age_group='Unknown';

    /* Date Conversion */
   transaction_date_clean = input(strip(transaction_date), ?? anydtdte32.);
expiry_date_clean = input(strip(expiry_date), ?? anydtdte32.);

    /* Derived Measures */
    sales_amount = quantity_sold_num * unit_price_num;
    cost_amount  = quantity_sold_num * unit_cost_num;
    profit_amount = sales_amount - cost_amount - discount_amount;

    /* Remove invalid medicine_code */
    if missing(medicine_code) or upcase(strip(medicine_code)) in ('N/A','NA','NULL') then delete;

    drop customer_age quantity_sold unit_price unit_cost 
         stock_quantity reorder_level transaction_date expiry_date
         discount_clean discount;

    rename 
        customer_age_num = customer_age
        quantity_sold_num = quantity_sold
        unit_price_num = unit_price
        unit_cost_num = unit_cost
        stock_quantity_num = stock_quantity
        reorder_level_num = reorder_level
        transaction_date_clean = transaction_date
        expiry_date_clean = expiry_date;
run;

/* Check Clean Table */
proc contents data=pharm.stg_pharmacy_sales_clean;
run;

proc print data=pharm.stg_pharmacy_sales_clean(obs=20);
run;

proc sql;
    select count(*) as clean_count
    from pharm.stg_pharmacy_sales_clean;
quit;