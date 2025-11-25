/******************************************************************************
 * Program: master_pipeline.sas
 * Purpose: Master program to execute complete SDTM transformation pipeline
 * Author: SDTM Development Team
 * Date: 2025-11-06
 *
 * Description: This is the main controller program that executes the entire
 *              SDTM transformation pipeline from raw data to SDTM domains.
 *
 * Usage: Simply run this program to execute the complete pipeline:
 *        1. Generate mock raw data
 *        2. Transform to SDTM DM (Demographics)
 *        3. Transform to SDTM AE (Adverse Events)
 *        4. Transform to SDTM VS (Vital Signs)
 *        5. Transform to SDTM LB (Laboratory)
 *        6. Transform to SDTM EX (Exposure)
 *        7. Generate summary reports
 *
 * Dependencies: All individual SDTM transformation programs and macro library
 ******************************************************************************/

/* Clear output and log */
dm 'output;clear;log;clear;';

/* Set global options */
options
    mprint mlogic symbolgen  /* Macro debugging */
    nofmterr                 /* Don't error on missing formats */
    nocenter                 /* Left-align output */
    linesize=120             /* Line size for output */
    pagesize=60              /* Page size for output */
    validvarname=upcase      /* Variable names in uppercase */
    errors=2                 /* Stop after 2 errors */
;

/******************************************************************************
 * Step 0: Display pipeline information
 ******************************************************************************/
%put ;
%put ############################################################################;
%put #                                                                          #;
%put #                    SDTM TRANSFORMATION PIPELINE                         #;
%put #                                                                          #;
%put #  This pipeline transforms raw clinical trial data to SDTM structure     #;
%put #                                                                          #;
%put ############################################################################;
%put ;
%put Pipeline Start Time: %sysfunc(datetime(), datetime20.);
%put ;

/******************************************************************************
 * Step 1: Generate Mock Raw Data
 ******************************************************************************/
%put ;
%put ============================================================================;
%put STEP 1: GENERATING MOCK RAW DATA;
%put ============================================================================;
%put ;

%include "/home/user/SDTM/codes/generate_mock_data.sas";

%put ;
%put NOTE: Mock raw data generation completed successfully;
%put ;

/******************************************************************************
 * Step 2: Transform Demographics to SDTM DM
 ******************************************************************************/
%put ;
%put ============================================================================;
%put STEP 2: TRANSFORMING DEMOGRAPHICS TO SDTM DM DOMAIN;
%put ============================================================================;
%put ;

%include "/home/user/SDTM/codes/sdtm_dm.sas";

%put ;
%put NOTE: SDTM DM domain created successfully;
%put ;

/******************************************************************************
 * Step 3: Transform Adverse Events to SDTM AE
 ******************************************************************************/
%put ;
%put ============================================================================;
%put STEP 3: TRANSFORMING ADVERSE EVENTS TO SDTM AE DOMAIN;
%put ============================================================================;
%put ;

%include "/home/user/SDTM/codes/sdtm_ae.sas";

%put ;
%put NOTE: SDTM AE domain created successfully;
%put ;

/******************************************************************************
 * Step 4: Transform Vital Signs to SDTM VS
 ******************************************************************************/
%put ;
%put ============================================================================;
%put STEP 4: TRANSFORMING VITAL SIGNS TO SDTM VS DOMAIN;
%put ============================================================================;
%put ;

%include "/home/user/SDTM/codes/sdtm_vs.sas";

%put ;
%put NOTE: SDTM VS domain created successfully;
%put ;

/******************************************************************************
 * Step 5: Transform Laboratory to SDTM LB
 ******************************************************************************/
%put ;
%put ============================================================================;
%put STEP 5: TRANSFORMING LABORATORY TESTS TO SDTM LB DOMAIN;
%put ============================================================================;
%put ;

%include "/home/user/SDTM/codes/sdtm_lb.sas";

%put ;
%put NOTE: SDTM LB domain created successfully;
%put ;

/******************************************************************************
 * Step 6: Transform Drug Exposure to SDTM EX
 ******************************************************************************/
