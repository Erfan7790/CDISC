/********************************************************************************
* Program: adex.sas
* Purpose: Create ADEX (Exposure Analysis Dataset)
* Author: ADaM Pipeline
* Date: 2025-11-23
* Input: SDTM EX, ADSL
* Output: ADaM ADEX dataset
* Description:
*   ADEX contains exposure records with one record per subject and time period.
*   Includes cumulative dose calculations and exposure duration.
********************************************************************************/

/* Load macro library */
%include "codes/adam_macros.sas";

/********************************************************************************
* Step 1: Read input datasets
********************************************************************************/

data ex_in;
    set ex;
run;

data adsl_in;
    set adsl;
    keep STUDYID USUBJID RFSTDTC TRTSDT TRTEDT SAFFL TRTA TRTAN;
run;

/********************************************************************************
* Step 2: Merge EX with ADSL
********************************************************************************/

proc sort data=ex_in; by USUBJID; run;
proc sort data=adsl_in; by USUBJID; run;

data adex_merge;
    merge ex_in(in=a) adsl_in(in=b);
    by USUBJID;
    if a and b;

    /* Only include subjects in safety population */
    if SAFFL = 'Y';
run;

/********************************************************************************
* Step 3: Derive analysis variables
********************************************************************************/

data adex_vars;
    set adex_merge;

    /* Analysis parameter */
    length PARAMCD $8 PARAM $200;
    PARAMCD = 'DOSE';
    PARAM = 'Dose Administered';

    /* Analysis value - dose per administration */
    length AVAL 8;
    AVAL = EXDOSE;

    /* Analysis value character */
    length AVALC $200;
    AVALC = put(EXDOSE, 8.);

    /* Analysis unit */
    length AVALU $20;
    AVALU = EXDOSU;

    /* Treatment */
    length ATRT $200;
    ATRT = EXTRT;

    /* Dose form */
    length ADOSFRM $40;
    ADOSFRM = EXDOSFRM;

    /* Dose frequency */
    length ADOSFRQ $20;
    ADOSFRQ = EXDOSFRQ;

    /* Route */
    length AROUTE $40;
    AROUTE = EXROUTE;

    label PARAMCD = 'Parameter Code'
          PARAM = 'Parameter'
          AVAL = 'Analysis Value'
          AVALC = 'Analysis Value (C)'
          AVALU = 'Analysis Value Unit'
          ATRT = 'Analysis Treatment'
          ADOSFRM = 'Analysis Dose Form'
          ADOSFRQ = 'Analysis Dose Frequency'
          AROUTE = 'Analysis Route';
run;

/********************************************************************************
* Step 4: Derive analysis dates
********************************************************************************/

data adex_dates;
    set adex_vars;

    /* Convert character dates to numeric */
    length ASTDT AENDT 8;
    format ASTDT AENDT yymmdd10.;

    if EXSTDTC ne '' then ASTDT = input(EXSTDTC, yymmdd10.);
    if EXENDTC ne '' then AENDT = input(EXENDTC, yymmdd10.);

    /* Analysis date (use start date) */
    length ADT 8;
    format ADT yymmdd10.;
    ADT = ASTDT;

    label ASTDT = 'Analysis Start Date'
          AENDT = 'Analysis End Date'
          ADT = 'Analysis Date';
run;

/********************************************************************************
* Step 5: Derive study days
********************************************************************************/

%derive_studyday(inds=adex_dates, outds=adex_days,
                 refdate=RFSTDTC, anadate=EXSTDTC, studyday=ASTDY);

/* Also derive end study day */
data adex_days;
    set adex_days;

    /* End study day */
    length AENDY 8;
    if EXENDTC ne '' and RFSTDTC ne '' then do;
        _refdt = input(RFSTDTC, yymmdd10.);
        _enddt = input(EXENDTC, yymmdd10.);

        if _enddt >= _refdt then
            AENDY = _enddt - _refdt + 1;
        else
            AENDY = _enddt - _refdt;
    end;

    /* Analysis day */
    ADY = ASTDY;

    label AENDY = 'Analysis End Relative Day'
          ADY = 'Analysis Relative Day';

    drop _refdt _enddt;
run;

/********************************************************************************
* Step 6: Derive exposure duration for each period
********************************************************************************/

data adex_dur;
    set adex_days;

    /* Duration of this exposure period */
    length ADURN 8;
    if ASTDT ne . and AENDT ne . then
        ADURN = AENDT - ASTDT + 1;
    else if EXSTDY ne . and EXENDY ne . then
        ADURN = EXENDY - EXSTDY + 1;
    else
        ADURN = .;

    /* Assuming QD (once daily) dosing, total dose for period */
    length TOTDOSE 8;
    if ADURN ne . and AVAL ne . then do;
        /* If QD, multiply dose by number of days */
        if upcase(ADOSFRQ) = 'QD' then
            TOTDOSE = AVAL * ADURN;
        /* If BID (twice daily) */
        else if upcase(ADOSFRQ) = 'BID' then
            TOTDOSE = AVAL * ADURN * 2;
        /* If TID (three times daily) */
        else if upcase(ADOSFRQ) = 'TID' then
            TOTDOSE = AVAL * ADURN * 3;
        /* Default to daily */
        else
            TOTDOSE = AVAL * ADURN;
    end;

    label ADURN = 'Analysis Duration (N)'
          TOTDOSE = 'Total Dose for Period';
