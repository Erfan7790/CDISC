/******************************************************************************
 * Program: sdtm_dm.sas
 * Purpose: Create SDTM Demographics (DM) domain
 * Author: SDTM Development Team
 * Date: 2025-11-06
 *
 * Description: Transforms raw demographics data to SDTM DM domain
 *
 * SDTM DM Domain - Required Variables:
 * - STUDYID: Study Identifier
 * - DOMAIN: Domain Abbreviation (DM)
 * - USUBJID: Unique Subject Identifier
 * - SUBJID: Subject Identifier for the Study
 * - RFSTDTC: Subject Reference Start Date/Time
 * - RFENDTC: Subject Reference End Date/Time
 * - SITEID: Study Site Identifier
 * - AGE: Age
 * - AGEU: Age Units
 * - SEX: Sex
 * - RACE: Race
 * - ETHNIC: Ethnicity
 * - ARMCD: Planned Arm Code
 * - ARM: Description of Planned Arm
 * - ACTARMCD: Actual Arm Code
 * - ACTARM: Description of Actual Arm
 * - COUNTRY: Country
 * - DMDTC: Date/Time of Collection
 * - DMDY: Study Day of Collection
 ******************************************************************************/

/* Include macro library */
%include "/home/user/SDTM/codes/macro_library.sas";

/* Set up library references */
%set_libnames(root_path=/home/user/SDTM);

%log_process_start(process_name=SDTM DM Domain Creation);

/******************************************************************************
 * Step 1: Create base DM dataset
 ******************************************************************************/
data sdtm.dm;
    set raw.demographics;

    /* Required SDTM variables */
    %create_studyid(study=STUDY001);
    %assign_domain(domain=DM);

    /* Create unique subject identifier */
    %create_usubjid(study=STUDY001, site=SITEID, subj=SUBJID);

    /* Convert SUBJID to character */
    length SUBJID $8;
    SUBJID = put(input(put(SITEID, z3.), 3.) * 10000 + input(put(SUBJID, z4.), 4.), z8.);

    /* Reference start and end dates - ISO 8601 format */
    length RFSTDTC RFENDTC RFICDTC $10;
    RFSTDTC = put(RFSTDTC, yymmdd10.);
    RFENDTC = put(RFENDTC, yymmdd10.);
    RFICDTC = put(RFICDTC, yymmdd10.);

    /* Birth date - ISO 8601 format */
    length BRTHDTC $10;
    BRTHDTC = put(BIRTHDT, yymmdd10.);

    /* Calculate age at informed consent */
    %create_age(bdate=BIRTHDT, refdate=input(RFICDTC, yymmdd10.), age_var=AGE);

    /* Age units */
    length AGEU $5;
    AGEU = 'YEARS';

    /* Standardize sex */
    %standardize_sex(sex_in=SEX, sex_out=SEX);

    /* Race - already in SDTM format */
    length RACE $50;
    RACE = upcase(RACE);

    /* Ethnicity - standardize */
    length ETHNIC $40;
    if upcase(ETHNIC) contains 'HISPANIC' then ETHNIC = 'HISPANIC OR LATINO';
    else ETHNIC = 'NOT HISPANIC OR LATINO';

    /* Planned treatment arm */
    length ARM $200 ARMCD $20;
    ARM = upcase(ARM);
    ARMCD = upcase(ARMCD);

    /* Actual treatment arm (same as planned in this mock data) */
    length ACTARM $200 ACTARMCD $20;
    ACTARM = ARM;
    ACTARMCD = ARMCD;

    /* Actual treatment arm number */
    if ACTARMCD = 'PLACEBO' then ACTARMN = 0;
    else if ACTARMCD = 'TRT_A_L' then ACTARMN = 1;
    else if ACTARMCD = 'TRT_A_H' then ACTARMN = 2;

    /* Country code */
    length COUNTRY $3;
    COUNTRY = upcase(COUNTRY);

    /* Site identifier */
    length SITEID $6;
    SITEID = put(SITEID, z3.);

    /* Demographics collection date (use informed consent date) */
    length DMDTC $10;
    DMDTC = RFICDTC;

    /* Study day of demographics collection */
    DMDY = intck('day', input(RFSTDTC, yymmdd10.), input(DMDTC, yymmdd10.));
    if DMDY >= 0 then DMDY = DMDY + 1;

    /* Randomization date */
    length RFPENDTC $10;
    RFPENDTC = RFENDTC; /* End of participation */

    /* Subject initials */
    length INITIALS $3;
    INITIALS = upcase(INITIALS);

    /* Disposition */
    length DTHFL $1;
    DTHFL = ''; /* No deaths in this mock study */

    /* Keep only required SDTM variables */
    keep
        STUDYID DOMAIN USUBJID SUBJID RFSTDTC RFENDTC RFXSTDTC RFXENDTC
        RFICDTC RFPENDTC DTHDTC DTHFL SITEID INVID INVNAM BRTHDTC
        AGE AGEU AGETXT SEX RACE ETHNIC ARMCD ARM ACTARMCD ACTARM ACTARMN
        COUNTRY DMDTC DMDY INITIALS;
