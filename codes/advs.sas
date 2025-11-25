/********************************************************************************
* Program: advs.sas
* Purpose: Create ADVS (Vital Signs Analysis Dataset)
* Author: ADaM Pipeline
* Date: 2025-11-23
* Input: SDTM VS, ADSL
* Output: ADaM ADVS dataset
* Description:
*   ADVS contains vital signs measurements with one record per subject,
*   parameter, and time point. Includes baseline, change from baseline,
*   and derived parameters like BMI.
********************************************************************************/

/* Load macro library */
%include "codes/adam_macros.sas";

/********************************************************************************
* Step 1: Read input datasets
********************************************************************************/

data vs_in;
    set vs;
run;

data adsl_in;
    set adsl;
    keep STUDYID USUBJID RFSTDTC TRTSDT TRTEDT SAFFL TRTA TRTAN;
run;

/********************************************************************************
* Step 2: Merge VS with ADSL
********************************************************************************/

proc sort data=vs_in; by USUBJID; run;
proc sort data=adsl_in; by USUBJID; run;

data advs_merge;
    merge vs_in(in=a) adsl_in(in=b);
    by USUBJID;
    if a and b;

    /* Only include subjects in safety population */
    if SAFFL = 'Y';
run;

/********************************************************************************
* Step 3: Derive analysis variables
********************************************************************************/

data advs_vars;
    set advs_merge;

    /* Analysis parameter code and value */
    length PARAMCD $8 PARAM $200;
    PARAMCD = VSTESTCD;
    PARAM = VSTEST;

    /* Analysis value */
    length AVAL 8;
    AVAL = VSSTRESN;

    /* Analysis value character */
    length AVALC $200;
    AVALC = VSSTRESC;

    /* Analysis unit */
    length AVALU $20;
    AVALU = VSSTRESU;

    label PARAMCD = 'Parameter Code'
          PARAM = 'Parameter'
          AVAL = 'Analysis Value'
          AVALC = 'Analysis Value (C)'
          AVALU = 'Analysis Value Unit';
run;

/********************************************************************************
* Step 4: Derive analysis dates
********************************************************************************/

data advs_dates;
    set advs_vars;

    /* Convert character date to numeric */
    length ADT 8;
    format ADT yymmdd10.;

    if VSDTC ne '' then ADT = input(VSDTC, yymmdd10.);

    label ADT = 'Analysis Date';
run;

/********************************************************************************
* Step 5: Derive study days
********************************************************************************/

%derive_ady(inds=advs_dates, outds=advs_days,
            rfstdtc=RFSTDTC, adt=ADT, ady=ADY);

/********************************************************************************
* Step 6: Derive analysis visit
********************************************************************************/

data advs_visit;
    set advs_days;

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

%derive_baseline(inds=advs_visit, outds=advs_base,
                 by_vars=USUBJID PARAMCD,
                 param=AVAL,
                 baseline=BASE,
                 baseline_flag=ABLFL,
                 baseline_cond=VSBLFL='Y');

/********************************************************************************
* Step 8: Derive change from baseline
********************************************************************************/

%derive_chg_pchg(inds=advs_base, outds=advs_chg,
                 aval=AVAL, base=BASE, chg=CHG, pchg=PCHG);

/********************************************************************************
* Step 9: Derive sequence number
********************************************************************************/

proc sort data=advs_chg;
    by STUDYID USUBJID PARAMCD AVISITN ADY;
run;

data advs_seq;
    set advs_chg;
    by STUDYID USUBJID PARAMCD;

    length ASEQ 8;
    if first.PARAMCD then ASEQ = 0;
    ASEQ + 1;

    label ASEQ = 'Analysis Sequence Number';
run;

/********************************************************************************
* Step 10: Add position and location
********************************************************************************/

