/********************************************************************************
* Program: run_all.sas
* Purpose: Master program to execute complete ADaM pipeline
* Author: ADaM Pipeline
* Date: 2025-11-23
* Description:
*   This master program orchestrates the entire clinical trial data pipeline:
*   1. Creates mock SDTM datasets
*   2. Generates ADaM datasets (ADSL, ADAE, ADLB, ADVS, ADEX)
*   3. Produces summary reports
********************************************************************************/

/********************************************************************************
* SETUP: Define paths and options
********************************************************************************/

/* Set SAS options */
options mprint mlogic symbolgen;
options nofmterr;
options validvarname=upcase;
options yearcutoff=1950;

/* Define library paths */
libname sdtm "data";    /* SDTM data library */
libname adam "data";    /* ADaM data library */

%put ;
%put ========================================================================;
%put ADaM CLINICAL TRIAL DATA PIPELINE;
%put ========================================================================;
%put ;
%put Start Time: %sysfunc(datetime(), datetime20.);
%put ;

/********************************************************************************
* STEP 1: Create SDTM Datasets
********************************************************************************/

%put ;
%put ========================================================================;
%put STEP 1: Creating SDTM Datasets;
%put ========================================================================;
%put ;

/* Demographics */
%put Creating SDTM DM (Demographics) dataset...;
%include "data/create_sdtm_dm.sas";

/* Adverse Events */
%put Creating SDTM AE (Adverse Events) dataset...;
%include "data/create_sdtm_ae.sas";

/* Laboratory */
%put Creating SDTM LB (Laboratory) dataset...;
%include "data/create_sdtm_lb.sas";

/* Vital Signs */
%put Creating SDTM VS (Vital Signs) dataset...;
%include "data/create_sdtm_vs.sas";

/* Exposure */
%put Creating SDTM EX (Exposure) dataset...;
%include "data/create_sdtm_ex.sas";

/* Disposition */
%put Creating SDTM DS (Disposition) dataset...;
%include "data/create_sdtm_ds.sas";

%put ;
%put STEP 1 Complete: All SDTM datasets created successfully;
%put ;

/********************************************************************************
* STEP 2: Create ADSL (Subject-Level Analysis Dataset)
********************************************************************************/

%put ;
%put ========================================================================;
%put STEP 2: Creating ADSL Dataset;
%put ========================================================================;
%put ;

%include "codes/adsl.sas";

%put ;
%put STEP 2 Complete: ADSL dataset created successfully;
%put ;

/********************************************************************************
* STEP 3: Create ADAE (Adverse Events Analysis Dataset)
********************************************************************************/

%put ;
%put ========================================================================;
%put STEP 3: Creating ADAE Dataset;
%put ========================================================================;
%put ;

%include "codes/adae.sas";

%put ;
%put STEP 3 Complete: ADAE dataset created successfully;
%put ;

/********************************************************************************
* STEP 4: Create ADLB (Laboratory Analysis Dataset)
********************************************************************************/

%put ;
%put ========================================================================;
%put STEP 4: Creating ADLB Dataset;
%put ========================================================================;
%put ;

%include "codes/adlb.sas";

%put ;
%put STEP 4 Complete: ADLB dataset created successfully;
%put ;

/********************************************************************************
* STEP 5: Create ADVS (Vital Signs Analysis Dataset)
********************************************************************************/

%put ;
%put ========================================================================;
%put STEP 5: Creating ADVS Dataset;
%put ========================================================================;
%put ;

%include "codes/advs.sas";

%put ;
%put STEP 5 Complete: ADVS dataset created successfully;
%put ;

/********************************************************************************
* STEP 6: Create ADEX (Exposure Analysis Dataset)
********************************************************************************/

%put ;
%put ========================================================================;
%put STEP 6: Creating ADEX Dataset;
%put ========================================================================;
%put ;

%include "codes/adex.sas";

%put ;
%put STEP 6 Complete: ADEX dataset created successfully;
%put ;

/********************************************************************************
* STEP 7: Generate Summary Reports
********************************************************************************/

%put ;
%put ========================================================================;
%put STEP 7: Generating Summary Reports;
%put ========================================================================;
%put ;

/* Report 1: Dataset Summary */
ods pdf file="documents/dataset_summary.pdf";

title 'ADaM Pipeline Summary Report';
title2 'Dataset Record Counts';

