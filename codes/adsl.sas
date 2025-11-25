/********************************************************************************
* Program: adsl.sas
* Purpose: Create ADSL (Subject-Level Analysis Dataset)
* Author: ADaM Pipeline
* Date: 2025-11-23
* Input: SDTM datasets - DM, DS, EX
* Output: ADaM ADSL dataset
* Description:
*   ADSL is the subject-level analysis dataset that contains one record per
*   subject and includes key variables for subject characteristics, treatment
*   information, and analysis populations.
********************************************************************************/

/* Load macro library */
%include "codes/adam_macros.sas";

/********************************************************************************
* Step 1: Read SDTM datasets
********************************************************************************/

/* Demographics */
data dm_in;
    set dm;
run;

/* Disposition */
data ds_in;
    set ds;
run;

/* Exposure */
data ex_in;
    set ex;
run;

/********************************************************************************
* Step 2: Derive treatment variables
********************************************************************************/

data adsl_base;
    set dm_in;

    /* Treatment variables */
    length TRT01P $200 TRT01PN 8 TRT01A $200 TRT01AN 8;

    /* Planned treatment */
    TRT01P = ARM;
    if ARMCD = 'TRT_A' then TRT01PN = 1;
    else if ARMCD = 'TRT_B' then TRT01PN = 2;
    else if ARMCD = 'PLACEBO' then TRT01PN = 0;

    /* Actual treatment */
    TRT01A = ACTARM;
    if ACTARMCD = 'TRT_A' then TRT01AN = 1;
    else if ACTARMCD = 'TRT_B' then TRT01AN = 2;
    else if ACTARMCD = 'PLACEBO' then TRT01AN = 0;

    /* Treatment group for analysis */
    length TRTP $200 TRTPN 8 TRTA $200 TRTAN 8;
    TRTP = TRT01P;
    TRTPN = TRT01PN;
    TRTA = TRT01A;
    TRTAN = TRT01AN;

    label TRT01P = 'Planned Treatment for Period 01'
          TRT01PN = 'Planned Treatment for Period 01 (N)'
          TRT01A = 'Actual Treatment for Period 01'
          TRT01AN = 'Actual Treatment for Period 01 (N)'
          TRTP = 'Planned Treatment'
          TRTPN = 'Planned Treatment (N)'
          TRTA = 'Actual Treatment'
          TRTAN = 'Actual Treatment (N)';
run;

/********************************************************************************
* Step 3: Derive date variables
********************************************************************************/

data adsl_dates;
    set adsl_base;

    /* Convert character dates to numeric */
    length TRTSDT TRTEDT RFSTDT RFENDT RFICDT RFPENDDT DTHDT 8;
    format TRTSDT TRTEDT RFSTDT RFENDT RFICDT RFPENDDT DTHDT yymmdd10.;

    if RFSTDTC ne '' then RFSTDT = input(RFSTDTC, yymmdd10.);
    if RFENDTC ne '' then RFENDT = input(RFENDTC, yymmdd10.);
    if RFXSTDTC ne '' then TRTSDT = input(RFXSTDTC, yymmdd10.);
    if RFXENDTC ne '' then TRTEDT = input(RFXENDTC, yymmdd10.);
    if RFICDTC ne '' then RFICDT = input(RFICDTC, yymmdd10.);
    if RFPENDTC ne '' then RFPENDDT = input(RFPENDTC, yymmdd10.);
    if DTHDTC ne '' then DTHDT = input(DTHDTC, yymmdd10.);

    label TRTSDT = 'Date of First Exposure to Treatment'
          TRTEDT = 'Date of Last Exposure to Treatment'
          RFSTDT = 'Subject Reference Start Date'
          RFENDT = 'Subject Reference End Date'
          RFICDT = 'Date of Informed Consent'
          RFPENDDT = 'Date of End of Participation'
          DTHDT = 'Date of Death';
run;

