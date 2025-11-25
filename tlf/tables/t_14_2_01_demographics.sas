/******************************************************************************
* Program: t_14_2_01_demographics.sas
* Purpose: Table 14-2.01 - Demographics and Baseline Characteristics
* Input:   ADSL (Subject-Level Analysis Dataset)
* Output:  RTF table in tlf/outputs/
* Standard: CDISC ADaM v1.3
* Note:    Follows ICH E3 Table 14-2.01 structure
******************************************************************************/

options nonumber nodate nocenter;
ods escapechar='^';

/* Load ADSL if not already loaded */
%macro check_adsl;
    %if not %sysfunc(exist(adsl)) %then %do;
        %include "codes/adam_macros.sas";
        %include "data/create_sdtm_dm.sas";
        %include "data/create_sdtm_ex.sas";
        %include "codes/adsl.sas";
    %end;
%mend;
%check_adsl;

/* Define output path */
%let outpath = tlf/outputs;

/* Create output directory if it doesn't exist */
%macro create_outdir;
    %if %sysfunc(fileexist(&outpath)) = 0 %then %do;
        data _null_;
            rc = dcreate("&outpath", "tlf");
        run;
    %end;
%mend;
%create_outdir;

/*--------------------------------------------------------------------------*/
/* Step 1: Prepare analysis dataset                                         */
/*--------------------------------------------------------------------------*/

data demo;
    set adsl;
    where saffl = 'Y';  /* Safety population */

    /* Create analysis groupings */
    if trt01an = 0 then trtan = 1;
    else if trt01an = 100 then trtan = 2;
    else if trt01an = 200 then trtan = 3;
    else trtan = 4;

    /* Age categories */
    if age < 65 then agegrp = '1. <65 years';
    else if age >= 65 and age < 75 then agegrp = '2. 65-74 years';
    else agegrp = '3. >=75 years';

    /* BMI categories */
    if bmi ne . then do;
        if bmi < 25 then bmigrp = '1. <25 kg/m2';
        else if bmi >= 25 and bmi < 30 then bmigrp = '2. 25-<30 kg/m2';
        else bmigrp = '3. >=30 kg/m2';
    end;
run;

/*--------------------------------------------------------------------------*/
/* Step 2: Calculate summary statistics                                     */
/*--------------------------------------------------------------------------*/

/* Age - Continuous */
proc means data=demo noprint;
    class trtan;
    var age;
    output out=age_stats
        n=n mean=mean std=std median=median min=min max=max;
run;

/* Age - Categorical */
proc freq data=demo noprint;
    tables trtan*agegrp / out=age_cat;
run;

/* Sex */
proc freq data=demo noprint;
    tables trtan*sex / out=sex_freq;
run;

/* Race */
proc freq data=demo noprint;
    tables trtan*race / out=race_freq;
run;

/* Ethnicity */
proc freq data=demo noprint;
    tables trtan*ethnic / out=ethnic_freq;
run;

/* Weight */
proc means data=demo noprint;
    class trtan;
    var weightbl;
    output out=weight_stats
        n=n mean=mean std=std median=median min=min max=max;
run;

/* Height */
proc means data=demo noprint;
    class trtan;
    var heightbl;
    output out=height_stats
        n=n mean=mean std=std median=median min=min max=max;
run;

/* BMI */
proc means data=demo noprint;
    class trtan;
    var bmi;
    output out=bmi_stats
        n=n mean=mean std=std median=median min=min max=max;
run;

/* BMI Categories */
proc freq data=demo noprint;
    tables trtan*bmigrp / out=bmi_cat;
run;

/*--------------------------------------------------------------------------*/
/* Step 3: Format statistics for display                                    */
/*--------------------------------------------------------------------------*/

/* Get treatment counts */
proc freq data=demo noprint;
    tables trtan / out=trt_n;
run;

data _null_;
    set trt_n;
    call symputx(cats('n_trt', trtan), count);
run;

/* Format age statistics */
data age_formatted;
    length category $50 stat $100;
    set age_stats;
    where trtan ne .;

    category = 'Age (years)';

    /* n */
    output_order = 1;
    stat_type = '  n';
    stat = put(n, 3.0);
    output;

    /* Mean (SD) */
    output_order = 2;
    stat_type = '  Mean (SD)';
    stat = catx(' ', put(mean, 5.1), '(' || put(std, 5.2) || ')');
    output;

    /* Median */
    output_order = 3;
    stat_type = '  Median';
    stat = put(median, 5.1);
    output;

    /* Min, Max */
    output_order = 4;
    stat_type = '  Min, Max';
    stat = catx(', ', put(min, 3.0), put(max, 3.0));
    output;

    keep category stat_type trtan stat output_order;
