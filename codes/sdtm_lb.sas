/******************************************************************************
 * Program: sdtm_lb.sas
 * Purpose: Create SDTM Laboratory Test Results (LB) domain
 * Author: SDTM Development Team
 * Date: 2025-11-06
 *
 * Description: Transforms raw laboratory data to SDTM LB domain
 *
 * SDTM LB Domain - Key Variables:
 * - STUDYID: Study Identifier
 * - DOMAIN: Domain Abbreviation (LB)
 * - USUBJID: Unique Subject Identifier
 * - LBSEQ: Sequence Number
 * - LBTESTCD: Lab Test Short Name
 * - LBTEST: Lab Test Name
 * - LBCAT: Category for Lab Test
 * - LBSCAT: Subcategory for Lab Test
 * - LBORRES: Result or Finding in Original Units
 * - LBORRESU: Original Units
 * - LBSTRESC: Character Result/Finding in Std Format
 * - LBSTRESN: Numeric Result/Finding in Standard Units
 * - LBSTRESU: Standard Units
 * - LBORNRLO: Reference Range Lower Limit in Orig Unit
 * - LBORNRHI: Reference Range Upper Limit in Orig Unit
 * - LBSTNRLO: Reference Range Lower Limit-Std Units
 * - LBSTNRHI: Reference Range Upper Limit-Std Units
 * - LBNRIND: Reference Range Indicator
 * - LBSTAT: Completion Status
 * - VISIT: Visit Name
 * - VISITNUM: Visit Number
 * - LBDTC: Date/Time of Specimen Collection
 * - LBDY: Study Day of Specimen Collection
 ******************************************************************************/

/* Include macro library */
%include "/home/user/SDTM/codes/macro_library.sas";

/* Set up library references */
%set_libnames(root_path=/home/user/SDTM);

%log_process_start(process_name=SDTM LB Domain Creation);

/******************************************************************************
 * Step 1: Create base LB dataset with USUBJID from DM
 ******************************************************************************/
proc sql;
    create table lb_base as
    select
        dm.STUDYID,
        dm.USUBJID,
        lb.*
    from raw.laboratory as lb
    left join sdtm.dm as dm
        on lb.SITEID = input(dm.SITEID, 3.)
        and lb.SUBJID = input(substr(dm.SUBJID, 4, 5), 5.);
quit;

/******************************************************************************
 * Step 2: Create SDTM LB dataset
 ******************************************************************************/
