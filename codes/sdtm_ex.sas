/******************************************************************************
 * Program: sdtm_ex.sas
 * Purpose: Create SDTM Exposure (EX) domain
 * Author: SDTM Development Team
 * Date: 2025-11-06
 *
 * Description: Transforms raw drug exposure data to SDTM EX domain
 *
 * SDTM EX Domain - Key Variables:
 * - STUDYID: Study Identifier
 * - DOMAIN: Domain Abbreviation (EX)
 * - USUBJID: Unique Subject Identifier
 * - EXSEQ: Sequence Number
 * - EXTRT: Name of Treatment
 * - EXCAT: Category for Treatment
 * - EXDOSE: Dose
 * - EXDOSU: Dose Units
 * - EXDOSFRM: Dose Form
 * - EXDOSFRQ: Dosing Frequency per Interval
 * - EXROUTE: Route of Administration
 * - EXSTDTC: Start Date/Time of Treatment
 * - EXENDTC: End Date/Time of Treatment
 * - EXSTDY: Study Day of Start of Treatment
 * - EXENDY: Study Day of End of Treatment
 * - EXDUR: Duration of Treatment
 * - EPOCH: Epoch
 ******************************************************************************/

/* Include macro library */
%include "/home/user/SDTM/codes/macro_library.sas";

/* Set up library references */
%set_libnames(root_path=/home/user/SDTM);

%log_process_start(process_name=SDTM EX Domain Creation);

/******************************************************************************
 * Step 1: Create base EX dataset with USUBJID from DM
 ******************************************************************************/
proc sql;
    create table ex_base as
    select
        dm.STUDYID,
        dm.USUBJID,
        dm.ARMCD,
        ex.*
    from raw.drug_exposure as ex
    left join sdtm.dm as dm
        on ex.SITEID = input(dm.SITEID, 3.)
        and ex.SUBJID = input(substr(dm.SUBJID, 4, 5), 5.);
quit;

/******************************************************************************
 * Step 2: Create SDTM EX dataset
 ******************************************************************************/
data sdtm.ex;
    set ex_base;

    /* Domain */
    %assign_domain(domain=EX);

    /* Sequence number - one exposure record per subject in this example */
    EXSEQ = 1;

    /* Treatment name */
    length EXTRT $200;
    EXTRT = propcase(EXTRT);

    /* Treatment short name */
    length EXTRTN $8;
    if upcase(EXTRT) contains 'PLACEBO' then EXTRTN = 'PLACEBO';
    else if upcase(EXTRT) contains 'TREATMENT' then EXTRTN = 'TRT_A';
    else EXTRTN = '';

    /* Category */
    length EXCAT $40;
    EXCAT = 'STUDY TREATMENT';

    /* Subcategory */
    length EXSCAT $40;
    EXSCAT = '';

    /* Dose */
    /* Already in raw data */

    /* Dose units */
    length EXDOSU $40;
    EXDOSU = strip(EXDOSU);

    /* Dose form */
    length EXDOSFRM $40;
    EXDOSFRM = 'TABLET';

    /* Dosing frequency */
    length EXDOSFRQ $20;
    EXDOSFRQ = upcase(EXDOSFRQ);

    /* Total daily dose */
    if EXDOSFRQ = 'QD' then EXTOTDOS = EXDOSE;
    else if EXDOSFRQ = 'BID' then EXTOTDOS = EXDOSE * 2;
    else if EXDOSFRQ = 'TID' then EXTOTDOS = EXDOSE * 3;
    else EXTOTDOS = .;

    /* Dose frequency unit */
    length EXDOSFRQU $40;
    if EXDOSFRQ in ('QD', 'BID', 'TID') then EXDOSFRQU = 'DAILY';
    else EXDOSFRQU = '';

    /* Route of administration */
    length EXROUTE $40;
    EXROUTE = upcase(EXROUTE);

    /* Lot number */
    length EXLOT $20;
    EXLOT = compress('LOT' || put(rand('integer', 999), z3.));

    /* Location */
    length EXLOC $40;
    EXLOC = '';

    /* Planned dose */
    EXDOSE_PLAN = EXDOSE;

    /* Start date/time - ISO 8601 format */
    length EXSTDTC $10;
    EXSTDTC = put(EXSTDT, yymmdd10.);

    /* End date/time - ISO 8601 format */
    length EXENDTC $10;
    if not missing(EXENDT) then EXENDTC = put(EXENDT, yymmdd10.);
    else EXENDTC = '';

    /* Ongoing flag - from raw data */
    length EXONGO $1;
    EXONGO = upcase(EXONGO);

    /* Calculate study day of start */
    if not missing(EXSTDTC) then do;
        if _N_ = 1 then do;
            declare hash dm_hash(dataset: "sdtm.dm");
            dm_hash.defineKey("USUBJID");
            dm_hash.defineData("RFSTDTC");
            dm_hash.defineDone();
            call missing(of RFSTDTC);
        end;

        rc = dm_hash.find();

        _rfstdt = input(scan(RFSTDTC, 1, 'T'), yymmdd10.);
        _exstdt = input(EXSTDTC, yymmdd10.);
        EXSTDY = _exstdt - _rfstdt;
        if EXSTDY >= 0 then EXSTDY = EXSTDY + 1;
    end;

    /* Calculate study day of end */
    if not missing(EXENDTC) then do;
        _rfstdt = input(scan(RFSTDTC, 1, 'T'), yymmdd10.);
        _exendt = input(EXENDTC, yymmdd10.);
        EXENDY = _exendt - _rfstdt;
        if EXENDY >= 0 then EXENDY = EXENDY + 1;
    end;

    /* Duration of treatment */
    if not missing(EXSTDTC) and not missing(EXENDTC) then do;
        EXDUR = input(EXENDTC, yymmdd10.) - input(EXSTDTC, yymmdd10.) + 1;
    end;

    /* Epoch */
    length EPOCH $40;
    EPOCH = 'TREATMENT';

    /* Study treatment flag */
    length EXSTFL $1;
    EXSTFL = 'Y';

    /* Visit information - not applicable for exposure */
    length VISIT $40;
    VISIT = '';
    VISITNUM = .;

    /* Adjustment flag */
    length EXADJ $1;
    EXADJ = '';

    /* Reason for adjustment */
    length EXADJR $200;
    EXADJR = '';

    /* Keep SDTM variables */
    keep
        STUDYID DOMAIN USUBJID EXSEQ EXTRT EXTRTN EXCAT EXSCAT
        EXDOSE EXDOSU EXDOSFRM EXDOSFRQ EXDOSFRQU EXTOTDOS
        EXROUTE EXLOT EXLOC EXADJ EXADJR
        VISIT VISITNUM EXSTDTC EXENDTC EXSTDY EXENDY EXDUR
        EXONGO EPOCH EXSTFL;

    drop rc _rfstdt _exstdt _exendt RFSTDTC ARMCD EXDOSE_PLAN;
