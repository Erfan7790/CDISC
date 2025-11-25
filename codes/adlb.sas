/********************************************************************************
* Program: adlb.sas
* Purpose: Create ADLB (Laboratory Analysis Dataset)
* Author: ADaM Pipeline
* Date: 2025-11-23
* Input: SDTM LB, ADSL
* Output: ADaM ADLB dataset
* Description:
*   ADLB contains laboratory test results with one record per subject,
*   parameter, and time point. Includes baseline, change from baseline,
*   and normal range indicators.
********************************************************************************/

/* Load macro library */
%include "codes/adam_macros.sas";

/********************************************************************************
* Step 1: Read input datasets
********************************************************************************/

data lb_in;
    set lb;
run;

data adsl_in;
    set adsl;
    keep STUDYID USUBJID RFSTDTC TRTSDT TRTEDT SAFFL TRTA TRTAN;
run;

/********************************************************************************
* Step 2: Merge LB with ADSL
********************************************************************************/

proc sort data=lb_in; by USUBJID; run;
proc sort data=adsl_in; by USUBJID; run;

data adlb_merge;
    merge lb_in(in=a) adsl_in(in=b);
    by USUBJID;
    if a and b;

    /* Only include subjects in safety population */
    if SAFFL = 'Y';
run;

/********************************************************************************
* Step 3: Derive analysis variables
********************************************************************************/

data adlb_vars;
    set adlb_merge;

    /* Analysis parameter code and value */
    length PARAMCD $8 PARAM $200;
    PARAMCD = LBTESTCD;
    PARAM = LBTEST;

    /* Analysis value */
    length AVAL 8;
    AVAL = LBSTRESN;

    /* Analysis value character */
    length AVALC $200;
    AVALC = LBSTRESC;

    /* Analysis unit */
    length AVALU $20;
    AVALU = LBSTRESU;

    /* Analysis normal range */
    length A1LO A1HI 8;
    A1LO = LBSTNRLO;
    A1HI = LBSTNRHI;

    /* Analysis normal range indicator */
    length ANRIND $20;
    ANRIND = LBNRIND;

    /* Numeric normal range indicator */
    length ANRLO ANRHI 8;
    ANRLO = A1LO;
    ANRHI = A1HI;

    label PARAMCD = 'Parameter Code'
          PARAM = 'Parameter'
          AVAL = 'Analysis Value'
          AVALC = 'Analysis Value (C)'
          AVALU = 'Analysis Value Unit'
          A1LO = 'Analysis Range 1 Lower Limit'
          A1HI = 'Analysis Range 1 Upper Limit'
          ANRIND = 'Analysis Reference Range Indicator'
          ANRLO = 'Analysis Normal Range Lower Limit'
          ANRHI = 'Analysis Normal Range Upper Limit';
run;

/********************************************************************************
* Step 4: Derive analysis dates
********************************************************************************/

data adlb_dates;
    set adlb_vars;

    /* Convert character date to numeric */
    length ADT 8;
    format ADT yymmdd10.;

    if LBDTC ne '' then ADT = input(LBDTC, yymmdd10.);

    label ADT = 'Analysis Date';
run;

/********************************************************************************
* Step 5: Derive study days
********************************************************************************/

%derive_ady(inds=adlb_dates, outds=adlb_days,
            rfstdtc=RFSTDTC, adt=ADT, ady=ADY);

/********************************************************************************
* Step 6: Derive analysis visit
********************************************************************************/

data adlb_visit;
    set adlb_days;

    /* Analysis visit */
    length AVISIT $40 AVISITN 8;
    AVISIT = VISIT;
    AVISITN = VISITNUM;

    label AVISIT = 'Analysis Visit'
          AVISITN = 'Analysis Visit (N)';
run;

/********************************************************************************
* Step 7: Derive baseline flag and value
********************************************************************************/

%derive_baseline(inds=adlb_visit, outds=adlb_base,
                 by_vars=USUBJID PARAMCD,
                 param=AVAL,
                 baseline=BASE,
                 baseline_flag=ABLFL,
                 baseline_cond=LBBLFL='Y');

/* Also derive baseline normal range indicator */
proc sort data=adlb_base;
    by USUBJID PARAMCD AVISITN;
run;

data adlb_base2;
    set adlb_base;
    by USUBJID PARAMCD;

    length BNRIND $20;
    retain _bnrind;

    if first.PARAMCD then _bnrind = '';

    if ABLFL = 'Y' then _bnrind = ANRIND;

    BNRIND = _bnrind;

    label BASE = 'Baseline Value'
          ABLFL = 'Baseline Record Flag'
          BNRIND = 'Baseline Reference Range Indicator';

    drop _bnrind;
run;

/********************************************************************************
* Step 8: Derive change from baseline
********************************************************************************/

%derive_chg_pchg(inds=adlb_base2, outds=adlb_chg,
                 aval=AVAL, base=BASE, chg=CHG, pchg=PCHG);

/********************************************************************************
* Step 9: Derive shift from baseline
********************************************************************************/

%derive_shift(inds=adlb_chg, outds=adlb_shift,
              bnrind=BNRIND, anrind=ANRIND, shift=SHIFT1);

/********************************************************************************
* Step 10: Derive criteria flags
********************************************************************************/