run;

/* Assign RFXSTDTC and RFXENDTC (first/last exposure dates) */
/* These will be populated from exposure data */
proc sql;
    create table dm_with_rfx as
    select
        dm.*,
        put(min(de.EXSTDT), yymmdd10.) as RFXSTDTC length=10,
        put(max(de.EXENDT), yymmdd10.) as RFXENDTC length=10
    from sdtm.dm as dm
    left join raw.drug_exposure as de
        on dm.USUBJID = catx('-', 'STUDY001',
                             put(de.SITEID, z3.),
                             put(de.SITEID * 10000 + de.SUBJID, z8.))
    group by dm.USUBJID;
quit;

data sdtm.dm;
    set dm_with_rfx;
run;

/******************************************************************************
 * Step 2: Apply variable attributes (labels and formats)
 ******************************************************************************/
proc datasets library=sdtm nolist;
    modify dm;
    label
        STUDYID = "Study Identifier"
        DOMAIN = "Domain Abbreviation"
        USUBJID = "Unique Subject Identifier"
        SUBJID = "Subject Identifier for the Study"
        RFSTDTC = "Subject Reference Start Date/Time"
        RFENDTC = "Subject Reference End Date/Time"
        RFXSTDTC = "Date/Time of First Study Treatment"
        RFXENDTC = "Date/Time of Last Study Treatment"
        RFICDTC = "Date/Time of Informed Consent"
        RFPENDTC = "Date/Time of End of Participation"
        DTHDTC = "Date/Time of Death"
        DTHFL = "Subject Death Flag"
        SITEID = "Study Site Identifier"
        INVID = "Investigator Identifier"
        INVNAM = "Investigator Name"
        BRTHDTC = "Date/Time of Birth"
        AGE = "Age"
        AGEU = "Age Units"
        AGETXT = "Age Text"
        SEX = "Sex"
        RACE = "Race"
        ETHNIC = "Ethnicity"
        ARMCD = "Planned Arm Code"
        ARM = "Description of Planned Arm"
        ACTARMCD = "Actual Arm Code"
        ACTARM = "Description of Actual Arm"
        ACTARMN = "Actual Arm Number"
        COUNTRY = "Country"
        DMDTC = "Date/Time of Collection"
        DMDY = "Study Day of Collection"
        INITIALS = "Subject Initials";
quit;

/******************************************************************************
 * Step 3: Sort by USUBJID
 ******************************************************************************/
%sort_sdtm(inds=sdtm.dm, outds=sdtm.dm, sortkeys=USUBJID);

/******************************************************************************
 * Step 4: Generate summary and validation report
 ******************************************************************************/
title 'SDTM DM Domain Summary';

proc freq data=sdtm.dm;
    tables SEX RACE ETHNIC ARMCD / missing;
run;

proc means data=sdtm.dm n nmiss min max mean median;
    var AGE;
run;

/* Check for missing required variables */
proc sql;
    title 'Missing Required Variable Check';
    select
        'STUDYID' as Variable,
        sum(missing(STUDYID)) as Missing_Count
    from sdtm.dm

    union all

    select 'DOMAIN', sum(missing(DOMAIN)) from sdtm.dm
    union all
    select 'USUBJID', sum(missing(USUBJID)) from sdtm.dm
    union all
    select 'SUBJID', sum(missing(SUBJID)) from sdtm.dm
    union all
    select 'RFSTDTC', sum(missing(RFSTDTC)) from sdtm.dm
    union all
    select 'AGE', sum(missing(AGE)) from sdtm.dm
    union all
    select 'SEX', sum(missing(SEX)) from sdtm.dm;
quit;

title;

%log_process_end(process_name=SDTM DM Domain Creation);

/******************************************************************************
 * End of sdtm_dm.sas
 ******************************************************************************/
