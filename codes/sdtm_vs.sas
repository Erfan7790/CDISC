/******************************************************************************
 * Program: sdtm_vs.sas
 * Purpose: Create SDTM Vital Signs (VS) domain
 * Author: SDTM Development Team
 * Date: 2025-11-06
 *
 * Description: Transforms raw vital signs data to SDTM VS domain
 *
 * SDTM VS Domain - Key Variables:
 * - STUDYID: Study Identifier
 * - DOMAIN: Domain Abbreviation (VS)
 * - USUBJID: Unique Subject Identifier
 * - VSSEQ: Sequence Number
 * - VSTESTCD: Vital Signs Test Short Name
 * - VSTEST: Vital Signs Test Name
 * - VSCAT: Category for Vital Signs
 * - VSORRES: Result or Finding in Original Units
 * - VSORRESU: Original Units
 * - VSSTRESC: Character Result/Finding in Std Format
 * - VSSTRESN: Numeric Result/Finding in Standard Units
 * - VSSTRESU: Standard Units
 * - VSSTAT: Completion Status
 * - VSREASND: Reason Not Done
 * - VSPOS: Vital Signs Position of Subject
 * - VSLOC: Location of Vital Signs Measurement
 * - VISIT: Visit Name
 * - VISITNUM: Visit Number
 * - VSDTC: Date/Time of Collection
 * - VSDY: Study Day of Collection
 ******************************************************************************/

/* Include macro library */
%include "/home/user/SDTM/codes/macro_library.sas";

/* Set up library references */
%set_libnames(root_path=/home/user/SDTM);

%log_process_start(process_name=SDTM VS Domain Creation);

/******************************************************************************
 * Step 1: Create base VS dataset with USUBJID from DM
 ******************************************************************************/
proc sql;
    create table vs_base as
    select
        dm.STUDYID,
        dm.USUBJID,
        vs.*
    from raw.vital_signs as vs
    left join sdtm.dm as dm
        on vs.SITEID = input(dm.SITEID, 3.)
        and vs.SUBJID = input(substr(dm.SUBJID, 4, 5), 5.);
quit;

/******************************************************************************
 * Step 2: Create SDTM VS dataset
 ******************************************************************************/
data sdtm.vs;
    set vs_base;
    by USUBJID VISITNUM VSTESTCD;

    /* Domain */
    %assign_domain(domain=VS);

    /* Sequence number */
    if first.USUBJID then VSSEQ = 0;
    VSSEQ + 1;

    /* Test code and name - already standardized */
    length VSTESTCD $8 VSTEST $40;
    VSTESTCD = upcase(VSTESTCD);
    VSTEST = propcase(VSTEST);

    /* Category */
    length VSCAT $40;
    VSCAT = 'VITAL SIGNS';

    /* Subcategory */
    length VSSCAT $40;
    VSSCAT = '';

    /* Original result */
    length VSORRES $200;
    VSORRES = strip(put(VSORRES, best12.));

    /* Original units */
    length VSORRESU $40;
    VSORRESU = strip(VSORRESU);

    /* Standard character result */
    length VSSTRESC $200;
    VSSTRESC = VSORRES;

    /* Standard numeric result */
    VSSTRESN = input(VSORRES, ?? best.);

    /* Standard units - same as original for this example */
    length VSSTRESU $40;
    VSSTRESU = VSORRESU;

    /* Completion status */
    length VSSTAT $10;
    if missing(VSORRES) then VSSTAT = 'NOT DONE';
    else VSSTAT = '';

    /* Reason not done */
    length VSREASND $200;
    if VSSTAT = 'NOT DONE' then VSREASND = 'MEASUREMENT NOT OBTAINED';
    else VSREASND = '';

    /* Position of subject */
    length VSPOS $40;
    if VSTESTCD in ('SYSBP', 'DIABP', 'HR') then VSPOS = 'SITTING';
    else if VSTESTCD = 'HEIGHT' then VSPOS = 'STANDING';
    else if VSTESTCD = 'WEIGHT' then VSPOS = 'STANDING';
    else VSPOS = '';

    /* Location of measurement */
    length VSLOC $40;
    if VSTESTCD in ('SYSBP', 'DIABP') then VSLOC = 'ARM';
    else if VSTESTCD = 'TEMP' then VSLOC = 'ORAL';
    else VSLOC = '';

    /* Laterality */
    length VSLAT $40;
    if VSTESTCD in ('SYSBP', 'DIABP') then VSLAT = 'LEFT';
    else VSLAT = '';

    /* Method */
    length VSMETHOD $200;
    if VSTESTCD in ('SYSBP', 'DIABP') then VSMETHOD = 'AUTOMATIC';
    else VSMETHOD = '';

    /* Visit name */
    length VISIT $40;
    VISIT = strip(VISIT);

    /* Visit number */
    /* Already defined in raw data */

    /* Planned time point */
    length VSTPT $40;
    VSTPT = '';

    /* Planned time point number */
    VSTPTNUM = .;

    /* Date/time of collection - ISO 8601 format */
    length VSDTC $10;
    VSDTC = put(VSDT, yymmdd10.);

    /* Calculate study day */
    if not missing(VSDTC) then do;
        if _N_ = 1 then do;
            declare hash dm_hash(dataset: "sdtm.dm");
            dm_hash.defineKey("USUBJID");
            dm_hash.defineData("RFSTDTC");
            dm_hash.defineDone();
            call missing(of RFSTDTC);
        end;

        rc = dm_hash.find();

        _rfstdt = input(scan(RFSTDTC, 1, 'T'), yymmdd10.);
        _vsdt = input(VSDTC, yymmdd10.);
        VSDY = _vsdt - _rfstdt;
        if VSDY >= 0 then VSDY = VSDY + 1;
    end;

    /* Planned study day */
    length VSTPTREF $40;
    VSTPTREF = '';

    /* Baseline flag */
    length VSBLFL $1;
    if VISIT = 'Baseline' then VSBLFL = 'Y';
    else VSBLFL = '';

    /* Evaluator */
    length VSEVAL $40;
    VSEVAL = 'INVESTIGATOR';

    /* Keep SDTM variables */
    keep
        STUDYID DOMAIN USUBJID VSSEQ VSTESTCD VSTEST VSCAT VSSCAT
        VSORRES VSORRESU VSSTRESC VSSTRESN VSSTRESU VSSTAT VSREASND
        VSLOC VSLAT VSPOS VSMETHOD VSEVAL
        VISIT VISITNUM VSDTC VSDY VSTPT VSTPTNUM VSTPTREF VSBLFL;

    drop rc _rfstdt _vsdt RFSTDTC;
