/********************************************************************************
* Program: adae.sas
* Purpose: Create ADAE (Adverse Events Analysis Dataset)
* Author: ADaM Pipeline
* Date: 2025-11-23
* Input: SDTM AE, ADSL
* Output: ADaM ADAE dataset
* Description:
*   ADAE contains one record per adverse event occurrence. It includes
*   treatment-emergent flags, severity grades, and relatedness assessments.
********************************************************************************/

/* Load macro library */
%include "codes/adam_macros.sas";

/********************************************************************************
* Step 1: Read input datasets
********************************************************************************/

data ae_in;
    set ae;
run;

data adsl_in;
    set adsl;
    keep STUDYID USUBJID TRTSDT TRTEDT SAFFL TRTA TRTAN;
run;

/********************************************************************************
* Step 2: Merge AE with ADSL
********************************************************************************/

proc sort data=ae_in; by USUBJID; run;
proc sort data=adsl_in; by USUBJID; run;

data adae_merge;
    merge ae_in(in=a) adsl_in(in=b);
    by USUBJID;
    if a and b; /* Keep only subjects in both datasets */

    /* Only include subjects in safety population */
    if SAFFL = 'Y';
run;

/********************************************************************************
* Step 3: Derive analysis dates
********************************************************************************/

data adae_dates;
    set adae_merge;

    /* Convert character dates to numeric */
    length ASTDT AENDT 8;
    format ASTDT AENDT yymmdd10.;

    if AESTDTC ne '' then ASTDT = input(AESTDTC, yymmdd10.);
    if AEENDTC ne '' then AENDT = input(AEENDTC, yymmdd10.);

    /* Analysis dates */
    length ADT 8;
    format ADT yymmdd10.;
    ADT = ASTDT; /* Use start date as analysis date */

    label ASTDT = 'Analysis Start Date'
          AENDT = 'Analysis End Date'
          ADT = 'Analysis Date';
run;

/********************************************************************************
* Step 4: Derive study days
********************************************************************************/

%derive_studyday(inds=adae_dates, outds=adae_days,
                 refdate=RFSTDTC, anadate=AESTDTC, studyday=ASTDY);

/* Also derive end study day */
data adae_days;
    set adae_days;

    /* End study day */
    length AENDY 8;
    if AEENDTC ne '' and RFSTDTC ne '' then do;
        _refdt = input(RFSTDTC, yymmdd10.);
        _enddt = input(AEENDTC, yymmdd10.);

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
* Step 5: Derive treatment-emergent flag
********************************************************************************/

data adae_teae;
    set adae_days;

    /* Treatment-Emergent Adverse Event Flag */
    length TRTEMFL $1 AOCC01FL $1;

    /* TEAE: AE started on or after first dose and no later than 30 days after last dose */
    if ASTDT ne . and TRTSDT ne . then do;
        if ASTDT >= TRTSDT then do;
            if TRTEDT ne . then do;
                if ASTDT <= (TRTEDT + 30) then TRTEMFL = 'Y';
                else TRTEMFL = 'N';
            end;
            else TRTEMFL = 'Y';
        end;
        else TRTEMFL = 'N';
    end;
    else TRTEMFL = '';

    /* All Occurrence Flag (used for counting) */
    if TRTEMFL = 'Y' then AOCC01FL = 'Y';
    else AOCC01FL = '';

    label TRTEMFL = 'Treatment Emergent Analysis Flag'
          AOCC01FL = 'First Occurrence Flag';
run;

/********************************************************************************
* Step 6: Derive severity variables
********************************************************************************/

data adae_sev;
    set adae_teae;

    /* Analysis severity */
    length ASEV $20 ASEVN 8;
    ASEV = AESEV;

    /* Numeric severity */
    if upcase(ASEV) = 'MILD' then ASEVN = 1;
    else if upcase(ASEV) = 'MODERATE' then ASEVN = 2;
    else if upcase(ASEV) = 'SEVERE' then ASEVN = 3;
    else ASEVN = .;

    /* Toxicity grade */
    length ATOXGR $2 ATOXGRN 8;
    ATOXGR = AETOXGR;
    ATOXGRN = input(AETOXGR, ?? 8.);

    /* Maximum toxicity grade flag */
    length AOCCMAXFL $1;
    AOCCMAXFL = ''; /* Will be derived in next step */

    label ASEV = 'Analysis Severity'
          ASEVN = 'Analysis Severity (N)'
          ATOXGR = 'Analysis Toxicity Grade'
          ATOXGRN = 'Analysis Toxicity Grade (N)'
          AOCCMAXFL = 'Maximum Occurrence Flag';
run;

/********************************************************************************
* Step 7: Derive worst/maximum flags
********************************************************************************/

/* Worst severity per subject and preferred term */
%derive_worst_flag(inds=adae_sev, outds=adae_worst,
                   by_vars=USUBJID AEDECOD, sev_var=ASEV, worst_flag=AOCCMAXFL);

/* First occurrence per preferred term */
proc sort data=adae_worst;
    by USUBJID AEDECOD ASTDT;
run;