%put ;
%put ============================================================================;
%put STEP 6: TRANSFORMING DRUG EXPOSURE TO SDTM EX DOMAIN;
%put ============================================================================;
%put ;

%include "/home/user/SDTM/codes/sdtm_ex.sas";

%put ;
%put NOTE: SDTM EX domain created successfully;
%put ;

/******************************************************************************
 * Step 7: Generate Summary Reports
 ******************************************************************************/
%put ;
%put ============================================================================;
%put STEP 7: GENERATING SUMMARY REPORTS;
%put ============================================================================;
%put ;

/* Include macro library for summary generation */
%include "/home/user/SDTM/codes/macro_library.sas";
%set_libnames(root_path=/home/user/SDTM);

title 'SDTM PIPELINE SUMMARY REPORT';
title2 'Generated: %sysfunc(datetime(), datetime20.)';

/*** Dataset Counts ***/
proc sql;
    title3 'SDTM Domain Record Counts';
    create table domain_counts as
    select
        'DM' as Domain,
        'Demographics' as Description,
        count(*) as Records format=comma8.
    from sdtm.dm

    union all

    select
        'AE' as Domain,
        'Adverse Events' as Description,
        count(*) as Records
    from sdtm.ae

    union all

    select
        'VS' as Domain,
        'Vital Signs' as Description,
        count(*) as Records
    from sdtm.vs

    union all

    select
        'LB' as Domain,
        'Laboratory Tests' as Description,
        count(*) as Records
    from sdtm.lb

    union all

    select
        'EX' as Domain,
        'Drug Exposure' as Description,
        count(*) as Records
    from sdtm.ex;

    select * from domain_counts;
quit;

/*** Subject-level Summary ***/
proc sql;
    title3 'Subject-level Summary';
    create table subject_summary as
    select
        dm.USUBJID,
        dm.ARM,
        dm.SEX,
        dm.AGE,
        count(distinct ae.AESEQ) as N_AEs,
        sum(case when ae.AESER = 'Y' then 1 else 0 end) as N_SAEs,
        count(distinct vs.VSSEQ) as N_VS_Records,
        count(distinct lb.LBSEQ) as N_LB_Records,
        ex.EXDUR as Treatment_Duration
    from sdtm.dm as dm
    left join sdtm.ae as ae on dm.USUBJID = ae.USUBJID
    left join sdtm.vs as vs on dm.USUBJID = vs.USUBJID
    left join sdtm.lb as lb on dm.USUBJID = lb.USUBJID
    left join sdtm.ex as ex on dm.USUBJID = ex.USUBJID
    group by dm.USUBJID, dm.ARM, dm.SEX, dm.AGE, ex.EXDUR;

    /* Summary statistics */
    select
        count(*) as Total_Subjects,
        sum(case when N_AEs > 0 then 1 else 0 end) as Subjects_with_AEs,
        sum(N_SAEs) as Total_SAEs,
        mean(Treatment_Duration) as Mean_Treatment_Duration format=8.1
    from subject_summary;
quit;

/*** Treatment Arm Summary ***/
proc sql;
    title3 'Summary by Treatment Arm';
    select
        ARM,
        count(*) as N_Subjects,
        sum(case when SEX = 'M' then 1 else 0 end) as N_Male,
        sum(case when SEX = 'F' then 1 else 0 end) as N_Female,
        mean(AGE) as Mean_Age format=8.1,
        std(AGE) as SD_Age format=8.1,
        min(AGE) as Min_Age,
        max(AGE) as Max_Age
    from sdtm.dm
    group by ARM;
quit;

/*** Safety Summary ***/
proc sql;
    title3 'Safety Summary - Adverse Events';
    select
        dm.ARM,
        count(distinct dm.USUBJID) as N_Subjects,
        count(distinct case when ae.AESEQ is not null then dm.USUBJID end)
            as Subjects_with_AEs,
        count(*) as Total_AEs,
        sum(case when ae.AESER = 'Y' then 1 else 0 end) as N_SAEs
    from sdtm.dm as dm
    left join sdtm.ae as ae on dm.USUBJID = ae.USUBJID
    group by dm.ARM;
