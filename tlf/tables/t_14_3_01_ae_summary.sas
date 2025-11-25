/******************************************************************************
* Program: t_14_3_01_ae_summary.sas
* Purpose: Table 14-3.01 - Adverse Events Summary
* Input:   ADSL, ADAE (Adverse Events Analysis Dataset)
* Output:  RTF table in tlf/outputs/
* Standard: CDISC ADaM v1.3
* Note:    Follows ICH E3 Table 14-3.01 structure
******************************************************************************/

options nonumber nodate nocenter;
ods escapechar='^';

/* Load datasets if not already loaded */
%macro check_adam;
    %if not %sysfunc(exist(adsl)) or not %sysfunc(exist(adae)) %then %do;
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
/* Step 1: Get treatment denominators from ADSL                             */
/*--------------------------------------------------------------------------*/

proc freq data=adsl noprint;
    where saffl = 'Y';
    tables trt01an / out=trt_denom;
run;

data _null_;
    set trt_denom;
    call symputx(cats('denom', trt01an), count);
run;

/*--------------------------------------------------------------------------*/
/* Step 2: Calculate AE summary statistics                                  */
/*--------------------------------------------------------------------------*/

data ae_analysis;
    set adae;
    where saffl = 'Y' and trtemfl = 'Y';  /* Treatment-emergent AEs only */

    /* Flag for each summary category */
    any_ae = 1;
    serious_ae = (aeser = 'Y');
    severe_ae = (aesev = 'SEVERE');
    related_ae = (aerel in ('PROBABLE', 'POSSIBLE'));
    death_ae = (aeout = 'FATAL');
    disc_ae = (aeacn = 'DRUG WITHDRAWN');
run;

/* Count subjects with at least one AE in each category */
proc sql;
    create table ae_counts as
    select
        trtan,
        count(distinct usubjid) as n_any_ae,
        sum(case when serious_ae = 1 then 1 else 0 end) as n_sae_events,
        count(distinct case when serious_ae = 1 then usubjid else '' end) as n_sae_subj,
        sum(case when severe_ae = 1 then 1 else 0 end) as n_severe_events,
        count(distinct case when severe_ae = 1 then usubjid else '' end) as n_severe_subj,
        sum(case when related_ae = 1 then 1 else 0 end) as n_related_events,
        count(distinct case when related_ae = 1 then usubjid else '' end) as n_related_subj,
        sum(case when death_ae = 1 then 1 else 0 end) as n_death_events,
        count(distinct case when death_ae = 1 then usubjid else '' end) as n_death_subj,
        sum(case when disc_ae = 1 then 1 else 0 end) as n_disc_events,
        count(distinct case when disc_ae = 1 then usubjid else '' end) as n_disc_subj
    from ae_analysis
    group by trtan;
quit;

/* Get total subjects with no AEs */
proc sql;
    create table no_ae_counts as
    select
        trt01an as trtan,
        count(*) as n_no_ae
    from adsl
    where saffl = 'Y' and usubjid not in (select distinct usubjid from ae_analysis)
    group by trt01an;
quit;

/* Merge all counts */
proc sql;
    create table all_counts as
    select
        coalesce(a.trtan, b.trtan) as trtan,
        coalesce(a.n_any_ae, 0) as n_any_ae,
        coalesce(b.n_no_ae, 0) as n_no_ae,
        coalesce(a.n_sae_events, 0) as n_sae_events,
        coalesce(a.n_sae_subj, 0) as n_sae_subj,
        coalesce(a.n_severe_events, 0) as n_severe_events,
        coalesce(a.n_severe_subj, 0) as n_severe_subj,
        coalesce(a.n_related_events, 0) as n_related_events,
        coalesce(a.n_related_subj, 0) as n_related_subj,
        coalesce(a.n_death_events, 0) as n_death_events,
        coalesce(a.n_death_subj, 0) as n_death_subj,
        coalesce(a.n_disc_events, 0) as n_disc_events,
        coalesce(a.n_disc_subj, 0) as n_disc_subj
    from ae_counts a
    full join no_ae_counts b
    on a.trtan = b.trtan;