run;

/* Format categorical variables */
%macro format_categorical(indata=, outdata=, category=, var=, order=);
    proc sql;
        create table &outdata as
        select
            "&category" as category,
            &order as output_order,
            trtan,
            &var as stat_type,
            catx(' ', put(count, 3.0), '(' || put(percent, 5.1) || '%)') as stat
        from &indata
        where trtan ne .;
    quit;
%mend;

%format_categorical(indata=sex_freq, outdata=sex_formatted, category=Sex, var=sex, order=5);
%format_categorical(indata=race_freq, outdata=race_formatted, category=Race, var=race, order=6);
%format_categorical(indata=ethnic_freq, outdata=ethnic_formatted, category=Ethnicity, var=ethnic, order=7);
%format_categorical(indata=age_cat, outdata=age_cat_formatted, category=Age Category, var=agegrp, order=8);
%format_categorical(indata=bmi_cat, outdata=bmi_cat_formatted, category=BMI Category, var=bmigrp, order=12);

/* Format continuous variables */
%macro format_continuous(indata=, outdata=, category=, order=);
    data &outdata;
        length category $50 stat $100;
        set &indata;
        where trtan ne .;

        category = "&category";
        output_order = &order;

        /* n */
        stat_type = '  n';
        stat = put(n, 3.0);
        output;

        /* Mean (SD) */
        stat_type = '  Mean (SD)';
        stat = catx(' ', put(mean, 6.1), '(' || put(std, 6.2) || ')');
        output;

        /* Median */
        stat_type = '  Median';
        stat = put(median, 6.1);
        output;

        /* Min, Max */
        stat_type = '  Min, Max';
        stat = catx(', ', put(min, 6.1), put(max, 6.1));
        output;

        keep category stat_type trtan stat output_order;
    run;
%mend;

%format_continuous(indata=weight_stats, outdata=weight_formatted, category=Weight (kg), order=9);
%format_continuous(indata=height_stats, outdata=height_formatted, category=Height (cm), order=10);
%format_continuous(indata=bmi_stats, outdata=bmi_formatted, category=BMI (kg/m2), order=11);

/*--------------------------------------------------------------------------*/
/* Step 4: Combine all statistics                                           */
/*--------------------------------------------------------------------------*/

data all_stats;
    set age_formatted
        age_cat_formatted
        sex_formatted
        race_formatted
        ethnic_formatted
        weight_formatted
        height_formatted
        bmi_formatted
        bmi_cat_formatted;
run;

proc sort data=all_stats;
    by output_order trtan;
run;

/* Transpose to wide format */
proc transpose data=all_stats out=stats_wide prefix=col;
    by output_order category stat_type;
    id trtan;
    var stat;
run;

/*--------------------------------------------------------------------------*/
/* Step 5: Generate RTF output                                              */
/*--------------------------------------------------------------------------*/

ods rtf file="&outpath/t_14_2_01_demographics.rtf" style=journal;

title1 'Table 14-2.01';
title2 'Demographics and Baseline Characteristics';
title3 'Safety Population';

proc report data=stats_wide nowd split='|'
    style(report)=[cellpadding=3 frame=hsides rules=groups]
    style(header)=[background=white font_weight=bold]
    style(column)=[background=white];

    columns category stat_type
            ("Placebo|(N=&n_trt1.)" col1)
            ("Treatment A 100mg|(N=&n_trt2.)" col2)
            ("Treatment B 200mg|(N=&n_trt3.)" col3);

    define category / display 'Characteristic' style(column)=[cellwidth=2.5in];
    define stat_type / display ' ' style(column)=[cellwidth=1.5in];
    define col1 / display ' ' style(column)=[cellwidth=1.2in just=center];
    define col2 / display ' ' style(column)=[cellwidth=1.2in just=center];
    define col3 / display ' ' style(column)=[cellwidth=1.2in just=center];

    compute before category;
        line ' ';
    endcomp;
run;

footnote1 'Note: Percentages are based on the number of subjects in each treatment group.';
footnote2 'SD = Standard Deviation; BMI = Body Mass Index';
footnote3 'Program: t_14_2_01_demographics.sas | Date: ' "%sysfunc(date(), date9.)";

ods rtf close;

title;
footnote;

proc printto; run;

%put NOTE: Table 14-2.01 Demographics created successfully;
%put NOTE: Output file: &outpath/t_14_2_01_demographics.rtf;
