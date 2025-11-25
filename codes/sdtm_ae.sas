/******************************************************************************
 * Program: sdtm_ae.sas
 * Purpose: Create SDTM Adverse Events (AE) domain
 * Author: SDTM Development Team
 * Date: 2025-11-06
 *
 * Description: Transforms raw adverse events data to SDTM AE domain
 *
 * SDTM AE Domain - Key Variables:
 * - STUDYID: Study Identifier
 * - DOMAIN: Domain Abbreviation (AE)
 * - USUBJID: Unique Subject Identifier
 * - AESEQ: Sequence Number
 * - AETERM: Reported Term for the Adverse Event
 * - AEDECOD: Dictionary-Derived Term
 * - AEBODSYS: Body System or Organ Class
 * - AESEV: Severity/Intensity
 * - AESER: Serious Event
 * - AEREL: Causality
 * - AEACN: Action Taken with Study Treatment
 * - AEOUT: Outcome of Adverse Event
 * - AESTDTC: Start Date/Time of Adverse Event
 * - AEENDTC: End Date/Time of Adverse Event
 * - AESTDY: Study Day of Start of Adverse Event
 * - AEENDY: Study Day of End of Adverse Event
 ******************************************************************************/

/* Include macro library */
%include "/home/user/SDTM/codes/macro_library.sas";

/* Set up library references */
%set_libnames(root_path=/home/user/SDTM);

%log_process_start(process_name=SDTM AE Domain Creation);

/******************************************************************************
 * Step 1: Create base AE dataset with USUBJID from DM
 ******************************************************************************/
proc sql;
    create table ae_base as
    select
        dm.STUDYID,
        dm.USUBJID,
        ae.*
    from raw.adverse_events as ae
    left join sdtm.dm as dm
        on ae.SITEID = input(dm.SITEID, 3.)
        and ae.SUBJID = input(substr(dm.SUBJID, 4, 5), 5.);
quit;

/******************************************************************************
 * Step 2: Create SDTM AE dataset
 ******************************************************************************/
