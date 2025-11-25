/******************************************************************************
* Program: f_14_3_03_vital_signs_trends.sas
* Purpose: Figure 14-3.03 - Vital Signs Trends Over Time
* Input:   ADVS (Vital Signs Analysis Dataset)
* Output:  RTF figure in tlf/outputs/
* Standard: CDISC ADaM v1.3
* Note:    Mean (+/- SE) vital signs over time by treatment
******************************************************************************/

options nonumber nodate nocenter;
ods escapechar='^';

/* Load datasets if not already loaded */
%macro check_adam;
    %if not %sysfunc(exist(advs)) %then %do;
        %include "codes/adam_macros.sas";
        %include "data/create_sdtm_dm.sas";
        %include "data/create_sdtm_vs.sas";
        %include "data/create_sdtm_ex.sas";
        %include "codes/adsl.sas";
        %include "codes/advs.sas";
    %end;
%mend;
%check_adam;

/* Define output path */
%let outpath = tlf/outputs;

/*--------------------------------------------------------------------------*/
/* Step 1: Calculate summary statistics by visit                            */
/*--------------------------------------------------------------------------*/

/* Select key vital signs */
data vs_data;
    set advs;
    where saffl = 'Y' and paramcd in ('SYSBP', 'DIABP', 'PULSE');

    /* Create numeric visit for plotting */
    if avisitn = . then avisitn = 0;
run;

proc sort data=vs_data;
    by paramcd param trtan avisitn;
run;

/* Calculate mean and standard error */
proc means data=vs_data noprint;
    by paramcd param trtan avisitn avisit;
    var aval;
    output out=vs_stats
        n=n mean=mean std=std stderr=stderr;
run;

data vs_stats_plot;
    set vs_stats;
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
ods rtf file="&outpath/f_14_3_03_vital_signs_trends.rtf" style=journal;

title1 'Figure 14-3.03';
title2 'Vital Signs Trends Over Time';
title3 'Safety Population - Mean (+/- SE)';

/* Systolic Blood Pressure */
proc sgplot data=vs_stats_plot(where=(paramcd='SYSBP'));
    title4 'Systolic Blood Pressure (mmHg)';

    series x=avisitn y=mean / group=trt01a
        lineattrs=(thickness=2)
        markers markerattrs=(size=8);

    band x=avisitn lower=lcl upper=ucl / group=trt01a
        transparency=0.7;

    xaxis label='Visit Number'
          values=(0 to 12 by 4)
          valueattrs=(size=10pt);

    yaxis label='Mean Systolic BP (mmHg)'
          valueattrs=(size=10pt);

    keylegend / location=inside position=topright
                across=1
                title='Treatment Group';
run;

/* Diastolic Blood Pressure */
proc sgplot data=vs_stats_plot(where=(paramcd='DIABP'));
    title4 'Diastolic Blood Pressure (mmHg)';

    series x=avisitn y=mean / group=trt01a
        lineattrs=(thickness=2)
        markers markerattrs=(size=8);

    band x=avisitn lower=lcl upper=ucl / group=trt01a
        transparency=0.7;

    xaxis label='Visit Number'
          values=(0 to 12 by 4)
          valueattrs=(size=10pt);

    yaxis label='Mean Diastolic BP (mmHg)'
          valueattrs=(size=10pt);

    keylegend / location=inside position=topright
                across=1
                title='Treatment Group';
run;

/* Pulse */
proc sgplot data=vs_stats_plot(where=(paramcd='PULSE'));
    title4 'Pulse Rate (beats/min)';

    series x=avisitn y=mean / group=trt01a
        lineattrs=(thickness=2)
        markers markerattrs=(size=8);

    band x=avisitn lower=lcl upper=ucl / group=trt01a
        transparency=0.7;

    xaxis label='Visit Number'
          values=(0 to 12 by 4)
          valueattrs=(size=10pt);

    yaxis label='Mean Pulse (beats/min)'
          valueattrs=(size=10pt);

    keylegend / location=inside position=topright
                across=1
                title='Treatment Group';
run;

footnote1 'Note: Error bands represent mean +/- standard error.';
footnote2 'SE = Standard Error; BP = Blood Pressure; Visit 0 = Baseline';
footnote3 'Program: f_14_3_03_vital_signs_trends.sas | Date: ' "%sysfunc(date(), date9.)";

ods rtf close;
ods graphics off;

title;
footnote;

%put NOTE: Figure 14-3.03 Vital Signs Trends created successfully;
%put NOTE: Output file: &outpath/f_14_3_03_vital_signs_trends.rtf;
