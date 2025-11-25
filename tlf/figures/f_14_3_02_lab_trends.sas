/******************************************************************************
* Program: f_14_3_02_lab_trends.sas
* Purpose: Figure 14-3.02 - Laboratory Parameter Trends Over Time
* Input:   ADLB (Laboratory Analysis Dataset)
* Output:  RTF figure in tlf/outputs/
* Standard: CDISC ADaM v1.3
* Note:    Mean (+/- SE) laboratory values over time by treatment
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
/* Step 1: Calculate summary statistics by visit                            */
/*--------------------------------------------------------------------------*/

/* Select key lab parameters */
data lab_data;
    set adlb;
    where saffl = 'Y' and paramcd in ('HGB', 'ALT', 'CREAT');

    /* Create numeric visit for plotting */
    if avisitn = . then avisitn = 0;
run;

proc sort data=lab_data;
    by paramcd param trtan avisitn;
run;

/* Calculate mean and standard error */
proc means data=lab_data noprint;
    by paramcd param trtan avisitn avisit;
    var aval;
    output out=lab_stats
        n=n mean=mean std=std stderr=stderr;
run;

data lab_stats_plot;
    set lab_stats;
    where avisitn ne .;

    /* Calculate confidence limits */
    lcl = mean - stderr;
    ucl = mean + stderr;

    /* Format treatment */
    length trt01a $30;
    if trtan = 0 then trt01a = 'Placebo';
    else if trtan = 100 then trt01a = 'Treatment A 100mg';
    else if trtan = 200 then trt01a = 'Treatment B 200mg';
run;

/*--------------------------------------------------------------------------*/
/* Step 2: Create individual plots for each parameter                       */
/*--------------------------------------------------------------------------*/

ods graphics on / reset=all width=8in height=5in;
ods rtf file="&outpath/f_14_3_02_lab_trends.rtf" style=journal;

title1 'Figure 14-3.02';
title2 'Laboratory Parameter Trends Over Time';
title3 'Safety Population - Mean (+/- SE)';

/* Hemoglobin */
proc sgplot data=lab_stats_plot(where=(paramcd='HGB'));
    title4 'Hemoglobin (g/dL)';

    series x=avisitn y=mean / group=trt01a
        lineattrs=(thickness=2)
        markers markerattrs=(size=8);

    band x=avisitn lower=lcl upper=ucl / group=trt01a
        transparency=0.7;

    xaxis label='Visit Number'
          values=(0 to 12 by 4)
          valueattrs=(size=10pt);

    yaxis label='Mean Hemoglobin (g/dL)'
          valueattrs=(size=10pt);

    keylegend / location=inside position=topright
                across=1
                title='Treatment Group';
run;

/* ALT */
proc sgplot data=lab_stats_plot(where=(paramcd='ALT'));
    title4 'Alanine Aminotransferase (U/L)';

    series x=avisitn y=mean / group=trt01a
        lineattrs=(thickness=2)
        markers markerattrs=(size=8);

    band x=avisitn lower=lcl upper=ucl / group=trt01a
        transparency=0.7;

    xaxis label='Visit Number'
          values=(0 to 12 by 4)
          valueattrs=(size=10pt);

    yaxis label='Mean ALT (U/L)'
          valueattrs=(size=10pt);

    keylegend / location=inside position=topright
                across=1
                title='Treatment Group';
run;

/* Creatinine */
proc sgplot data=lab_stats_plot(where=(paramcd='CREAT'));
    title4 'Creatinine (mg/dL)';

    series x=avisitn y=mean / group=trt01a
        lineattrs=(thickness=2)
        markers markerattrs=(size=8);

    band x=avisitn lower=lcl upper=ucl / group=trt01a
        transparency=0.7;

    xaxis label='Visit Number'
          values=(0 to 12 by 4)
          valueattrs=(size=10pt);

    yaxis label='Mean Creatinine (mg/dL)'
          valueattrs=(size=10pt);

    keylegend / location=inside position=topright
                across=1
                title='Treatment Group';
run;

footnote1 'Note: Error bands represent mean +/- standard error.';
footnote2 'SE = Standard Error; Visit 0 = Baseline';
footnote3 'Program: f_14_3_02_lab_trends.sas | Date: ' "%sysfunc(date(), date9.)";

ods rtf close;
ods graphics off;

title;
footnote;

%put NOTE: Figure 14-3.02 Lab Trends created successfully;
%put NOTE: Output file: &outpath/f_14_3_02_lab_trends.rtf;