quit;

/*--------------------------------------------------------------------------*/
/* Step 3: Format statistics for display                                    */
/*--------------------------------------------------------------------------*/

data formatted_stats;
    length category $100 col0 col100 col200 $50;
    set all_counts;

    /* Get denominators */
    if trtan = 0 then denom = &denom0;
    else if trtan = 100 then denom = &denom100;
    else if trtan = 200 then denom = &denom200;

    /* Calculate percentages */
    pct_any = (n_any_ae / denom) * 100;
    pct_no = (n_no_ae / denom) * 100;
    pct_sae = (n_sae_subj / denom) * 100;
    pct_severe = (n_severe_subj / denom) * 100;
    pct_related = (n_related_subj / denom) * 100;
    pct_death = (n_death_subj / denom) * 100;
    pct_disc = (n_disc_subj / denom) * 100;

    /* Format output */
    if trtan = 0 then do;
        col0 = catx(' ', put(n_any_ae, 3.0), '(' || put(pct_any, 5.1) || '%)');
    end;
    else if trtan = 100 then do;
        col100 = catx(' ', put(n_any_ae, 3.0), '(' || put(pct_any, 5.1) || '%)');
    end;
    else if trtan = 200 then do;
        col200 = catx(' ', put(n_any_ae, 3.0), '(' || put(pct_any, 5.1) || '%)');
    end;
run;

/* Create summary table */
data summary_table;
    length category $100 col0 col100 col200 $50;

    array cols{3} col0 col100 col200;

    if _n_ = 1 then do;
        set formatted_stats end=eof;

        /* Subjects with at least one AE */
        order = 1;
        category = 'Subjects with at least one AE';
        do i = 1 to 3;
            set formatted_stats point=i;
            if trtan = 0 then col0 = catx(' ', put(n_any_ae, 3.0), '(' || put((n_any_ae/&denom0)*100, 5.1) || '%)');
            else if trtan = 100 then col100 = catx(' ', put(n_any_ae, 3.0), '(' || put((n_any_ae/&denom100)*100, 5.1) || '%)');
            else if trtan = 200 then col200 = catx(' ', put(n_any_ae, 3.0), '(' || put((n_any_ae/&denom200)*100, 5.1) || '%)');
        end;
        output;

        /* Subjects with no AEs */
        order = 2;
        category = 'Subjects with no AEs';
        do i = 1 to 3;
            set formatted_stats point=i;
            if trtan = 0 then col0 = catx(' ', put(n_no_ae, 3.0), '(' || put((n_no_ae/&denom0)*100, 5.1) || '%)');
            else if trtan = 100 then col100 = catx(' ', put(n_no_ae, 3.0), '(' || put((n_no_ae/&denom100)*100, 5.1) || '%)');
            else if trtan = 200 then col200 = catx(' ', put(n_no_ae, 3.0), '(' || put((n_no_ae/&denom200)*100, 5.1) || '%)');
        end;
        output;

        /* Serious AEs */
        order = 3;
        category = 'Serious AEs';
        do i = 1 to 3;
            set formatted_stats point=i;
            if trtan = 0 then col0 = catx(' ', put(n_sae_subj, 3.0), '(' || put((n_sae_subj/&denom0)*100, 5.1) || '%)');
            else if trtan = 100 then col100 = catx(' ', put(n_sae_subj, 3.0), '(' || put((n_sae_subj/&denom100)*100, 5.1) || '%)');
            else if trtan = 200 then col200 = catx(' ', put(n_sae_subj, 3.0), '(' || put((n_sae_subj/&denom200)*100, 5.1) || '%)');
        end;
        output;

        /* Severe AEs */
        order = 4;
        category = 'Severe AEs';
        do i = 1 to 3;
            set formatted_stats point=i;
            if trtan = 0 then col0 = catx(' ', put(n_severe_subj, 3.0), '(' || put((n_severe_subj/&denom0)*100, 5.1) || '%)');
            else if trtan = 100 then col100 = catx(' ', put(n_severe_subj, 3.0), '(' || put((n_severe_subj/&denom100)*100, 5.1) || '%)');
            else if trtan = 200 then col200 = catx(' ', put(n_severe_subj, 3.0), '(' || put((n_severe_subj/&denom200)*100, 5.1) || '%)');
        end;
        output;

        /* Related AEs */
        order = 5;
        category = 'Related AEs';
        do i = 1 to 3;
            set formatted_stats point=i;
            if trtan = 0 then col0 = catx(' ', put(n_related_subj, 3.0), '(' || put((n_related_subj/&denom0)*100, 5.1) || '%)');
            else if trtan = 100 then col100 = catx(' ', put(n_related_subj, 3.0), '(' || put((n_related_subj/&denom100)*100, 5.1) || '%)');
            else if trtan = 200 then col200 = catx(' ', put(n_related_subj, 3.0), '(' || put((n_related_subj/&denom200)*100, 5.1) || '%)');
        end;
        output;

        /* Deaths */
        order = 6;
        category = 'Deaths';
        do i = 1 to 3;
            set formatted_stats point=i;
            if trtan = 0 then col0 = catx(' ', put(n_death_subj, 3.0), '(' || put((n_death_subj/&denom0)*100, 5.1) || '%)');
            else if trtan = 100 then col100 = catx(' ', put(n_death_subj, 3.0), '(' || put((n_death_subj/&denom100)*100, 5.1) || '%)');
            else if trtan = 200 then col200 = catx(' ', put(n_death_subj, 3.0), '(' || put((n_death_subj/&denom200)*100, 5.1) || '%)');
        end;
        output;

        /* Discontinued due to AE */
        order = 7;
        category = 'Discontinued due to AE';
        do i = 1 to 3;
            set formatted_stats point=i;
            if trtan = 0 then col0 = catx(' ', put(n_disc_subj, 3.0), '(' || put((n_disc_subj/&denom0)*100, 5.1) || '%)');
            else if trtan = 100 then col100 = catx(' ', put(n_disc_subj, 3.0), '(' || put((n_disc_subj/&denom100)*100, 5.1) || '%)');
            else if trtan = 200 then col200 = catx(' ', put(n_disc_subj, 3.0), '(' || put((n_disc_subj/&denom200)*100, 5.1) || '%)');
        end;
        output;
    end;

    keep order category col0 col100 col200;
    stop;
