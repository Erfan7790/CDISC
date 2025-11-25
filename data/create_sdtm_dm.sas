/********************************************************************************
* Program: create_sdtm_dm.sas
* Purpose: Create mock SDTM Demographics (DM) dataset
* Author: ADaM Pipeline
* Date: 2025-11-23
********************************************************************************/

data dm;
    length STUDYID $20 DOMAIN $2 USUBJID $40 SUBJID $10
           RFSTDTC $10 RFENDTC $10 RFXSTDTC $10 RFXENDTC $10
           RFICDTC $10 RFPENDTC $10 DTHDTC $10 DTHFL $1
           SITEID $5 INVID $10 INVNAM $50 BRTHDTC $10
           AGE 8 AGEU $5 SEX $1 RACE $50 ETHNIC $50
           ARMCD $10 ARM $50 ACTARMCD $10 ACTARM $50
           COUNTRY $3 DMDTC $10 DMDY 8;

    format AGE DMDY 8.;

    /* Subject 001 - Completed, Treatment A */
    STUDYID='STUDY001'; DOMAIN='DM'; USUBJID='STUDY001-001-001'; SUBJID='001';
    SITEID='001'; INVID='INV001'; INVNAM='Dr. Smith';
    RFSTDTC='2024-01-15'; RFENDTC='2024-07-15';
    RFXSTDTC='2024-01-15'; RFXENDTC='2024-07-15';
    RFICDTC='2024-01-10'; RFPENDTC='2024-07-15';
    BRTHDTC='1975-03-20'; AGE=49; AGEU='YEARS';
    SEX='M'; RACE='WHITE'; ETHNIC='NOT HISPANIC OR LATINO';
    ARMCD='TRT_A'; ARM='Treatment A 100mg';
    ACTARMCD='TRT_A'; ACTARM='Treatment A 100mg';
    COUNTRY='USA'; DMDTC='2024-01-10'; DMDY=-5;
    DTHFL=''; DTHDTC='';
    output;

    /* Subject 002 - Completed, Treatment B */
    USUBJID='STUDY001-001-002'; SUBJID='002';
    RFSTDTC='2024-01-20'; RFENDTC='2024-07-20';
    RFXSTDTC='2024-01-20'; RFXENDTC='2024-07-20';
    RFICDTC='2024-01-15'; RFPENDTC='2024-07-20';
    BRTHDTC='1982-06-15'; AGE=42;
    SEX='F'; RACE='BLACK OR AFRICAN AMERICAN';
    ARMCD='TRT_B'; ARM='Treatment B 200mg';
    ACTARMCD='TRT_B'; ACTARM='Treatment B 200mg';
    DMDTC='2024-01-15'; DMDY=-5;
    output;

    /* Subject 003 - Completed, Placebo */
    USUBJID='STUDY001-001-003'; SUBJID='003';
    RFSTDTC='2024-01-25'; RFENDTC='2024-07-25';
    RFXSTDTC='2024-01-25'; RFXENDTC='2024-07-25';
    RFICDTC='2024-01-20'; RFPENDTC='2024-07-25';
    BRTHDTC='1968-11-30'; AGE=55;
    SEX='M'; RACE='ASIAN';
    ARMCD='PLACEBO'; ARM='Placebo';
    ACTARMCD='PLACEBO'; ACTARM='Placebo';
    DMDTC='2024-01-20'; DMDY=-5;
    output;

    /* Subject 004 - Discontinued, Treatment A */
    USUBJID='STUDY001-001-004'; SUBJID='004';
    RFSTDTC='2024-02-01'; RFENDTC='2024-04-15';
    RFXSTDTC='2024-02-01'; RFXENDTC='2024-04-15';
    RFICDTC='2024-01-28'; RFPENDTC='2024-04-15';
    BRTHDTC='1990-08-12'; AGE=34;
    SEX='F'; RACE='WHITE';
    ARMCD='TRT_A'; ARM='Treatment A 100mg';
    ACTARMCD='TRT_A'; ACTARM='Treatment A 100mg';
    DMDTC='2024-01-28'; DMDY=-4;
    output;

    /* Subject 005 - Completed, Treatment B */
    USUBJID='STUDY001-001-005'; SUBJID='005';
    RFSTDTC='2024-02-05'; RFENDTC='2024-08-05';
    RFXSTDTC='2024-02-05'; RFXENDTC='2024-08-05';
    RFICDTC='2024-02-01'; RFPENDTC='2024-08-05';
    BRTHDTC='1978-04-25'; AGE=46;
    SEX='M'; RACE='WHITE';
    ARMCD='TRT_B'; ARM='Treatment B 200mg';
    ACTARMCD='TRT_B'; ACTARM='Treatment B 200mg';
    DMDTC='2024-02-01'; DMDY=-4;
    output;

    /* Subject 006 - Deceased, Treatment A */
    USUBJID='STUDY001-002-006'; SUBJID='006';
    SITEID='002'; INVID='INV002'; INVNAM='Dr. Johnson';
    RFSTDTC='2024-02-10'; RFENDTC='2024-05-20';
    RFXSTDTC='2024-02-10'; RFXENDTC='2024-05-20';
    RFICDTC='2024-02-05'; RFPENDTC='2024-05-20';
    BRTHDTC='1965-12-01'; AGE=58;
    SEX='M'; RACE='WHITE';
    ARMCD='TRT_A'; ARM='Treatment A 100mg';
    ACTARMCD='TRT_A'; ACTARM='Treatment A 100mg';
    DMDTC='2024-02-05'; DMDY=-5;
    DTHFL='Y'; DTHDTC='2024-05-20';
    output;

    /* Subject 007 - Completed, Placebo */
    USUBJID='STUDY001-002-007'; SUBJID='007';
    RFSTDTC='2024-02-15'; RFENDTC='2024-08-15';
    RFXSTDTC='2024-02-15'; RFXENDTC='2024-08-15';
    RFICDTC='2024-02-10'; RFPENDTC='2024-08-15';
    BRTHDTC='1985-07-18'; AGE=39;
    SEX='F'; RACE='ASIAN';
    ARMCD='PLACEBO'; ARM='Placebo';
    ACTARMCD='PLACEBO'; ACTARM='Placebo';
    DMDTC='2024-02-10'; DMDY=-5;
    output;

    /* Subject 008 - Completed, Treatment A */
    USUBJID='STUDY001-002-008'; SUBJID='008';
    RFSTDTC='2024-02-20'; RFENDTC='2024-08-20';
    RFXSTDTC='2024-02-20'; RFXENDTC='2024-08-20';
    RFICDTC='2024-02-15'; RFPENDTC='2024-08-20';
    BRTHDTC='1972-09-22'; AGE=52;
    SEX='M'; RACE='BLACK OR AFRICAN AMERICAN';
    ARMCD='TRT_A'; ARM='Treatment A 100mg';
    ACTARMCD='TRT_A'; ACTARM='Treatment A 100mg';
    DMDTC='2024-02-15'; DMDY=-5;
    output;

    /* Subject 009 - Completed, Treatment B */
    USUBJID='STUDY001-002-009'; SUBJID='009';
    RFSTDTC='2024-02-25'; RFENDTC='2024-08-25';
    RFXSTDTC='2024-02-25'; RFXENDTC='2024-08-25';
    RFICDTC='2024-02-20'; RFPENDTC='2024-08-25';
    BRTHDTC='1988-01-14'; AGE=36;
    SEX='F'; RACE='WHITE';
    ARMCD='TRT_B'; ARM='Treatment B 200mg';
    ACTARMCD='TRT_B'; ACTARM='Treatment B 200mg';
    DMDTC='2024-02-20'; DMDY=-5;
    output;

    /* Subject 010 - Completed, Placebo */
    USUBJID='STUDY001-002-010'; SUBJID='010';
    RFSTDTC='2024-03-01'; RFENDTC='2024-09-01';
    RFXSTDTC='2024-03-01'; RFXENDTC='2024-09-01';
    RFICDTC='2024-02-25'; RFPENDTC='2024-09-01';
    BRTHDTC='1980-05-30'; AGE=44;
    SEX='M'; RACE='ASIAN';
    ARMCD='PLACEBO'; ARM='Placebo';
    ACTARMCD='PLACEBO'; ACTARM='Placebo';
    DMDTC='2024-02-25'; DMDY=-5;
    output;
run;

/* Save to permanent location */
proc sort data=dm;
    by USUBJID;
run;

/* Display dataset */
proc print data=dm(obs=10);
    title 'SDTM Demographics Dataset - First 10 Records';
run;