data sdtm.ae;
    set ae_base;

    /* Domain */
    %assign_domain(domain=AE);

    /* Adverse event term */
    length AETERM $200;
    AETERM = propcase(AETERM);

    /* Dictionary-derived term (in real study, use MedDRA) */
    length AEDECOD $200;
    AEDECOD = upcase(AETERM);

    /* Modified term - same as reported term for this example */
    length AEMODIFY $200;
    AEMODIFY = AETERM;

    /* Lower level term (LLT) - would come from MedDRA */
    length AELLT $200;
    AELLT = AEDECOD;

    /* Preferred term (PT) - would come from MedDRA */
    length AEPTCD $8;
    AEPTCD = '';

    /* High level term (HLT) - would come from MedDRA */
    length AEHLT $200;
    AEHLT = '';

    /* Body system/organ class - simplified mapping */
    length AEBODSYS $200;
    select (upcase(AETERM));
        when ('HEADACHE', 'DIZZINESS', 'INSOMNIA', 'ANXIETY')
            AEBODSYS = 'NERVOUS SYSTEM DISORDERS';
        when ('NAUSEA', 'VOMITING', 'DIARRHEA', 'CONSTIPATION')
            AEBODSYS = 'GASTROINTESTINAL DISORDERS';
        when ('FATIGUE')
            AEBODSYS = 'GENERAL DISORDERS AND ADMINISTRATION SITE CONDITIONS';
        when ('UPPER RESPIRATORY INFECTION', 'COUGH')
            AEBODSYS = 'RESPIRATORY, THORACIC AND MEDIASTINAL DISORDERS';
        when ('BACK PAIN', 'MUSCLE PAIN')
            AEBODSYS = 'MUSCULOSKELETAL AND CONNECTIVE TISSUE DISORDERS';
        when ('RASH')
            AEBODSYS = 'SKIN AND SUBCUTANEOUS TISSUE DISORDERS';
        when ('FEVER')
            AEBODSYS = 'INFECTIONS AND INFESTATIONS';
        otherwise
            AEBODSYS = 'GENERAL DISORDERS AND ADMINISTRATION SITE CONDITIONS';
    end;

    /* System organ class code */
    length AESOC $200;
    AESOC = AEBODSYS;

    /* Severity/Intensity */
    length AESEV $20;
    AESEV = upcase(AESEV);

    /* Serious event flag */
    length AESER $1;
    if AESEV = 'SEVERE' and rand('uniform') < 0.3 then AESER = 'Y';
    else AESER = 'N';

    /* Serious event criteria */
    length AESCAN $200 AESCONG $200 AESDISAB $200 AESDTH $200
           AESHOSP $200 AESLIFE $200 AESMIE $200 AESOD $200;
    if AESER = 'Y' then do;
        if rand('uniform') < 0.5 then AESHOSP = 'Y';
        else AESHOSP = 'N';
        AESCONG = 'N';
        AESDISAB = 'N';
        AESDTH = 'N';
        AESLIFE = 'N';
        AESMIE = 'N';
    end;

    /* Causality */
    length AEREL $20;
    AEREL = upcase(AEREL);

    /* Pattern for causality */
    length AEPATT $40;
    AEPATT = '';

    /* Action taken with study treatment */
    length AEACN $40;
    AEACN = upcase(AEACN);

    /* Action taken - other */
    length AEACNOTH $200;
    AEACNOTH = '';

    /* Concomitant/additional treatment */
    length AECONTRT $200;
    if AESEV in ('MODERATE', 'SEVERE') then AECONTRT = 'Y';
    else AECONTRT = 'N';

    /* Outcome */
    length AEOUT $40;
    AEOUT = upcase(AEOUT);

    /* Start date/time - ISO 8601 format */
    length AESTDTC $10;
    AESTDTC = put(AESTDT, yymmdd10.);

    /* End date/time - ISO 8601 format */
    length AEENDTC $10;
    if not missing(AEENDT) then AEENDTC = put(AEENDT, yymmdd10.);
    else AEENDTC = '';

    /* Ongoing flag */
    length AEONGO $1;
    if missing(AEENDTC) then AEONGO = 'Y';
    else AEONGO = 'N';

    /* Calculate study day of start */
    if not missing(AESTDTC) then do;
        _rfstdt = input(scan(dm.RFSTDTC, 1, 'T'), yymmdd10.);
        _aestdt = input(AESTDTC, yymmdd10.);
        AESTDY = _aestdt - _rfstdt;
        if AESTDY >= 0 then AESTDY = AESTDY + 1;
    end;

    /* Calculate study day of end */
    if not missing(AEENDTC) then do;
        _rfstdt = input(scan(dm.RFSTDTC, 1, 'T'), yymmdd10.);
        _aeendt = input(AEENDTC, yymmdd10.);
        AEENDY = _aeendt - _rfstdt;
        if AEENDY >= 0 then AEENDY = AEENDY + 1;
    end;

    /* Duration of AE in days */
    if not missing(AESTDTC) and not missing(AEENDTC) then do;
        AEDUR = input(AEENDTC, yymmdd10.) - input(AESTDTC, yymmdd10.) + 1;
    end;

    /* Toxicity grade (CTCAE) - map from severity */
    if AESEV = 'MILD' then AETOXGR = '1';
    else if AESEV = 'MODERATE' then AETOXGR = '2';
    else if AESEV = 'SEVERE' then AETOXGR = '3';

    /* Pre-treatment flag */
    length AEPATT $40;
    if AESTDY < 1 then AEPATT = 'PRE-TREATMENT';
    else AEPATT = '';

    /* Keep SDTM variables */
    keep
        STUDYID DOMAIN USUBJID AESEQ AETERM AEMODIFY AEDECOD
        AELLT AELLTCD AEPTCD AEHLT AEHLTCD AEBODSYS AEBDSYCD
        AESOC AESOCCD AESEV AESER AESCAN AESCONG AESDISAB AESDTH
        AESHOSP AESLIFE AESMIE AESOD AEREL AERELNST AEPATT
        AEACN AEACNOTH AEACNDEV AECONTRT AEOUT AESTDTC AEENDTC
        AESTDY AEENDY AEDUR AEONGO AETOXGR;

    /* Merge with DM to get RFSTDTC */
    if _N_ = 1 then do;
        declare hash dm_hash(dataset: "sdtm.dm");
        dm_hash.defineKey("USUBJID");
        dm_hash.defineData("RFSTDTC");
        dm_hash.defineDone();
        call missing(of RFSTDTC);
    end;

    rc = dm_hash.find();

    drop rc _rfstdt _aestdt _aeendt;