proc sql;
    create table dataset_counts as
    select 'SDTM' as Library,
           'DM' as Dataset,
           count(*) as Records,
           'Demographics' as Description
    from dm
    union all
    select 'SDTM', 'AE', count(*), 'Adverse Events' from ae
    union all
    select 'SDTM', 'LB', count(*), 'Laboratory' from lb
    union all
    select 'SDTM', 'VS', count(*), 'Vital Signs' from vs
    union all
    select 'SDTM', 'EX', count(*), 'Exposure' from ex
    union all
    select 'SDTM', 'DS', count(*), 'Disposition' from ds
    union all
    select 'ADaM', 'ADSL', count(*), 'Subject-Level Analysis' from adsl
    union all
    select 'ADaM', 'ADAE', count(*), 'Adverse Events Analysis' from adae
    union all
    select 'ADaM', 'ADLB', count(*), 'Laboratory Analysis' from adlb
    union all
    select 'ADaM', 'ADVS', count(*), 'Vital Signs Analysis' from advs
    union all
    select 'ADaM', 'ADEX', count(*), 'Exposure Analysis' from adex;
quit;

proc print data=dataset_counts noobs;
    title 'Dataset Record Counts';
run;

/* Report 2: Subject Disposition */
title 'Subject Disposition Summary';

proc freq data=adsl;
    tables EOSSTT*TRTA / nocum nopercent;
run;

proc freq data=adsl;
    tables (SAFFL ITTFL MITTFL EFFFL PPROTFL)*TRTA / nocum nopercent;
run;

/* Report 3: Demographics */
title 'Demographics Summary';

proc means data=adsl n mean std min max;
    var AGE;
    class TRTA;
run;

proc freq data=adsl;
    tables (SEX RACE AGEGR1)*TRTA / nocum nopercent;
run;

/* Report 4: Exposure Summary */
title 'Exposure Summary';

proc means data=adsl n mean std min max;
    var TRTDUR;
    class TRTA;
run;

/* Report 5: Safety Summary - Adverse Events */
title 'Safety Summary - Adverse Events';

proc freq data=adae;
    where TRTEMFL = 'Y' and AOCCIFL = 'Y';
    tables ASOC*TRTA / nocum nopercent;
run;

proc freq data=adae;
    where TRTEMFL = 'Y' and AOCCIFL = 'Y';
    tables ASEV*TRTA / nocum nopercent;
run;

proc freq data=adae;
    where TRTEMFL = 'Y' and AESER = 'Y';
    tables APT*TRTA / nocum nopercent;
run;

/* Report 6: Laboratory Summary */
title 'Laboratory Summary - Change from Baseline';

proc means data=adlb n mean std min max;
    where ABLFL ne 'Y' and AVISIT = 'Week 4';
    var CHG;
    class PARAMCD TRTA;
run;

/* Report 7: Vital Signs Summary */
title 'Vital Signs Summary - Change from Baseline';

proc means data=advs n mean std min max;
    where ABLFL ne 'Y' and AVISIT = 'Week 4';
    var CHG;
    class PARAMCD TRTA;
run;

ods pdf close;

%put ;
%put Summary report generated: documents/dataset_summary.pdf;
%put ;

/********************************************************************************
* STEP 8: Data Quality Checks
********************************************************************************/

%put ;
%put ========================================================================;
%put STEP 8: Running Data Quality Checks;
%put ========================================================================;
%put ;

/* Check for missing key variables in ADSL */
proc sql;
    select count(*) into :missing_trta
    from adsl
    where TRTA is missing;

    select count(*) into :missing_saffl
    from adsl
    where SAFFL is missing or SAFFL = '';
quit;

%put Data Quality Check - ADSL:;
%put   Missing TRTA: &missing_trta;
%put   Missing SAFFL: &missing_saffl;

/* Check for records outside treatment period in ADAE */
proc sql;
    select count(*) into :ae_before_trt
    from adae
    where ASTDT < TRTSDT;

    select count(*) into :ae_missing_dates
    from adae
    where ASTDT is missing;
quit;

%put Data Quality Check - ADAE:;
%put   AEs before treatment: &ae_before_trt;
%put   AEs with missing start date: &ae_missing_dates;

/* Check for missing baseline in ADLB */
proc sql;
    select count(distinct usubjid) into :subj_total
    from adsl;

    select count(distinct usubjid) into :subj_with_base
    from adlb
    where ABLFL = 'Y';
quit;

%put Data Quality Check - ADLB:;
%put   Total subjects: &subj_total;
%put   Subjects with baseline labs: &subj_with_base;

%put ;
%put Data Quality Checks Complete;
%put ;

/********************************************************************************
* FINAL SUMMARY
********************************************************************************/

%put ;
%put ========================================================================;
%put PIPELINE EXECUTION COMPLETE;
%put ========================================================================;
%put ;
%put End Time: %sysfunc(datetime(), datetime20.);
%put ;
%put Summary:;
%put   SDTM Datasets Created: DM, AE, LB, VS, EX, DS;
%put   ADaM Datasets Created: ADSL, ADAE, ADLB, ADVS, ADEX;
%put   Reports Generated: documents/dataset_summary.pdf;
%put ;
%put All datasets are available in the WORK library;
%put ;
%put ========================================================================;
%put ;