data adlb_crit;
    set adlb_shift;

    /* Criterion 1: Value above upper limit of normal */
    length CRIT1 $40 CRIT1FL $1;
    if AVAL ne . and ANRHI ne . then do;
        if AVAL > ANRHI then do;
            CRIT1 = 'Above Normal Range';
            CRIT1FL = 'Y';
        end;
        else do;
            CRIT1 = '';
            CRIT1FL = 'N';
        end;
    end;

    /* Criterion 2: Value below lower limit of normal */
    length CRIT2 $40 CRIT2FL $1;
    if AVAL ne . and ANRLO ne . then do;
        if AVAL < ANRLO then do;
            CRIT2 = 'Below Normal Range';
            CRIT2FL = 'Y';
        end;
        else do;
            CRIT2 = '';
            CRIT2FL = 'N';
        end;
    end;

    /* Criterion 3: Shift to abnormal */
    length CRIT3 $40 CRIT3FL $1;
    if BNRIND = 'NORMAL' and ANRIND in ('HIGH' 'LOW') then do;
        CRIT3 = 'Shift from Normal to Abnormal';
        CRIT3FL = 'Y';
    end;
    else do;
        CRIT3 = '';
        CRIT3FL = 'N';
    end;

    label CRIT1 = 'Analysis Criterion 1'
          CRIT1FL = 'Criterion 1 Evaluation Result Flag'
          CRIT2 = 'Analysis Criterion 2'
          CRIT2FL = 'Criterion 2 Evaluation Result Flag'
          CRIT3 = 'Analysis Criterion 3'
          CRIT3FL = 'Criterion 3 Evaluation Result Flag';
run;

/********************************************************************************
* Step 11: Derive analysis sequence number
********************************************************************************/

proc sort data=adlb_crit;
    by STUDYID USUBJID PARAMCD AVISITN;
run;

data adlb_seq;
    set adlb_crit;
    by STUDYID USUBJID PARAMCD;

    length ASEQ 8;
    if first.PARAMCD then ASEQ = 0;
    ASEQ + 1;

    label ASEQ = 'Analysis Sequence Number';
run;

/********************************************************************************
* Step 12: Derive treatment phase
********************************************************************************/

data adlb_phase;
    set adlb_seq;

    length APHASE $20;

    /* Determine treatment phase based on timing */
    if ADT ne . and TRTSDT ne . then do;
        if ADT < TRTSDT then APHASE = 'SCREENING';
        else if ADT >= TRTSDT and TRTEDT ne . and ADT <= TRTEDT then
            APHASE = 'TREATMENT';
        else if TRTEDT ne . and ADT > TRTEDT then APHASE = 'FOLLOW-UP';
        else APHASE = 'TREATMENT';
    end;
    else if LBBLFL = 'Y' then APHASE = 'SCREENING';
    else APHASE = '';

    label APHASE = 'Analysis Phase';
run;

/********************************************************************************
* Step 13: Add category variables
********************************************************************************/

data adlb_cat;
    set adlb_phase;

    /* Parameter category */
    length PARCAT1 $40;
    PARCAT1 = LBCAT;

    /* Parameter sub-category */
    length PARCAT2 $40;
    PARCAT2 = LBSCAT;

    label PARCAT1 = 'Parameter Category 1'
          PARCAT2 = 'Parameter Category 2';
run;

/********************************************************************************
* Step 14: Create final ADLB dataset
********************************************************************************/

data adlb;
    set adlb_cat;

    /* Keep relevant variables in proper order */
    keep STUDYID USUBJID ASEQ
         PARAMCD PARAM PARCAT1 PARCAT2
         AVAL AVALC AVALU BASE CHG PCHG
         ANRIND BNRIND ANRLO ANRHI A1LO A1HI
         SHIFT1
         ADT ADY AVISIT AVISITN APHASE
         TRTA TRTAN
         ABLFL
         CRIT1 CRIT1FL CRIT2 CRIT2FL CRIT3 CRIT3FL;

    label STUDYID = 'Study Identifier'
          USUBJID = 'Unique Subject Identifier';
run;

/* Sort dataset */
proc sort data=adlb;
    by STUDYID USUBJID PARAMCD AVISITN ADY;
run;

/********************************************************************************
* Step 15: Quality checks and reports
********************************************************************************/

/* Check for duplicates */
%check_duplicates(inds=adlb, key_vars=STUDYID USUBJID PARAMCD AVISITN ADY);

/* Summary statistics by parameter and visit */
proc means data=adlb n mean std min max;
    where ABLFL ne 'Y';
    var AVAL CHG;
    class PARAMCD AVISIT TRTA;
    title 'ADLB: Summary Statistics by Parameter, Visit, and Treatment';
run;

/* Shift table */
proc freq data=adlb;
    where ABLFL ne 'Y' and SHIFT1 ne '';
    tables SHIFT1*PARAMCD / nocum nopercent;
    title 'ADLB: Shift from Baseline by Parameter';
run;

/* Baseline summary */
proc means data=adlb n mean std min max;
    where ABLFL = 'Y';
    var BASE;
    class PARAMCD TRTA;
    title 'ADLB: Baseline Summary by Parameter and Treatment';
run;

proc print data=adlb(obs=10);
    title 'ADLB Dataset - First 10 Records';
run;

proc contents data=adlb varnum;
    title 'ADLB Dataset Contents';
run;

/* Output message */
%put NOTE: ADLB dataset created successfully;
%put NOTE: Total lab records: %sysfunc(countobs(adlb));
