/******************************************************************************
* Program: l_14_3_01_ae_listing.sas
* Purpose: Listing 14-3.01 - Adverse Events Listing
* Input:   ADAE (Adverse Events Analysis Dataset)
* Output:  RTF listing in tlf/outputs/
* Standard: CDISC ADaM v1.3
* Note:    Complete listing of all adverse events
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
/* Step 1: Prepare listing dataset                                          */
/*--------------------------------------------------------------------------*/

data ae_listing;
    set adae;
    where saffl = 'Y';

    /* Format dates */
    length astdt_fmt aendt_fmt $10;
    if astdt ne . then astdt_fmt = put(astdt, yymmdd10.);
    if aendt ne . then aendt_fmt = put(aendt, yymmdd10.);

    /* Format severity */
    length severity $10;
    if aesev = 'MILD' then severity = 'Mild';
    else if aesev = 'MODERATE' then severity = 'Moderate';
    else if aesev = 'SEVERE' then severity = 'Severe';

    /* Format serious flag */
    length serious $3;
    if aeser = 'Y' then serious = 'Yes';
    else serious = 'No';

    /* Format relationship */
    length relationship $15;
    if aerel = 'NOT RELATED' then relationship = 'Not Related';
    else if aerel = 'POSSIBLE' then relationship = 'Possible';
    else if aerel = 'PROBABLE' then relationship = 'Probable';
    else if aerel = 'DEFINITE' then relationship = 'Definite';

    /* Format outcome */
    length outcome $20;
    if aeout = 'RECOVERED/RESOLVED' then outcome = 'Recovered';
    else if aeout = 'RECOVERING/RESOLVING' then outcome = 'Recovering';
    else if aeout = 'NOT RECOVERED/NOT RESOLVED' then outcome = 'Not Recovered';
    else if aeout = 'FATAL' then outcome = 'Fatal';

    /* Format action taken */
    length action $20;
    if aeacn = 'DOSE NOT CHANGED' then action = 'No Change';
    else if aeacn = 'DOSE REDUCED' then action = 'Dose Reduced';
    else if aeacn = 'DRUG WITHDRAWN' then action = 'Discontinued';
    else if aeacn = 'NOT APPLICABLE' then action = 'N/A';

    keep usubjid trt01a aedecod aebodsys astdt_fmt aendt_fmt
         severity serious relationship outcome action astdy aendy;
run;

proc sort data=ae_listing;
    by usubjid astdy;
run;

/*--------------------------------------------------------------------------*/
/* Step 2: Generate RTF output                                              */
/*--------------------------------------------------------------------------*/

ods rtf file="&outpath/l_14_3_01_ae_listing.rtf" style=journal
        bodytitle startpage=never;

options orientation=landscape;

title1 'Listing 14-3.01';
title2 'Adverse Events Listing';
title3 'Safety Population';
title4 ' ';

proc report data=ae_listing nowd split='|'
    style(report)=[cellpadding=2 frame=hsides rules=groups fontsize=8pt]
    style(header)=[background=white font_weight=bold fontsize=8pt]
    style(column)=[background=white fontsize=8pt];

    columns usubjid trt01a aebodsys aedecod astdt_fmt aendt_fmt astdy aendy
            severity serious relationship action outcome;

    define usubjid / display 'Subject|ID' style(column)=[cellwidth=0.8in];
    define trt01a / display 'Treatment' style(column)=[cellwidth=1.0in];
    define aebodsys / display 'System Organ|Class' style(column)=[cellwidth=1.2in];
    define aedecod / display 'Preferred|Term' style(column)=[cellwidth=1.2in];
    define astdt_fmt / display 'Start|Date' style(column)=[cellwidth=0.7in];
    define aendt_fmt / display 'End|Date' style(column)=[cellwidth=0.7in];
    define astdy / display 'Start|Day' style(column)=[cellwidth=0.5in just=right];
    define aendy / display 'End|Day' style(column)=[cellwidth=0.5in just=right];
    define severity / display 'Severity' style(column)=[cellwidth=0.7in];
    define serious / display 'SAE' style(column)=[cellwidth=0.4in];
    define relationship / display 'Relationship' style(column)=[cellwidth=0.8in];
    define action / display 'Action|Taken' style(column)=[cellwidth=0.8in];
    define outcome / display 'Outcome' style(column)=[cellwidth=0.8in];

    compute before usubjid;
        line ' ';
    endcomp;
run;

footnote1 'Note: Events are sorted by subject and start day.';
footnote2 'SAE = Serious Adverse Event; Relationship = Relationship to study drug';
footnote3 'Program: l_14_3_01_ae_listing.sas | Date: ' "%sysfunc(date(), date9.)";

ods rtf close;

options orientation=portrait;

title;
footnote;

%put NOTE: Listing 14-3.01 AE Listing created successfully;
%put NOTE: Output file: &outpath/l_14_3_01_ae_listing.rtf;