data sdtm.lb;
    set lb_base;
    by USUBJID VISITNUM LBCAT LBTESTCD;

    /* Domain */
    %assign_domain(domain=LB);

    /* Sequence number */
    if first.USUBJID then LBSEQ = 0;
    LBSEQ + 1;

    /* Test code and name */
    length LBTESTCD $8 LBTEST $40;
    LBTESTCD = upcase(LBTESTCD);
    LBTEST = propcase(LBTEST);

    /* Category */
    length LBCAT $40;
    LBCAT = upcase(LBCAT);

    /* Subcategory */
    length LBSCAT $40;
    LBSCAT = '';

    /* Specimen type */
    length LBSPEC $40;
    if LBCAT = 'CHEMISTRY' or LBCAT = 'HEMATOLOGY' then LBSPEC = 'BLOOD';
    else LBSPEC = '';

    /* Specimen condition */
    length LBSPCCND $40;
    LBSPCCND = '';

    /* Original result */
    length LBORRES $200;
    LBORRES = strip(put(LBORRES, best12.));

    /* Original units */
    length LBORRESU $40;
    LBORRESU = strip(LBORRESU);

    /* Standard character result */
    length LBSTRESC $200;
    LBSTRESC = LBORRES;

    /* Standard numeric result */
    LBSTRESN = input(LBORRES, ?? best.);

    /* Standard units - same as original for this example */
    length LBSTRESU $40;
    LBSTRESU = LBORRESU;

    /* Original reference range */
    length LBORNRLO $20 LBORNRHI $20;
    LBORNRLO = strip(LBORNRLO);
    LBORNRHI = strip(LBORNRHI);

    /* Standard reference range - numeric */
    LBSTNRLO = input(LBORNRLO, ?? best.);
    LBSTNRHI = input(LBORNRHI, ?? best.);

    /* Reference range indicator */
    length LBNRIND $20;
    if not missing(LBSTRESN) and not missing(LBSTNRLO) and not missing(LBSTNRHI) then do;
        if LBSTRESN < LBSTNRLO then LBNRIND = 'LOW';
        else if LBSTRESN > LBSTNRHI then LBNRIND = 'HIGH';
        else LBNRIND = 'NORMAL';
    end;
    else if not missing(LBSTRESN) and not missing(LBSTNRLO) then do;
        if LBSTRESN < LBSTNRLO then LBNRIND = 'LOW';
        else LBNRIND = 'NORMAL';
    end;
    else if not missing(LBSTRESN) and not missing(LBSTNRHI) then do;
        if LBSTRESN > LBSTNRHI then LBNRIND = 'HIGH';
        else LBNRIND = 'NORMAL';
    end;

    /* Toxicity grade */
    length LBTOXGR $2;
    if LBNRIND = 'HIGH' then do;
        if LBSTRESN <= LBSTNRHI * 1.25 then LBTOXGR = '1';
        else if LBSTRESN <= LBSTNRHI * 2.5 then LBTOXGR = '2';
        else if LBSTRESN <= LBSTNRHI * 5 then LBTOXGR = '3';
        else LBTOXGR = '4';
    end;
    else if LBNRIND = 'LOW' then do;
        if LBSTRESN >= LBSTNRLO * 0.75 then LBTOXGR = '1';
        else if LBSTRESN >= LBSTNRLO * 0.5 then LBTOXGR = '2';
        else if LBSTRESN >= LBSTNRLO * 0.25 then LBTOXGR = '3';
        else LBTOXGR = '4';
    end;
    else LBTOXGR = '0';

    /* Completion status */
    length LBSTAT $10;
    if missing(LBORRES) then LBSTAT = 'NOT DONE';
    else LBSTAT = '';

    /* Reason not done */
    length LBREASND $200;
    if LBSTAT = 'NOT DONE' then LBREASND = 'SPECIMEN NOT COLLECTED';
    else LBREASND = '';

    /* Method */
    length LBMETHOD $200;
    LBMETHOD = '';

    /* Fast status */
    length LBFAST $1;
    if LBCAT = 'CHEMISTRY' and LBTESTCD = 'GLUC' then LBFAST = 'Y';
    else LBFAST = 'N';

    /* Visit name */
    length VISIT $40;
    VISIT = strip(VISIT);

    /* Visit number - already in raw data */

    /* Date/time of collection - ISO 8601 format */
    length LBDTC $10;
    LBDTC = put(LBDT, yymmdd10.);

    /* Calculate study day */
    if not missing(LBDTC) then do;
        if _N_ = 1 then do;
            declare hash dm_hash(dataset: "sdtm.dm");
            dm_hash.defineKey("USUBJID");
            dm_hash.defineData("RFSTDTC");
            dm_hash.defineDone();
            call missing(of RFSTDTC);
        end;

        rc = dm_hash.find();

        _rfstdt = input(scan(RFSTDTC, 1, 'T'), yymmdd10.);
        _lbdt = input(LBDTC, yymmdd10.);
        LBDY = _lbdt - _rfstdt;
        if LBDY >= 0 then LBDY = LBDY + 1;
    end;

    /* Baseline flag */
    length LBBLFL $1;
    if VISIT = 'Baseline' then LBBLFL = 'Y';
    else LBBLFL = '';

    /* Evaluator */
    length LBEVAL $40;
    LBEVAL = 'CENTRAL LABORATORY';

    /* Keep SDTM variables */
    keep
        STUDYID DOMAIN USUBJID LBSEQ LBTESTCD LBTEST LBCAT LBSCAT
        LBSPEC LBSPCCND LBMETHOD
        LBORRES LBORRESU LBSTRESC LBSTRESN LBSTRESU
        LBORNRLO LBORNRHI LBSTNRLO LBSTNRHI LBNRIND
        LBSTAT LBREASND LBFAST LBEVAL LBTOXGR
        VISIT VISITNUM LBDTC LBDY LBBLFL;

    drop rc _rfstdt _lbdt RFSTDTC;
run;

/******************************************************************************
 * Step 3: Add baseline values and calculate change from baseline
 ******************************************************************************/
