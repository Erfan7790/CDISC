/******************************************************************************
* Program: l_14_3_02_lab_listing.sas
* Purpose: Listing 14-3.02 - Laboratory Values Listing
* Input:   ADLB (Laboratory Analysis Dataset)
* Output:  RTF listing in tlf/outputs/
* Standard: CDISC ADaM v1.3
* Note:    Complete listing of laboratory test results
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
/* Step 1: Prepare listing dataset                                          */
/*--------------------------------------------------------------------------*/

data lab_listing;
    set adlb;
    where saffl = 'Y' and paramcd in ('HGB', 'WBC', 'PLAT', 'ALT', 'AST', 'CREAT');

    /* Format date */
    length adt_fmt $10;
    if adt ne . then adt_fmt = put(adt, yymmdd10.);

    /* Format values */
    length aval_fmt base_fmt chg_fmt $20;
    if aval ne . then aval_fmt = put(aval, 8.2);
    if base ne . then base_fmt = put(base, 8.2);
    if chg ne . and avisitn > 0 then chg_fmt = put(chg, 8.2);

    /* Format reference range indicator */
    length bnrind_fmt anrind_fmt $10;
    if bnrind = 'NORMAL' then bnrind_fmt = 'Normal';
    else if bnrind = 'LOW' then bnrind_fmt = 'Low';
    else if bnrind = 'HIGH' then bnrind_fmt = 'High';

    if anrind = 'NORMAL' then anrind_fmt = 'Normal';
    else if anrind = 'LOW' then anrind_fmt = 'Low';
    else if anrind = 'HIGH' then anrind_fmt = 'High';

    keep usubjid trt01a param paramcd avisit adt_fmt ady
         aval_fmt avalu base_fmt chg_fmt bnrind_fmt anrind_fmt avisitn;
run;

proc sort data=lab_listing;
    by usubjid paramcd avisitn;
run;

/*--------------------------------------------------------------------------*/
/* Step 2: Generate RTF output                                              */
/*--------------------------------------------------------------------------*/

ods rtf file="&outpath/l_14_3_02_lab_listing.rtf" style=journal
        bodytitle startpage=never;

options orientation=landscape;

title1 'Listing 14-3.02';
title2 'Laboratory Values Listing';
title3 'Safety Population';
title4 ' ';

proc report data=lab_listing nowd split='|'
    style(report)=[cellpadding=2 frame=hsides rules=groups fontsize=8pt]
    style(header)=[background=white font_weight=bold fontsize=8pt]
    style(column)=[background=white fontsize=8pt];

    columns usubjid trt01a param avisit adt_fmt ady
            base_fmt bnrind_fmt aval_fmt avalu anrind_fmt chg_fmt;

    define usubjid / display 'Subject|ID' style(column)=[cellwidth=0.8in];
    define trt01a / display 'Treatment' style(column)=[cellwidth=1.0in];
    define param / display 'Laboratory|Parameter' style(column)=[cellwidth=1.5in];
    define avisit / display 'Visit' style(column)=[cellwidth=1.0in];
    define adt_fmt / display 'Assessment|Date' style(column)=[cellwidth=0.8in];
    define ady / display 'Study|Day' style(column)=[cellwidth=0.5in just=right];
    define base_fmt / display 'Baseline|Value' style(column)=[cellwidth=0.7in just=right];
    define bnrind_fmt / display 'Baseline|Range' style(column)=[cellwidth=0.6in];
    define aval_fmt / display 'Result|Value' style(column)=[cellwidth=0.7in just=right];
    define avalu / display 'Unit' style(column)=[cellwidth=0.5in];
    define anrind_fmt / display 'Result|Range' style(column)=[cellwidth=0.6in];
    define chg_fmt / display 'Change|from BL' style(column)=[cellwidth=0.7in just=right];

    compute before usubjid;
        line ' ';
    endcomp;

    compute anrind_fmt;
        if anrind_fmt = 'High' or anrind_fmt = 'Low' then
            call define(_col_, 'style', 'style=[font_weight=bold]');
    endcomp;
run;

footnote1 'Note: Results are sorted by subject, parameter, and visit.';
footnote2 'BL = Baseline; Range = Reference Range Indicator';
footnote3 'Abnormal values (High/Low) are displayed in bold.';
footnote4 'Program: l_14_3_02_lab_listing.sas | Date: ' "%sysfunc(date(), date9.)";

ods rtf close;

options orientation=portrait;

title;
footnote;

%put NOTE: Listing 14-3.02 Lab Listing created successfully;
%put NOTE: Output file: &outpath/l_14_3_02_lab_listing.rtf;
