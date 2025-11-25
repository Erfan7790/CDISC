/******************************************************************************
* Program: f_14_3_01_ae_over_time.sas
* Purpose: Figure 14-3.01 - Adverse Events Over Time
* Input:   ADAE (Adverse Events Analysis Dataset)
* Output:  RTF figure in tlf/outputs/
* Standard: CDISC ADaM v1.3
* Note:    Line plot showing AE incidence rate over study weeks
******************************************************************************/

options nonumber nodate nocenter;
ods escapechar='^';

/* Load datasets if not already loaded */
%macro check_adam;
    %if not %sysfunc(exist(adae)) %then %do;
        %include "codes/adam_macros.sas";
        %include "data/create_sdtm_dm.sas";
        %include "data/create_sdtm_ae.sas";
        %include "data/create_sdtm_ex.sas";
        %include "codes/adsl.sas";
        %include "codes/adae.sas";
    %end;
%mend;
%check_adam;

/* Define output path */
%let outpath = tlf/outputs;

/*--------------------------------------------------------------------------*/
/* Step 1: Prepare analysis dataset                                         */
/*--------------------------------------------------------------------------*/

data ae_time;
    set adae;
    where saffl = 'Y' and trtemfl = 'Y';

    /* Calculate week of onset */
    if astdy ne . then do;
        week = int(astdy / 7) + 1;
        if week < 1 then week = 1;
        if week > 12 then week = 12;
    end;
run;

/* Count AEs by treatment and week */
proc sql;
    create table ae_counts as
    select
        trtan,
        trt01a,
        week,
        count(distinct usubjid) as n_subjects
    from ae_time
    where week ne .
    group by trtan, trt01a, week;
quit;

/* Get denominators from ADSL */
proc sql;
    create table denoms as
    select
        trt01an as trtan,
        trt01a,
        count(*) as total_n
    from adsl
    where saffl = 'Y'
    group by trt01an, trt01a;
quit;

/* Calculate incidence rates */
proc sql;
    create table ae_rates as
    select
        a.trtan,
        a.trt01a,
        a.week,
        a.n_subjects,
        b.total_n,
        (a.n_subjects / b.total_n) * 100 as incidence_rate
    from ae_counts a
    left join denoms b
    on a.trtan = b.trtan
    order by trtan, week;
quit;

/* Fill in missing weeks with 0 */
data all_weeks;
    do trtan = 0, 100, 200;
        do week = 1 to 12;
            output;
        end;
    end;
run;

proc sql;
    create table ae_rates_complete as
    select
        a.trtan,
        coalesce(b.trt01a,
            case when a.trtan = 0 then 'Placebo'
                 when a.trtan = 100 then 'Treatment A 100mg'
                 when a.trtan = 200 then 'Treatment B 200mg'
            end) as trt01a,
        a.week,
        coalesce(b.incidence_rate, 0) as incidence_rate
    from all_weeks a
    left join ae_rates b
    on a.trtan = b.trtan and a.week = b.week
    order by trtan, week;
quit;

/*--------------------------------------------------------------------------*/
/* Step 2: Generate figure                                                  */
/*--------------------------------------------------------------------------*/

ods graphics on / reset=all width=8in height=5in imagename="f_14_3_01_ae_over_time";
ods rtf file="&outpath/f_14_3_01_ae_over_time.rtf" style=journal;

title1 'Figure 14-3.01';
title2 'Adverse Events Incidence Rate Over Time';
title3 'Safety Population';

proc sgplot data=ae_rates_complete;
    series x=week y=incidence_rate / group=trt01a
        lineattrs=(thickness=2)
        markers markerattrs=(size=8);

    xaxis label='Study Week'
          values=(1 to 12 by 1)
          valueattrs=(size=10pt);

    yaxis label='Incidence Rate (%)'
          min=0
          valueattrs=(size=10pt);

    keylegend / location=inside position=topright
                across=1
                title='Treatment Group';

    footnote1 'Note: Incidence rate is the percentage of subjects experiencing at least one AE during each week.';
    footnote2 'Program: f_14_3_01_ae_over_time.sas | Date: ' "%sysfunc(date(), date9.)";
run;

ods rtf close;
ods graphics off;

title;
footnote;

%put NOTE: Figure 14-3.01 AE Over Time created successfully;
%put NOTE: Output file: &outpath/f_14_3_01_ae_over_time.rtf;