proc sql;
    /* Create baseline dataset */
    create table lb_baseline as
    select
        USUBJID,
        LBTESTCD,
        LBSTRESN as BASE
    from sdtm.lb
    where LBBLFL = 'Y'
    order by USUBJID, LBTESTCD;

    /* Merge baseline back to main dataset */
    create table sdtm.lb_with_base as
    select
        lb.*,
        bl.BASE
    from sdtm.lb as lb
    left join lb_baseline as bl
        on lb.USUBJID = bl.USUBJID
        and lb.LBTESTCD = bl.LBTESTCD;

    /* Calculate change from baseline and percent change */
    create table sdtm.lb_final as
    select
        *,
        case
            when not missing(LBSTRESN) and not missing(BASE) and LBBLFL ne 'Y'
            then LBSTRESN - BASE
            else .
        end as CHG,
        case
            when not missing(LBSTRESN) and not missing(BASE) and BASE ne 0 and LBBLFL ne 'Y'
            then ((LBSTRESN - BASE) / BASE) * 100
            else .
        end as PCHG
    from sdtm.lb_with_base;
quit;

data sdtm.lb;
    set sdtm.lb_final;
run;

/******************************************************************************
 * Step 4: Apply variable attributes
 ******************************************************************************/
proc datasets library=sdtm nolist;
    modify lb;
    label
        STUDYID = "Study Identifier"
        DOMAIN = "Domain Abbreviation"
        USUBJID = "Unique Subject Identifier"
        LBSEQ = "Sequence Number"
        LBTESTCD = "Lab Test Short Name"
        LBTEST = "Lab Test Name"
        LBCAT = "Category for Lab Test"
        LBSCAT = "Subcategory for Lab Test"
        LBSPEC = "Specimen Type"
        LBSPCCND = "Specimen Condition"
        LBMETHOD = "Method of Test or Examination"
        LBORRES = "Result or Finding in Original Units"
        LBORRESU = "Original Units"
        LBSTRESC = "Character Result/Finding in Std Format"
        LBSTRESN = "Numeric Result/Finding in Standard Units"
        LBSTRESU = "Standard Units"
        LBORNRLO = "Reference Range Lower Limit in Orig Unit"
        LBORNRHI = "Reference Range Upper Limit in Orig Unit"
        LBSTNRLO = "Reference Range Lower Limit-Std Units"
        LBSTNRHI = "Reference Range Upper Limit-Std Units"
        LBNRIND = "Reference Range Indicator"
        LBSTAT = "Completion Status"
        LBREASND = "Reason Not Done"
        LBFAST = "Fasting Status"
        LBEVAL = "Evaluator"
        LBTOXGR = "Toxicity Grade"
        VISIT = "Visit Name"
        VISITNUM = "Visit Number"
        LBDTC = "Date/Time of Specimen Collection"
        LBDY = "Study Day of Specimen Collection"
        LBBLFL = "Baseline Flag"
        BASE = "Baseline Value"
        CHG = "Change from Baseline"
        PCHG = "Percent Change from Baseline";
quit;

/******************************************************************************
 * Step 5: Sort by USUBJID, LBTESTCD, VISITNUM, LBSEQ
 ******************************************************************************/
%sort_sdtm(inds=sdtm.lb, outds=sdtm.lb,
           sortkeys=USUBJID LBTESTCD VISITNUM LBSEQ);

/******************************************************************************
 * Step 6: Generate summary report
 ******************************************************************************/
title 'SDTM LB Domain Summary';

proc freq data=sdtm.lb;
    tables LBCAT LBTESTCD VISIT LBNRIND LBFAST / missing;
run;

proc means data=sdtm.lb n nmiss min max mean median std;
    class LBCAT LBTESTCD;
    var LBSTRESN;
run;

/* Summary by test and visit */
proc tabulate data=sdtm.lb;
    class LBCAT LBTESTCD VISIT;
    var LBSTRESN;
    table LBCAT * LBTESTCD,
          VISIT * LBSTRESN * (n mean*f=8.2 std*f=8.2 min max) / rts=40;
run;

/* Reference range violations */
proc freq data=sdtm.lb;
    tables LBCAT * LBTESTCD * LBNRIND / missing nocum nopercent;
    title2 'Reference Range Indicator by Category and Test';
run;

/* Change from baseline analysis */
proc means data=sdtm.lb(where=(not missing(CHG))) n mean std min max;
    class LBTESTCD VISIT;
    var CHG PCHG;
    title2 'Change from Baseline by Test and Visit';
run;

/* Toxicity grade summary */
proc freq data=sdtm.lb;
    tables LBCAT * LBTESTCD * LBTOXGR / missing nocum nopercent;
    title2 'Toxicity Grade by Category and Test';
run;

title;

%log_process_end(process_name=SDTM LB Domain Creation);

/******************************************************************************
 * End of sdtm_lb.sas
 ******************************************************************************/