/********************************************************************************
* Step 4: Derive disposition variables
********************************************************************************/

/* Get disposition information */
proc sql;
    create table disp_info as
    select USUBJID,
           max(case when DSDECOD = 'RANDOMIZED' then 1 else 0 end) as RANDFL,
           max(case when DSDECOD = 'COMPLETED' then 1 else 0 end) as COMPFL,
           max(case when DSCAT = 'DISPOSITION EVENT' and DSDECOD not in ('COMPLETED', 'STARTED TREATMENT')
                    then DSDECOD else '' end) as DCREASCD length=200,
           max(case when DSDECOD = 'DEATH' then input(DSDTC, yymmdd10.) else . end) as DTHDT_DS format=yymmdd10.
    from ds_in
    group by USUBJID;
quit;

/* Merge disposition to ADSL */
proc sort data=adsl_dates; by USUBJID; run;
proc sort data=disp_info; by USUBJID; run;

data adsl_disp;
    merge adsl_dates(in=a) disp_info;
    by USUBJID;
    if a;

    /* Randomized flag */
    if RANDFL = 1 then RANDFL = 'Y';
    else RANDFL = '';

    /* Completion flag */
    if COMPFL = 1 then do;
        EOSSTT = 'COMPLETED';
        DCSREAS = '';
    end;
    else do;
        EOSSTT = 'DISCONTINUED';
        DCSREAS = DCREASCD;
    end;

    /* Safety population flag */
    length SAFFL $1;
    if TRTSDT ne . then SAFFL = 'Y';
    else SAFFL = 'N';

    /* ITT population flag */
    length ITTFL $1;
    if RANDFL = 'Y' then ITTFL = 'Y';
    else ITTFL = 'N';

    /* mITT population flag (received at least one dose) */
    length MITTFL $1;
    if SAFFL = 'Y' then MITTFL = 'Y';
    else MITTFL = 'N';

    /* Efficacy population flag */
    length EFFFL $1;
    if ITTFL = 'Y' and TRTSDT ne . then EFFFL = 'Y';
    else EFFFL = 'N';

    /* Per protocol population flag */
    length PPROTFL $1;
    if ITTFL = 'Y' and EOSSTT = 'COMPLETED' then PPROTFL = 'Y';
    else PPROTFL = 'N';

    label RANDFL = 'Randomized Flag'
          SAFFL = 'Safety Population Flag'
          ITTFL = 'Intent-to-Treat Population Flag'
          MITTFL = 'Modified Intent-to-Treat Population Flag'
          EFFFL = 'Efficacy Population Flag'
          PPROTFL = 'Per Protocol Population Flag'
          EOSSTT = 'End of Study Status'
          DCSREAS = 'Reason for Discontinuation from Study';

    drop COMPFL DCREASCD DTHDT_DS;
run;

/********************************************************************************
* Step 5: Derive exposure duration
********************************************************************************/

/* Calculate exposure duration */
proc sql;
    create table ex_summary as
    select USUBJID,
           min(input(EXSTDTC, yymmdd10.)) as EXSTDT format=yymmdd10.,
           max(input(EXENDTC, yymmdd10.)) as EXENDT format=yymmdd10.,
           sum(EXENDY - EXSTDY + 1) as TRTDUR
    from ex_in
    group by USUBJID;
quit;

proc sort data=adsl_disp; by USUBJID; run;
proc sort data=ex_summary; by USUBJID; run;

data adsl_exp;
    merge adsl_disp(in=a) ex_summary;
    by USUBJID;
    if a;

    /* If exposure duration not available from EX, calculate from treatment dates */
    if TRTDUR = . and TRTSDT ne . and TRTEDT ne . then
        TRTDUR = TRTEDT - TRTSDT + 1;

    label TRTDUR = 'Total Treatment Duration (Days)';
run;

/********************************************************************************
* Step 6: Derive demographic and baseline characteristics
********************************************************************************/