data adae_flags;
    set adae_worst;
    by USUBJID AEDECOD;

    length AOCCIFL $1;
    if first.AEDECOD then AOCCIFL = 'Y';
    else AOCCIFL = '';

    label AOCCIFL = 'Initial Occurrence Flag';
run;

/********************************************************************************
* Step 8: Derive relatedness and seriousness
********************************************************************************/

data adae_rel;
    set adae_flags;

    /* Analysis relatedness */
    length AREL $20 ARELN 8;
    AREL = AEREL;

    /* Related flag - RELATED if PROBABLE or POSSIBLE */
    length ARELFL $1;
    if upcase(AREL) in ('PROBABLE' 'POSSIBLE' 'RELATED') then do;
        ARELFL = 'Y';
        ARELN = 1;
    end;
    else if AREL ne '' then do;
        ARELFL = 'N';
        ARELN = 0;
    end;
    else do;
        ARELFL = '';
        ARELN = .;
    end;

    /* Analysis serious flag */
    length AESER $1 ASERN 8;
    AESER = upcase(strip(AESER));
    if AESER = 'Y' then ASERN = 1;
    else if AESER = 'N' then ASERN = 0;
    else ASERN = .;

    /* Analysis action taken */
    length AACN $50;
    AACN = AEACN;

    /* Analysis outcome */
    length AOUT $50;
    AOUT = AEOUT;

    label AREL = 'Analysis Causality'
          ARELN = 'Analysis Causality (N)'
          ARELFL = 'Analysis Causality Flag'
          ASERN = 'Analysis Serious Event Flag (N)'
          AACN = 'Analysis Action Taken'
          AOUT = 'Analysis Outcome';
run;

/********************************************************************************
* Step 9: Derive duration
********************************************************************************/

data adae_dur;
    set adae_rel;

    /* Duration of adverse event */
    length ADURN 8;
    if ASTDT ne . and AENDT ne . then
        ADURN = AENDT - ASTDT + 1;
    else
        ADURN = .;

    label ADURN = 'Analysis Duration (N)';
run;

/********************************************************************************
* Step 10: Derive System Organ Class and Preferred Term
********************************************************************************/

data adae_soc;
    set adae_dur;

    /* Analysis SOC and PT */
    length ASOC $200 ASOCCD $20 APT $200 APTCD $20;

    ASOC = AESOC;
    ASOCCD = AESOCCD;
    APT = AEDECOD;
    APTCD = AEPTCD;

    /* Higher level terms */
    length AHLT $200 AHLTCD $20;
    AHLT = AEHLT;
    AHLTCD = AEHLTCD;

    label ASOC = 'Analysis System Organ Class'
          ASOCCD = 'Analysis System Organ Class Code'
          APT = 'Analysis Preferred Term'
          APTCD = 'Analysis Preferred Term Code'
          AHLT = 'Analysis High Level Term'
          AHLTCD = 'Analysis High Level Term Code';
run;

/********************************************************************************
* Step 11: Create final ADAE dataset
********************************************************************************/

data adae;
    set adae_soc;

    /* Keep relevant variables in proper order */
    keep STUDYID USUBJID AESEQ
         TRTA TRTAN
         ASTDT AENDT ADT ASTDY AENDY ADY
         ASOC ASOCCD AHLT AHLTCD APT APTCD
         AETERM
         ASEV ASEVN ATOXGR ATOXGRN
         AESER ASERN AREL ARELN ARELFL
         AACN AOUT
         ADURN
         TRTEMFL AOCC01FL AOCCIFL AOCCMAXFL
         AESCONG AESDISAB AESDTH AESHOSP AESMIE;

    label STUDYID = 'Study Identifier'
          USUBJID = 'Unique Subject Identifier'
          AESEQ = 'Sequence Number';
run;

/* Sort dataset */
proc sort data=adae;
    by STUDYID USUBJID ASTDT AESEQ;
run;

/********************************************************************************
* Step 12: Quality checks and reports
********************************************************************************/

/* Check for duplicates */
%check_duplicates(inds=adae, key_vars=STUDYID USUBJID AESEQ);

/* Summary tables */
proc freq data=adae;
    where TRTEMFL = 'Y';
    tables APT*TRTA / nocum nopercent;
    title 'ADAE: Treatment-Emergent AEs by Preferred Term and Treatment';
run;

proc freq data=adae;
    where TRTEMFL = 'Y' and AOCCIFL = 'Y';
    tables ASEV*TRTA / nocum nopercent;
    title 'ADAE: TEAE Severity by Treatment (First Occurrence Only)';
run;

proc freq data=adae;
    where TRTEMFL = 'Y' and AESER = 'Y';
    tables APT*TRTA / nocum nopercent;
    title 'ADAE: Serious TEAEs by Preferred Term and Treatment';
run;

proc print data=adae(obs=5);
    title 'ADAE Dataset - First 5 Records';
run;

proc contents data=adae varnum;
    title 'ADAE Dataset Contents';
run;

/* Output message */
%put NOTE: ADAE dataset created successfully;
%put NOTE: Total AE records: %sysfunc(countobs(adae));