quit;

/*** Top 10 Adverse Events ***/
proc sql outobs=10;
    title3 'Top 10 Most Frequent Adverse Events';
    select
        AEDECOD,
        AEBODSYS,
        count(*) as N_Events,
        count(distinct USUBJID) as N_Subjects,
        calculated N_Subjects / (select count(*) from sdtm.dm) * 100
            as Pct_Subjects format=8.1
    from sdtm.ae
    group by AEDECOD, AEBODSYS
    order by N_Events desc;
quit;

/*** Laboratory Abnormalities ***/
proc sql;
    title3 'Laboratory Reference Range Abnormalities';
    select
        LBCAT,
        LBTESTCD,
        LBNRIND,
        count(*) as N_Results,
        count(distinct USUBJID) as N_Subjects
    from sdtm.lb
    where LBNRIND in ('HIGH', 'LOW')
    group by LBCAT, LBTESTCD, LBNRIND
    order by LBCAT, LBTESTCD, LBNRIND;
quit;

title;

/******************************************************************************
 * Step 8: Data Quality Checks
 ******************************************************************************/
%put ;
%put ============================================================================;
%put STEP 8: PERFORMING DATA QUALITY CHECKS;
%put ============================================================================;
%put ;

title 'DATA QUALITY CHECKS';

/*** Check for duplicate records ***/
proc sql;
    title2 'Duplicate USUBJID Check in DM';
    select
        USUBJID,
        count(*) as N_Records
    from sdtm.dm
    group by USUBJID
    having count(*) > 1;
quit;

/*** Check for required variable completeness ***/
proc sql;
    title2 'Required Variable Completeness - DM Domain';
    select
        'STUDYID' as Variable,
        sum(case when missing(STUDYID) then 1 else 0 end) as Missing_Count,
        count(*) as Total_Count
    from sdtm.dm

    union all

    select 'USUBJID', sum(case when missing(USUBJID) then 1 else 0 end), count(*) from sdtm.dm
    union all
    select 'AGE', sum(case when missing(AGE) then 1 else 0 end), count(*) from sdtm.dm
    union all
    select 'SEX', sum(case when missing(SEX) then 1 else 0 end), count(*) from sdtm.dm
    union all
    select 'RACE', sum(case when missing(RACE) then 1 else 0 end), count(*) from sdtm.dm;
quit;

/*** Check date consistency ***/
proc sql;
    title2 'Date Consistency Check';
    select
        'DM - Invalid RFSTDTC > RFENDTC' as Check,
        count(*) as N_Issues
    from sdtm.dm
    where not missing(RFSTDTC) and not missing(RFENDTC)
        and input(RFSTDTC, yymmdd10.) > input(RFENDTC, yymmdd10.)

    union all

    select
        'AE - Invalid AESTDTC > AEENDTC',
        count(*)
    from sdtm.ae
    where not missing(AESTDTC) and not missing(AEENDTC)
        and input(AESTDTC, yymmdd10.) > input(AEENDTC, yymmdd10.);
quit;

title;

/******************************************************************************
 * Final Summary
 ******************************************************************************/
%put ;
%put ############################################################################;
%put #                                                                          #;
%put #                 SDTM PIPELINE EXECUTION COMPLETED                       #;
%put #                                                                          #;
%put ############################################################################;
%put ;
%put Pipeline End Time: %sysfunc(datetime(), datetime20.);
%put ;
%put DOMAINS CREATED:;
%put   - DM (Demographics);
%put   - AE (Adverse Events);
%put   - VS (Vital Signs);
%put   - LB (Laboratory Tests);
%put   - EX (Drug Exposure);
%put ;
%put All SDTM datasets are available in the SDTM library;
%put Location: /home/user/SDTM/data/sdtm;
%put ;
%put ############################################################################;
%put ;

/******************************************************************************
 * End of master_pipeline.sas
 ******************************************************************************/
