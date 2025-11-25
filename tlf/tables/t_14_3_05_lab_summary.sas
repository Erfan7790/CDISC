/******************************************************************************
* Program: t_14_3_05_lab_summary.sas
* Purpose: Table 14-3.05 - Laboratory Test Results Summary
* Input:   ADLB (Laboratory Analysis Dataset)
* Output:  RTF table in tlf/outputs/
* Standard: CDISC ADaM v1.3
* Note:    Summary of baseline and change from baseline by parameter
******************************************************************************/

options nonumber nodate nocenter;
ods escapechar='^';

/* Load datasets if not already loaded */
%macro check_adam;
    %if not %sysfunc(exist(adlb)) %then %do;
        %include "codes/adam_macros.sas";
        %include "data/create_sdtm_dm.sas";
        %include "data/create_sdtm_lb.sas";
        %include "data/create_sdtm_ex.sas";
        %include "codes/adsl.sas";
        %include "codes/adlb.sas";
    %end;
%mend;
%check_adam;

/* Define output path */
%let outpath = tlf/outputs;

/*--------------------------------------------------------------------------*/
/* Step 1: Prepare analysis dataset                                         */
/*--------------------------------------------------------------------------*/

data lab_data;
    set adlb;
    where saffl = 'Y' and paramcd in ('HGB', 'WBC', 'PLAT', 'ALT', 'AST', 'CREAT');

    /* Keep only post-baseline visits */
    if avisitn > 0;
run;

/*--------------------------------------------------------------------------*/
/* Step 2: Calculate summary statistics                                     */
/*--------------------------------------------------------------------------*/

/* Baseline values */
proc means data=lab_data noprint;
    where basetype = 'LAST';
    by paramcd param;
    class trtan;
    var base;
    output out=baseline_stats
        n=n mean=mean std=std median=median min=min max=max;
run;

/* Post-baseline values */
proc means data=lab_data noprint;
    by paramcd param;
    class trtan avisitn avisit;
    var aval;
    output out=postbl_stats
        n=n mean=mean std=std median=median min=min max=max;
run;

/* Change from baseline */
proc means data=lab_data noprint;
    by paramcd param;
    class trtan avisitn avisit;
    var chg;
    output out=chg_stats
        n=n mean=mean std=std median=median min=min max=max;
run;

/*--------------------------------------------------------------------------*/
/* Step 3: Format statistics for final table                                */
/*--------------------------------------------------------------------------*/

data baseline_formatted;
    length param $50 visit $30 stat_label $30 stat $100;
    set baseline_stats;
    where trtan ne . and _type_ = 3;

    visit = 'Baseline';

    /* n */
    output_order = 1;
    stat_label = '  n';
    stat = put(n, 3.0);
    output;

    /* Mean (SD) */
    output_order = 2;
    stat_label = '  Mean (SD)';
    stat = catx(' ', put(mean, 8.2), '(' || put(std, 8.3) || ')');
    output;

    /* Median */
    output_order = 3;
    stat_label = '  Median';
    stat = put(median, 8.2);
    output;

    /* Min, Max */
    output_order = 4;
    stat_label = '  Min, Max';
    stat = catx(', ', put(min, 8.2), put(max, 8.2));
    output;

    keep paramcd param visit stat_label trtan stat output_order;
run;

data postbl_formatted;
    length param $50 visit $30 stat_label $30 stat $100;
    set postbl_stats;
    where trtan ne . and avisitn ne . and _type_ = 15;

    visit = avisit;

    /* n */
    output_order = 1;
    stat_label = '  n';
    stat = put(n, 3.0);
    output;

    /* Mean (SD) */
    output_order = 2;
    stat_label = '  Mean (SD)';
    stat = catx(' ', put(mean, 8.2), '(' || put(std, 8.3) || ')');
    output;

    /* Median */
    output_order = 3;
    stat_label = '  Median';
    stat = put(median, 8.2);
    output;

    /* Min, Max */
    output_order = 4;
    stat_label = '  Min, Max';
    stat = catx(', ', put(min, 8.2), put(max, 8.2));
    output;

    keep paramcd param visit stat_label trtan stat output_order avisitn;
run;

data chg_formatted;
    length param $50 visit $30 stat_label $30 stat $100;
    set chg_stats;
    where trtan ne . and avisitn ne . and _type_ = 15;

    visit = cats('Change from Baseline - ', avisit);

    /* n */
    output_order = 1;
    stat_label = '  n';
    stat = put(n, 3.0);
    output;

    /* Mean (SD) */
    output_order = 2;
    stat_label = '  Mean (SD)';
    stat = catx(' ', put(mean, 8.2), '(' || put(std, 8.3) || ')');
    output;

    /* Median */
    output_order = 3;
    stat_label = '  Median';
    stat = put(median, 8.2);
    output;

    /* Min, Max */
    output_order = 4;
    stat_label = '  Min, Max';
    stat = catx(', ', put(min, 8.2), put(max, 8.2));
    output;

    keep paramcd param visit stat_label trtan stat output_order avisitn;
run;

/* Combine all statistics */
data all_stats;
    set baseline_formatted postbl_formatted chg_formatted;

    /* Create visit order */
    if visit = 'Baseline' then visit_order = 1;
    else if index(visit, 'Week 4') then visit_order = 2;
    else if index(visit, 'Week 8') then visit_order = 3;
    else if index(visit, 'Week 12') then visit_order = 4;
    else if index(visit, 'Change') then do;
        if index(visit, 'Week 4') then visit_order = 5;
        else if index(visit, 'Week 8') then visit_order = 6;
        else if index(visit, 'Week 12') then visit_order = 7;
    end;
run;

proc sort data=all_stats;
    by paramcd visit_order output_order trtan;
run;

/* Transpose to wide format */
proc transpose data=all_stats out=stats_wide prefix=col;
    by paramcd param visit visit_order stat_label output_order;
    id trtan;
    var stat;
run;

/*--------------------------------------------------------------------------*/
/* Step 4: Generate RTF output                                              */
/*--------------------------------------------------------------------------*/

ods rtf file="&outpath/t_14_3_05_lab_summary.rtf" style=journal;

title1 'Table 14-3.05';
title2 'Laboratory Test Results - Summary Statistics';
title3 'Safety Population';

proc report data=stats_wide nowd split='|'
    style(report)=[cellpadding=3 frame=hsides rules=groups]
    style(header)=[background=white font_weight=bold]
    style(column)=[background=white];

    columns paramcd param visit stat_label
            ("Placebo" col0)
            ("Treatment A 100mg" col100)
            ("Treatment B 200mg" col200);

    define paramcd / order noprint;
    define param / order 'Laboratory Parameter' style(column)=[cellwidth=2.0in];
    define visit / display 'Visit/Timepoint' style(column)=[cellwidth=2.0in];
    define stat_label / display ' ' style(column)=[cellwidth=1.0in];
    define col0 / display ' ' style(column)=[cellwidth=1.2in just=center];
    define col100 / display ' ' style(column)=[cellwidth=1.2in just=center];
    define col200 / display ' ' style(column)=[cellwidth=1.2in just=center];

    compute before paramcd;
        line ' ';
    endcomp;

    break after paramcd / skip;
run;

footnote1 'Note: Statistics are based on observed values.';
footnote2 'SD = Standard Deviation';
footnote3 'Program: t_14_3_05_lab_summary.sas | Date: ' "%sysfunc(date(), date9.)";

ods rtf close;

title;
footnote;

%put NOTE: Table 14-3.05 Lab Summary created successfully;
%put NOTE: Output file: &outpath/t_14_3_05_lab_summary.rtf;