data advs_pos;
    set advs_seq;

    /* Analysis position */
    length APOS $40;
    APOS = VSPOS;

    /* Analysis location */
    length ALOC $40;
    ALOC = VSLOC;

    label APOS = 'Analysis Position'
          ALOC = 'Analysis Location';
run;

/********************************************************************************
* Step 11: Create derived parameters
********************************************************************************/

/* First, output the original records */
data advs_orig;
    set advs_pos;
    output;
run;

/* Derive Mean Arterial Pressure (MAP) */
/* MAP = (SBP + 2*DBP) / 3 */
proc sort data=advs_orig;
    by USUBJID AVISITN ADY;
run;

proc transpose data=advs_orig(where=(PARAMCD in ('SYSBP' 'DIABP')))
               out=bp_wide prefix=BP_;
    by USUBJID AVISITN ADY AVISIT ADT ABLFL TRTA TRTAN;
    id PARAMCD;
    var AVAL;
run;

data map_records;
    set bp_wide;
    where BP_SYSBP ne . and BP_DIABP ne .;

    length PARAMCD $8 PARAM $200 AVALU $20;
    PARAMCD = 'MAP';
    PARAM = 'Mean Arterial Pressure';
    AVAL = (BP_SYSBP + 2 * BP_DIABP) / 3;
    AVALC = put(AVAL, 8.1);
    AVALU = 'mmHg';

    /* Calculate baseline MAP if baseline flag set */
    if ABLFL = 'Y' then BASE = AVAL;

    /* Note: CHG will be calculated later after merging baseline */

    drop BP_SYSBP BP_DIABP _NAME_;
run;

/* Derive BMI from Weight and Height */
/* BMI = Weight (kg) / (Height (m))^2 */
proc transpose data=advs_orig(where=(PARAMCD in ('WEIGHT' 'HEIGHT')))
               out=bmi_wide prefix=VAL_;
    by USUBJID AVISITN ADY AVISIT ADT ABLFL TRTA TRTAN;
    id PARAMCD;
    var AVAL;
run;

data bmi_records;
    set bmi_wide;
    where VAL_WEIGHT ne . and VAL_HEIGHT ne .;

    length PARAMCD $8 PARAM $200 AVALU $20;
    PARAMCD = 'BMI';
    PARAM = 'Body Mass Index';

    /* Convert height from cm to meters */
    _height_m = VAL_HEIGHT / 100;
    AVAL = VAL_WEIGHT / (_height_m ** 2);
    AVALC = put(AVAL, 8.2);
    AVALU = 'kg/m2';

    /* Calculate baseline BMI if baseline flag set */
    if ABLFL = 'Y' then BASE = AVAL;

    drop VAL_WEIGHT VAL_HEIGHT _height_m _NAME_;
run;

/* Combine original and derived records */
data advs_combined;
    set advs_orig map_records bmi_records;
run;

/* Re-sort and recalculate baseline for derived parameters */
proc sort data=advs_combined;
    by USUBJID PARAMCD AVISITN ADY;
run;

data advs_base_updated;
    set advs_combined;
    by USUBJID PARAMCD;

    retain _base;

    if first.PARAMCD then _base = .;

    if ABLFL = 'Y' and AVAL ne . then _base = AVAL;

    if BASE = . then BASE = _base;

    drop _base;
run;

/* Recalculate change from baseline for all records */
%derive_chg_pchg(inds=advs_base_updated, outds=advs_der,
                 aval=AVAL, base=BASE, chg=CHG, pchg=PCHG);

/********************************************************************************
* Step 12: Derive criteria flags for vital signs
********************************************************************************/