run;

/******************************************************************************
 * Step 3: Apply variable attributes
 ******************************************************************************/
proc datasets library=sdtm nolist;
    modify ex;
    label
        STUDYID = "Study Identifier"
        DOMAIN = "Domain Abbreviation"
        USUBJID = "Unique Subject Identifier"
        EXSEQ = "Sequence Number"
        EXTRT = "Name of Treatment"
        EXTRTN = "Treatment Short Name"
        EXCAT = "Category for Treatment"
        EXSCAT = "Subcategory for Treatment"
        EXDOSE = "Dose"
        EXDOSU = "Dose Units"
        EXDOSFRM = "Dose Form"
        EXDOSFRQ = "Dosing Frequency per Interval"
        EXDOSFRQU = "Dosing Frequency Unit"
        EXTOTDOS = "Total Daily Dose"
        EXROUTE = "Route of Administration"
        EXLOT = "Lot Number"
        EXLOC = "Location of Dose Administration"
        EXADJ = "Dose Adjusted"
        EXADJR = "Reason for Dose Adjustment"
        VISIT = "Visit Name"
        VISITNUM = "Visit Number"
        EXSTDTC = "Start Date/Time of Treatment"
        EXENDTC = "End Date/Time of Treatment"
        EXSTDY = "Study Day of Start of Treatment"
        EXENDY = "Study Day of End of Treatment"
        EXDUR = "Duration of Treatment (Days)"
        EXONGO = "Ongoing Treatment"
        EPOCH = "Epoch"
        EXSTFL = "Study Treatment Flag";
quit;

/******************************************************************************
 * Step 4: Sort by USUBJID and EXSEQ
 ******************************************************************************/
%sort_sdtm(inds=sdtm.ex, outds=sdtm.ex, sortkeys=USUBJID EXSEQ);

/******************************************************************************
 * Step 5: Generate summary report
 ******************************************************************************/
title 'SDTM EX Domain Summary';

proc freq data=sdtm.ex;
    tables EXTRT EXDOSFRQ EXROUTE EXONGO / missing;
run;

proc means data=sdtm.ex n nmiss min max mean median;
    class EXTRT;
    var EXDOSE EXSTDY EXENDY EXDUR;
run;

/* Treatment exposure summary */
proc sql;
    title2 'Treatment Exposure Summary';
    select
        EXTRT,
        count(*) as N_Subjects,
        mean(EXDUR) as Mean_Duration format=8.1,
        median(EXDUR) as Median_Duration format=8.1,
        min(EXDUR) as Min_Duration,
        max(EXDUR) as Max_Duration,
        sum(case when EXONGO = 'Y' then 1 else 0 end) as N_Ongoing
    from sdtm.ex
    group by EXTRT
    order by EXTRT;
quit;

/* Dose distribution */
proc freq data=sdtm.ex;
    tables EXTRT * EXDOSE / missing nocol nopercent;
    title2 'Dose Distribution by Treatment';
run;

title;

%log_process_end(process_name=SDTM EX Domain Creation);

/******************************************************************************
 * End of sdtm_ex.sas
 ******************************************************************************/
