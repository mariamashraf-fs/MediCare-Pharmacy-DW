/* Step 1: Create Library */
libname pharm "/export/viya/homes/mariamashrafhassnin_sd2024@fcis.bsu.edu.eg/pharmacy_dw";

/* Step 2: Import Raw Pharmacy Data */
proc import 
    datafile="/export/viya/homes/mariamashrafhassnin_sd2024@fcis.bsu.edu.eg/pharmacy_dw/Final midcare.xlsx"
    out=pharm.raw_pharmacy_data
    dbms=xlsx
    replace;

    sheet="Sheet1";
    getnames=yes;
run;

/* Step 3: Check Columns */
proc contents data=pharm.raw_pharmacy_data;
run;

/* Step 4: Preview Data */
proc print data=pharm.raw_pharmacy_data(obs=20);
run;

/* Step 5: Count Rows */
proc sql;
    select count(*) as raw_count
    from pharm.raw_pharmacy_data;
quit;