run;

/******************************************************************************
 * Step 3: Apply variable attributes
 ******************************************************************************/
proc datasets library=sdtm nolist;
    modify ae;
    label
        STUDYID = "Study Identifier"
        DOMAIN = "Domain Abbreviation"
        USUBJID = "Unique Subject Identifier"
        AESEQ = "Sequence Number"
        AETERM = "Reported Term for the Adverse Event"
        AEMODIFY = "Modified Reported Term"
        AEDECOD = "Dictionary-Derived Term"
        AELLT = "Lowest Level Term"
        AELLTCD = "Lowest Level Term Code"
        AEPTCD = "Preferred Term Code"
        AEHLT = "High Level Term"
        AEHLTCD = "High Level Term Code"
        AEBODSYS = "Body System or Organ Class"
        AEBDSYCD = "Body System or Organ Class Code"
        AESOC = "Primary System Organ Class"
        AESOCCD = "Primary System Organ Class Code"
        AESEV = "Severity/Intensity"
        AESER = "Serious Event"
        AESCAN = "Serious Event, Congenital Anomaly or Birth Defect"
        AESCONG = "Serious Event, Congenital Anomaly"
        AESDISAB = "Serious Event, Persist or Signif Disability/Incapacity"
        AESDTH = "Serious Event, Results in Death"
        AESHOSP = "Serious Event, Requires or Prolongs Hospitalization"
        AESLIFE = "Serious Event, Is Life Threatening"
        AESMIE = "Serious Event, Other Medically Important Event"
        AESOD = "Serious Event, Suspected Overdose"
        AEREL = "Causality"
        AERELNST = "Causality, Not Related"
        AEPATT = "Pattern of Adverse Event"
        AEACN = "Action Taken with Study Treatment"
        AEACNOTH = "Other Action Taken"
        AEACNDEV = "Action Taken with Device"
        AECONTRT = "Concomitant or Additional Treatment Given"
        AEOUT = "Outcome of Adverse Event"
        AESTDTC = "Start Date/Time of Adverse Event"
        AEENDTC = "End Date/Time of Adverse Event"
        AESTDY = "Study Day of Start of Adverse Event"
        AEENDY = "Study Day of End of Adverse Event"
        AEDUR = "Duration of Adverse Event (Days)"
        AEONGO = "Ongoing Adverse Event"
        AETOXGR = "Toxicity Grade";
quit;

/******************************************************************************
 * Step 4: Sort by USUBJID and AESEQ
 ******************************************************************************/
%sort_sdtm(inds=sdtm.ae, outds=sdtm.ae, sortkeys=USUBJID AESEQ);

/******************************************************************************
 * Step 5: Generate summary report
 ******************************************************************************/
title 'SDTM AE Domain Summary';

proc freq data=sdtm.ae;
    tables AESEV AESER AEREL AEOUT AEACN / missing;
run;

proc freq data=sdtm.ae order=freq;
    tables AEBODSYS AEDECOD / missing;
run;

proc means data=sdtm.ae n nmiss min max mean median;
    var AESTDY AEENDY AEDUR;
run;

/* Count AEs by subject */
proc sql;
    title 'Adverse Events per Subject';
    create table ae_counts as
    select
        USUBJID,
        count(*) as AE_Count,
        sum(case when AESER = 'Y' then 1 else 0 end) as SAE_Count
    from sdtm.ae
    group by USUBJID
    order by AE_Count desc;

    select
        mean(AE_Count) as Mean_AE_per_Subject,
        max(AE_Count) as Max_AE_per_Subject,
        sum(SAE_Count) as Total_SAEs
    from ae_counts;
quit;

title;

%log_process_end(process_name=SDTM AE Domain Creation);

/******************************************************************************
 * End of sdtm_ae.sas
 ******************************************************************************/