run;

/******************************************************************************
 * Step 3: Add baseline values
 ******************************************************************************/
proc sql;
    /* Create baseline dataset */
    create table vs_baseline as
    select
        USUBJID,
        VSTESTCD,
        VSSTRESN as BASE
    from sdtm.vs
    where VSBLFL = 'Y'
    order by USUBJID, VSTESTCD;

    /* Merge baseline back to main dataset */
    create table sdtm.vs_with_base as
    select
        vs.*,
        bl.BASE
    from sdtm.vs as vs
    left join vs_baseline as bl
        on vs.USUBJID = bl.USUBJID
        and vs.VSTESTCD = bl.VSTESTCD;

    /* Calculate change from baseline */
    create table sdtm.vs_final as
    select
        *,
        case
            when not missing(VSSTRESN) and not missing(BASE) and VSBLFL ne 'Y'
            then VSSTRESN - BASE
            else .
        end as CHG
    from sdtm.vs_with_base;
quit;

data sdtm.vs;
    set sdtm.vs_final;
run;

/******************************************************************************
 * Step 4: Apply variable attributes
 ******************************************************************************/
proc datasets library=sdtm nolist;
    modify vs;
    label
        STUDYID = "Study Identifier"
        DOMAIN = "Domain Abbreviation"
        USUBJID = "Unique Subject Identifier"
        VSSEQ = "Sequence Number"
        VSTESTCD = "Vital Signs Test Short Name"
        VSTEST = "Vital Signs Test Name"
        VSCAT = "Category for Vital Signs"
        VSSCAT = "Subcategory for Vital Signs"
        VSORRES = "Result or Finding in Original Units"
        VSORRESU = "Original Units"
        VSSTRESC = "Character Result/Finding in Std Format"
        VSSTRESN = "Numeric Result/Finding in Standard Units"
        VSSTRESU = "Standard Units"
        VSSTAT = "Completion Status"
        VSREASND = "Reason Not Done"
        VSLOC = "Location of Vital Signs Measurement"
        VSLAT = "Laterality"
        VSPOS = "Vital Signs Position of Subject"
        VSMETHOD = "Method of Vital Signs Test"
        VSEVAL = "Evaluator"
        VISIT = "Visit Name"
        VISITNUM = "Visit Number"
        VSDTC = "Date/Time of Collection"
        VSDY = "Study Day of Collection"
        VSTPT = "Planned Time Point Name"
        VSTPTNUM = "Planned Time Point Number"
        VSTPTREF = "Time Point Reference"
        VSBLFL = "Baseline Flag"
        BASE = "Baseline Value"
        CHG = "Change from Baseline";
quit;

/******************************************************************************
 * Step 5: Sort by USUBJID, VSTESTCD, VISITNUM, VSSEQ
 ******************************************************************************/
%sort_sdtm(inds=sdtm.vs, outds=sdtm.vs,
           sortkeys=USUBJID VSTESTCD VISITNUM VSSEQ);

/******************************************************************************
 * Step 6: Generate summary report
 ******************************************************************************/
title 'SDTM VS Domain Summary';

proc freq data=sdtm.vs;
    tables VSTESTCD VISIT VSPOS VSLOC / missing;
run;

proc means data=sdtm.vs n nmiss min max mean median std;
    class VSTESTCD;
    var VSSTRESN;
run;

/* Summary by test and visit */
proc tabulate data=sdtm.vs;
    class VSTESTCD VISIT;
    var VSSTRESN;
    table VSTESTCD,
          VISIT * VSSTRESN * (n mean*f=8.1 std*f=8.2 min max) / rts=30;
run;

/* Change from baseline analysis */
proc means data=sdtm.vs(where=(not missing(CHG))) n mean std min max;
    class VSTESTCD VISIT;
    var CHG;
    title2 'Change from Baseline by Test and Visit';
run;

title;

%log_process_end(process_name=SDTM VS Domain Creation);

/******************************************************************************
 * End of sdtm_vs.sas
 ******************************************************************************/