data adsl_demo;
    set adsl_exp;

    /* Age group */
    length AGEGR1 $20 AGEGR1N 8;
    if AGE ne . then do;
        if AGE < 18 then do; AGEGR1 = '<18'; AGEGR1N = 1; end;
        else if AGE < 65 then do; AGEGR1 = '18-64'; AGEGR1N = 2; end;
        else if AGE >= 65 then do; AGEGR1 = '>=65'; AGEGR1N = 3; end;
    end;

    /* Race group */
    length RACEN 8;
    if upcase(RACE) = 'WHITE' then RACEN = 1;
    else if upcase(RACE) = 'BLACK OR AFRICAN AMERICAN' then RACEN = 2;
    else if upcase(RACE) = 'ASIAN' then RACEN = 3;
    else RACEN = 9;

    /* Ethnicity numeric */
    length ETHNICN 8;
    if upcase(ETHNIC) = 'HISPANIC OR LATINO' then ETHNICN = 1;
    else if upcase(ETHNIC) = 'NOT HISPANIC OR LATINO' then ETHNICN = 2;
    else ETHNICN = 9;

    /* Sex numeric */
    length SEXN 8;
    if SEX = 'M' then SEXN = 1;
    else if SEX = 'F' then SEXN = 2;
    else SEXN = 9;

    /* Country code */
    length COUNTRYN 8;
    if COUNTRY = 'USA' then COUNTRYN = 1;
    else if COUNTRY = 'CAN' then COUNTRYN = 2;
    else if COUNTRY = 'GBR' then COUNTRYN = 3;
    else COUNTRYN = 99;

    label AGEGR1 = 'Age Group 1'
          AGEGR1N = 'Age Group 1 (N)'
          RACEN = 'Race (N)'
          ETHNICN = 'Ethnicity (N)'
          SEXN = 'Sex (N)'
          COUNTRYN = 'Country Code (N)';
run;

/********************************************************************************
* Step 7: Add ADaM required variables
********************************************************************************/

data adsl;
    set adsl_demo;

    /* ADaM variables */
    length STUDYID $20 USUBJID $40;

    /* Add labels */
    label STUDYID = 'Study Identifier'
          USUBJID = 'Unique Subject Identifier';

    /* Keep relevant variables */
    keep STUDYID USUBJID SUBJID SITEID INVID INVNAM
         AGE AGEU AGEGR1 AGEGR1N SEX SEXN RACE RACEN ETHNIC ETHNICN
         COUNTRY COUNTRYN
         ARM ARMCD TRT01P TRT01PN TRT01A TRT01AN
         TRTP TRTPN TRTA TRTAN
         RFSTDT RFENDT RFICDT RFPENDDT TRTSDT TRTEDT DTHDT DTHFL
         TRTDUR RANDFL SAFFL ITTFL MITTFL EFFFL PPROTFL
         EOSSTT DCSREAS;
run;

/* Sort ADSL */
proc sort data=adsl;
    by STUDYID USUBJID;
run;

/********************************************************************************
* Step 8: Quality checks
********************************************************************************/

/* Check for duplicates */
%check_duplicates(inds=adsl, key_vars=STUDYID USUBJID);

/* Display summary */
proc freq data=adsl;
    tables TRTA*EOSSTT / nocum nopercent;
    title 'ADSL: Treatment by End of Study Status';
run;

proc means data=adsl n mean std min max;
    var AGE TRTDUR;
    class TRTA;
    title 'ADSL: Age and Treatment Duration by Treatment';
run;

proc print data=adsl(obs=5);
    title 'ADSL Dataset - First 5 Records';
run;

/* Print dataset information */
proc contents data=adsl varnum;
    title 'ADSL Dataset Contents';
run;

/* Output message */
%put NOTE: ADSL dataset created successfully;
%put NOTE: Total subjects: %sysfunc(countobs(adsl));
