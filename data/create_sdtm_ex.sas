/********************************************************************************
* Program: create_sdtm_ex.sas
* Purpose: Create mock SDTM Exposure (EX) dataset
* Author: ADaM Pipeline
* Date: 2025-11-23
********************************************************************************/

data ex;
    length STUDYID $20 DOMAIN $2 USUBJID $40 EXSEQ 8
           EXTRT $200 EXDOSE 8 EXDOSU $20 EXDOSFRM $40
           EXDOSFRQ $20 EXROUTE $40 VISITNUM 8 VISIT $40
           EXSTDTC $10 EXENDTC $10 EXSTDY 8 EXENDY 8;

    format EXSEQ EXDOSE EXSTDY EXENDY VISITNUM 8.;

    /* Subject 001 - Treatment A */
    STUDYID='STUDY001'; DOMAIN='EX'; USUBJID='STUDY001-001-001';
    EXTRT='Treatment A'; EXDOSE=100; EXDOSU='mg'; EXDOSFRM='TABLET';
    EXDOSFRQ='QD'; EXROUTE='ORAL';

    /* Day 1-28 */
    EXSEQ=1; VISITNUM=2; VISIT='Week 1-4';
    EXSTDTC='2024-01-15'; EXENDTC='2024-02-11'; EXSTDY=1; EXENDY=28;
    output;

    /* Day 29-56 */
    EXSEQ=2; VISITNUM=5; VISIT='Week 5-8';
    EXSTDTC='2024-02-12'; EXENDTC='2024-03-10'; EXSTDY=29; EXENDY=56;
    output;

    /* Day 57-84 */
    EXSEQ=3; VISITNUM=6; VISIT='Week 9-12';
    EXSTDTC='2024-03-11'; EXENDTC='2024-04-07'; EXSTDY=57; EXENDY=84;
    output;

    /* Day 85-112 */
    EXSEQ=4; VISITNUM=7; VISIT='Week 13-16';
    EXSTDTC='2024-04-08'; EXENDTC='2024-05-05'; EXSTDY=85; EXENDY=112;
    output;

    /* Day 113-140 */
    EXSEQ=5; VISITNUM=8; VISIT='Week 17-20';
    EXSTDTC='2024-05-06'; EXENDTC='2024-06-02'; EXSTDY=113; EXENDY=140;
    output;

    /* Day 141-168 */
    EXSEQ=6; VISITNUM=9; VISIT='Week 21-24';
    EXSTDTC='2024-06-03'; EXENDTC='2024-06-30'; EXSTDY=141; EXENDY=168;
    output;

    /* Subject 002 - Treatment B */
    USUBJID='STUDY001-001-002';
    EXTRT='Treatment B'; EXDOSE=200; EXDOSU='mg';

    EXSEQ=7; VISITNUM=2; VISIT='Week 1-4';
    EXSTDTC='2024-01-20'; EXENDTC='2024-02-16'; EXSTDY=1; EXENDY=28;
    output;

    EXSEQ=8; VISITNUM=5; VISIT='Week 5-8';
    EXSTDTC='2024-02-17'; EXENDTC='2024-03-15'; EXSTDY=29; EXENDY=56;
    output;

    EXSEQ=9; VISITNUM=6; VISIT='Week 9-12';
    EXSTDTC='2024-03-16'; EXENDTC='2024-04-12'; EXSTDY=57; EXENDY=84;
    output;

    EXSEQ=10; VISITNUM=7; VISIT='Week 13-16';
    EXSTDTC='2024-04-13'; EXENDTC='2024-05-10'; EXSTDY=85; EXENDY=112;
    output;

    EXSEQ=11; VISITNUM=8; VISIT='Week 17-20';
    EXSTDTC='2024-05-11'; EXENDTC='2024-06-07'; EXSTDY=113; EXENDY=140;
    output;

    EXSEQ=12; VISITNUM=9; VISIT='Week 21-24';
    EXSTDTC='2024-06-08'; EXENDTC='2024-07-05'; EXSTDY=141; EXENDY=168;
    output;

    /* Subject 003 - Placebo */
    USUBJID='STUDY001-001-003';
    EXTRT='Placebo'; EXDOSE=0; EXDOSU='mg';

    EXSEQ=13; VISITNUM=2; VISIT='Week 1-4';
    EXSTDTC='2024-01-25'; EXENDTC='2024-02-21'; EXSTDY=1; EXENDY=28;
    output;

    EXSEQ=14; VISITNUM=5; VISIT='Week 5-8';
    EXSTDTC='2024-02-22'; EXENDTC='2024-03-20'; EXSTDY=29; EXENDY=56;
    output;

    EXSEQ=15; VISITNUM=6; VISIT='Week 9-12';
    EXSTDTC='2024-03-21'; EXENDTC='2024-04-17'; EXSTDY=57; EXENDY=84;
    output;

    EXSEQ=16; VISITNUM=7; VISIT='Week 13-16';
    EXSTDTC='2024-04-18'; EXENDTC='2024-05-15'; EXSTDY=85; EXENDY=112;
    output;

    EXSEQ=17; VISITNUM=8; VISIT='Week 17-20';
    EXSTDTC='2024-05-16'; EXENDTC='2024-06-12'; EXSTDY=113; EXENDY=140;
    output;

    EXSEQ=18; VISITNUM=9; VISIT='Week 21-24';
    EXSTDTC='2024-06-13'; EXENDTC='2024-07-10'; EXSTDY=141; EXENDY=168;
    output;

    /* Subject 004 - Treatment A (discontinued early) */
    USUBJID='STUDY001-001-004';
    EXTRT='Treatment A'; EXDOSE=100; EXDOSU='mg';

    EXSEQ=19; VISITNUM=2; VISIT='Week 1-4';
    EXSTDTC='2024-02-01'; EXENDTC='2024-02-28'; EXSTDY=1; EXENDY=28;
    output;

    EXSEQ=20; VISITNUM=5; VISIT='Week 5-8';
    EXSTDTC='2024-02-29'; EXENDTC='2024-03-27'; EXSTDY=29; EXENDY=56;
    output;

    /* Discontinued at Day 74 */
    EXSEQ=21; VISITNUM=6; VISIT='Week 9-12';
    EXSTDTC='2024-03-28'; EXENDTC='2024-04-15'; EXSTDY=57; EXENDY=74;
    output;

    /* Subject 005 - Treatment B */
    USUBJID='STUDY001-001-005';
    EXTRT='Treatment B'; EXDOSE=200; EXDOSU='mg';

    EXSEQ=22; VISITNUM=2; VISIT='Week 1-4';
    EXSTDTC='2024-02-05'; EXENDTC='2024-03-03'; EXSTDY=1; EXENDY=28;
    output;

    EXSEQ=23; VISITNUM=5; VISIT='Week 5-8';
    EXSTDTC='2024-03-04'; EXENDTC='2024-03-31'; EXSTDY=29; EXENDY=56;
    output;

    EXSEQ=24; VISITNUM=6; VISIT='Week 9-12';
    EXSTDTC='2024-04-01'; EXENDTC='2024-04-28'; EXSTDY=57; EXENDY=84;
    output;

    EXSEQ=25; VISITNUM=7; VISIT='Week 13-16';
    EXSTDTC='2024-04-29'; EXENDTC='2024-05-26'; EXSTDY=85; EXENDY=112;
    output;

    EXSEQ=26; VISITNUM=8; VISIT='Week 17-20';
    EXSTDTC='2024-05-27'; EXENDTC='2024-06-23'; EXSTDY=113; EXENDY=140;
    output;

    EXSEQ=27; VISITNUM=9; VISIT='Week 21-24';
    EXSTDTC='2024-06-24'; EXENDTC='2024-07-21'; EXSTDY=141; EXENDY=168;
    output;

    /* Subject 006 - Treatment A (deceased) */
    USUBJID='STUDY001-002-006';
    EXTRT='Treatment A'; EXDOSE=100; EXDOSU='mg';

    EXSEQ=28; VISITNUM=2; VISIT='Week 1-4';
    EXSTDTC='2024-02-10'; EXENDTC='2024-03-08'; EXSTDY=1; EXENDY=28;
    output;

    EXSEQ=29; VISITNUM=5; VISIT='Week 5-8';
    EXSTDTC='2024-03-09'; EXENDTC='2024-04-05'; EXSTDY=29; EXENDY=56;
    output;

    /* Died at Day 100 */
    EXSEQ=30; VISITNUM=6; VISIT='Week 9-12';
    EXSTDTC='2024-04-06'; EXENDTC='2024-05-20'; EXSTDY=57; EXENDY=100;
    output;
run;

/* Sort dataset */
proc sort data=ex;
    by USUBJID EXSEQ;
run;

/* Display dataset */
proc print data=ex(obs=20);
    title 'SDTM Exposure Dataset - First 20 Records';
run;