data advs_crit;
    set advs_der;

    /* Criterion 1: Hypertension (SBP >= 140 or DBP >= 90) */
    length CRIT1 $40 CRIT1FL $1;
    CRIT1 = ''; CRIT1FL = 'N';

    if PARAMCD = 'SYSBP' and AVAL >= 140 then do;
        CRIT1 = 'Systolic Hypertension';
        CRIT1FL = 'Y';
    end;
    else if PARAMCD = 'DIABP' and AVAL >= 90 then do;
        CRIT1 = 'Diastolic Hypertension';
        CRIT1FL = 'Y';
    end;

    /* Criterion 2: Tachycardia (HR > 100) */
    length CRIT2 $40 CRIT2FL $1;
    CRIT2 = ''; CRIT2FL = 'N';

    if PARAMCD = 'HR' and AVAL > 100 then do;
        CRIT2 = 'Tachycardia';
        CRIT2FL = 'Y';
    end;

    /* Criterion 3: Fever (Temp > 38.0 C) */
    length CRIT3 $40 CRIT3FL $1;
    CRIT3 = ''; CRIT3FL = 'N';

    if PARAMCD = 'TEMP' and AVAL > 38.0 then do;
        CRIT3 = 'Fever';
        CRIT3FL = 'Y';
    end;

    label CRIT1 = 'Analysis Criterion 1'
          CRIT1FL = 'Criterion 1 Evaluation Result Flag'
          CRIT2 = 'Analysis Criterion 2'
          CRIT2FL = 'Criterion 2 Evaluation Result Flag'
          CRIT3 = 'Analysis Criterion 3'
          CRIT3FL = 'Criterion 3 Evaluation Result Flag';
run;

/********************************************************************************
* Step 13: Re-derive sequence numbers after adding derived parameters
********************************************************************************/

proc sort data=advs_crit;
    by STUDYID USUBJID PARAMCD AVISITN ADY;
run;

data advs_seq2;
    set advs_crit;
    by STUDYID USUBJID PARAMCD;

    if first.PARAMCD then ASEQ = 0;
    ASEQ + 1;
run;

/********************************************************************************
* Step 14: Create final ADVS dataset
********************************************************************************/

data advs;
    set advs_seq2;

    /* Keep relevant variables in proper order */
    keep STUDYID USUBJID ASEQ
         PARAMCD PARAM
         AVAL AVALC AVALU BASE CHG PCHG
         ADT ADY AVISIT AVISITN
         APOS ALOC
         TRTA TRTAN
         ABLFL
         CRIT1 CRIT1FL CRIT2 CRIT2FL CRIT3 CRIT3FL;

    label STUDYID = 'Study Identifier'
          USUBJID = 'Unique Subject Identifier';
run;

/* Sort dataset */
proc sort data=advs;
    by STUDYID USUBJID PARAMCD AVISITN ADY;
run;

/********************************************************************************
* Step 15: Quality checks and reports
********************************************************************************/

/* Check for duplicates */
%check_duplicates(inds=advs, key_vars=STUDYID USUBJID PARAMCD AVISITN ADY);

/* Summary statistics by parameter and visit */
proc means data=advs n mean std min max;
    where ABLFL ne 'Y';
    var AVAL CHG;
    class PARAMCD AVISIT TRTA;
    title 'ADVS: Summary Statistics by Parameter, Visit, and Treatment';
run;

/* Baseline summary */
proc means data=advs n mean std min max;
    where ABLFL = 'Y';
    var BASE;
    class PARAMCD TRTA;
    title 'ADVS: Baseline Summary by Parameter and Treatment';
run;

/* Criteria flags summary */
proc freq data=advs;
    where CRIT1FL = 'Y' or CRIT2FL = 'Y' or CRIT3FL = 'Y';
    tables (CRIT1 CRIT2 CRIT3)*TRTA / nocum nopercent;
    title 'ADVS: Criteria Flags by Treatment';
run;

proc print data=advs(obs=10);
    title 'ADVS Dataset - First 10 Records';
run;

proc contents data=advs varnum;
    title 'ADVS Dataset Contents';
run;

/* Output message */
%put NOTE: ADVS dataset created successfully;
%put NOTE: Total vital signs records: %sysfunc(countobs(advs));