run;

/********************************************************************************
* Step 7: Derive cumulative dose
********************************************************************************/

proc sort data=adex_dur;
    by USUBJID ASTDT;
run;

data adex_cum;
    set adex_dur;
    by USUBJID;

    /* Cumulative dose */
    length CUMDOSE 8;
    retain _cumdose;

    if first.USUBJID then _cumdose = 0;

    if TOTDOSE ne . then _cumdose = _cumdose + TOTDOSE;

    CUMDOSE = _cumdose;

    label CUMDOSE = 'Cumulative Dose';

    drop _cumdose;
run;

/********************************************************************************
* Step 8: Derive analysis visit
********************************************************************************/

data adex_visit;
    set adex_cum;

    /* Analysis visit */
    length AVISIT $40 AVISITN 8;
    AVISIT = VISIT;
    AVISITN = VISITNUM;

    label AVISIT = 'Analysis Visit'
          AVISITN = 'Analysis Visit (N)';
run;

/********************************************************************************
* Step 9: Derive sequence number
********************************************************************************/

proc sort data=adex_visit;
    by STUDYID USUBJID ASTDT;
run;

data adex_seq;
    set adex_visit;
    by STUDYID USUBJID;

    length ASEQ 8;
    if first.USUBJID then ASEQ = 0;
    ASEQ + 1;

    label ASEQ = 'Analysis Sequence Number';
run;

/********************************************************************************
* Step 10: Derive exposure flags
********************************************************************************/

data adex_flags;
    set adex_seq;
    by STUDYID USUBJID;

    /* First dose flag */
    length FIRSTFL $1;
    if first.USUBJID then FIRSTFL = 'Y';
    else FIRSTFL = '';

    label FIRSTFL = 'First Dose Flag';
run;

/********************************************************************************
* Step 11: Add dose adjustment indicators
********************************************************************************/

proc sort data=adex_flags;
    by USUBJID ASTDT;
run;

data adex_adj;
    set adex_flags;
    by USUBJID;

    /* Dose adjustment flag */
    length ADJFL $1;
    retain _prevdose;

    if first.USUBJID then do;
        ADJFL = '';
        _prevdose = .;
    end;
    else do;
        if AVAL ne . and _prevdose ne . then do;
            if AVAL ne _prevdose then ADJFL = 'Y';
            else ADJFL = '';
        end;
        else ADJFL = '';
    end;

    if AVAL ne . then _prevdose = AVAL;

    label ADJFL = 'Dose Adjustment Flag';

    drop _prevdose;
run;

/********************************************************************************
* Step 12: Create final ADEX dataset
********************************************************************************/

data adex;
    set adex_adj;

    /* Keep relevant variables in proper order */
    keep STUDYID USUBJID ASEQ
         PARAMCD PARAM
         ATRT TRTA TRTAN
         AVAL AVALC AVALU
         ADOSFRM ADOSFRQ AROUTE
         ASTDT AENDT ADT ASTDY AENDY ADY
         AVISIT AVISITN
         ADURN TOTDOSE CUMDOSE
         FIRSTFL ADJFL;

    label STUDYID = 'Study Identifier'
          USUBJID = 'Unique Subject Identifier';
run;

/* Sort dataset */
proc sort data=adex;
    by STUDYID USUBJID ASTDT;
run;

/********************************************************************************
* Step 13: Create summary exposure dataset (one record per subject)
********************************************************************************/

proc sql;
    create table adex_summary as
    select STUDYID,
           USUBJID,
           TRTA,
           TRTAN,
           min(ASTDT) as EXSTDT format=yymmdd10.,
           max(AENDT) as EXENDT format=yymmdd10.,
           sum(ADURN) as TOTEXDUR,
           max(CUMDOSE) as TOTCUMDOSE,
           mean(AVAL) as AVGDOSE,
           count(*) as NUMPERIODS
    from adex
    group by STUDYID, USUBJID, TRTA, TRTAN;
quit;

/********************************************************************************
* Step 14: Quality checks and reports
********************************************************************************/

/* Check for duplicates in main dataset */
%check_duplicates(inds=adex, key_vars=STUDYID USUBJID ASEQ);

/* Summary by treatment */
proc means data=adex n mean std min max sum;
    var AVAL ADURN TOTDOSE CUMDOSE;
    class TRTA;
    title 'ADEX: Exposure Summary by Treatment';
run;

/* Dose adjustments */
proc freq data=adex;
    tables ADJFL*TRTA / nocum nopercent;
    title 'ADEX: Dose Adjustments by Treatment';
run;

/* Subject-level summary */
proc print data=adex_summary;
    title 'ADEX Summary: Total Exposure by Subject';
run;

proc means data=adex_summary n mean std min max;
    var TOTEXDUR TOTCUMDOSE AVGDOSE NUMPERIODS;
    class TRTA;
    title 'ADEX Summary: Subject-Level Exposure Statistics by Treatment';
run;

proc print data=adex(obs=10);
    title 'ADEX Dataset - First 10 Records';
run;

proc contents data=adex varnum;
    title 'ADEX Dataset Contents';
run;

/* Output messages */
%put NOTE: ADEX dataset created successfully;
%put NOTE: Total exposure records: %sysfunc(countobs(adex));
%put NOTE: ADEX_SUMMARY dataset created with subject-level exposure summaries;