run;

/*--------------------------------------------------------------------------*/
/* Step 4: Generate RTF output                                              */
/*--------------------------------------------------------------------------*/

ods rtf file="&outpath/t_14_3_01_ae_summary.rtf" style=journal;

title1 'Table 14-3.01';
title2 'Adverse Events Summary';
title3 'Safety Population';

proc report data=summary_table nowd split='|'
    style(report)=[cellpadding=3 frame=hsides rules=groups]
    style(header)=[background=white font_weight=bold]
    style(column)=[background=white];

    columns category
            ("Placebo|(N=&denom0.)" col0)
            ("Treatment A 100mg|(N=&denom100.)" col100)
            ("Treatment B 200mg|(N=&denom200.)" col200);

    define category / display 'AE Category' style(column)=[cellwidth=3.0in];
    define col0 / display 'n (%)' style(column)=[cellwidth=1.5in just=center];
    define col100 / display 'n (%)' style(column)=[cellwidth=1.5in just=center];
    define col200 / display 'n (%)' style(column)=[cellwidth=1.5in just=center];
run;

footnote1 'Note: Percentages are based on the number of subjects in each treatment group.';
footnote2 'AE = Adverse Event; Related = Possibly or Probably related to study drug';
footnote3 'Program: t_14_3_01_ae_summary.sas | Date: ' "%sysfunc(date(), date9.)";

ods rtf close;

title;
footnote;

%put NOTE: Table 14-3.01 AE Summary created successfully;
%put NOTE: Output file: &outpath/t_14_3_01_ae_summary.rtf;
