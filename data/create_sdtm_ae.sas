/********************************************************************************
* Program: create_sdtm_ae.sas
* Purpose: Create mock SDTM Adverse Events (AE) dataset
* Author: ADaM Pipeline
* Date: 2025-11-23
********************************************************************************/

data ae;
    length STUDYID $20 DOMAIN $2 USUBJID $40 AESEQ 8
           AETERM $200 AELLT $200 AELLTCD $20
           AEPTCD $20 AEHLT $200 AEHLTCD $20
           AEHLGT $200 AEHLGTCD $20 AESOC $200 AESOCCD $20
           AEDECOD $200 AESTDTC $10 AEENDTC $10
           AESTDY 8 AEENDY 8 AESEV $20 AESER $1
           AEREL $20 AEACN $50 AEOUT $50 AESCONG $1 AESDISAB $1
           AESDTH $1 AESHOSP $1 AESMIE $1 AETOXGR $2;

    format AESEQ AESTDY AEENDY 8.;

    /* Subject 001 - Headache (Mild) */
    STUDYID='STUDY001'; DOMAIN='AE'; USUBJID='STUDY001-001-001'; AESEQ=1;
    AETERM='Headache'; AEDECOD='Headache';
    AESOC='Nervous system disorders'; AESOCCD='10029205';
    AEHLT='Headaches'; AEHLTCD='10019231';
    AESTDTC='2024-01-20'; AEENDTC='2024-01-22';
    AESTDY=6; AEENDY=8;
    AESEV='MILD'; AESER='N'; AEREL='POSSIBLE';
    AEACN='NONE'; AEOUT='RECOVERED/RESOLVED';
    AESCONG='N'; AESDISAB='N'; AESDTH='N'; AESHOSP='N'; AESMIE='N';
    AETOXGR='1';
    output;

    /* Subject 001 - Nausea (Moderate) */
    AESEQ=2;
    AETERM='Nausea'; AEDECOD='Nausea';
    AESOC='Gastrointestinal disorders'; AESOCCD='10017947';
    AEHLT='Nausea and vomiting symptoms'; AEHLTCD='10028813';
    AESTDTC='2024-02-15'; AEENDTC='2024-02-18';
    AESTDY=32; AEENDY=35;
    AESEV='MODERATE'; AESER='N'; AEREL='PROBABLE';
    AEACN='DOSE REDUCED'; AEOUT='RECOVERED/RESOLVED';
    AESCONG='N'; AESDISAB='N'; AESDTH='N'; AESHOSP='N'; AESMIE='N';
    AETOXGR='2';
    output;

    /* Subject 002 - Fatigue (Mild) */
    USUBJID='STUDY001-001-002'; AESEQ=1;
    AETERM='Fatigue'; AEDECOD='Fatigue';
    AESOC='General disorders and administration site conditions'; AESOCCD='10018065';
    AEHLT='Fatigue and asthenia'; AEHLTCD='10016256';
    AESTDTC='2024-01-25'; AEENDTC='2024-02-10';
    AESTDY=6; AEENDY=22;
    AESEV='MILD'; AESER='N'; AEREL='POSSIBLE';
    AEACN='NONE'; AEOUT='RECOVERED/RESOLVED';
    AESCONG='N'; AESDISAB='N'; AESDTH='N'; AESHOSP='N'; AESMIE='N';
    AETOXGR='1';
    output;

    /* Subject 003 - Dizziness (Mild) */
    USUBJID='STUDY001-001-003'; AESEQ=1;
    AETERM='Dizziness'; AEDECOD='Dizziness';
    AESOC='Nervous system disorders'; AESOCCD='10029205';
    AEHLT='Dizziness and giddiness'; AEHLTCD='10013573';
    AESTDTC='2024-02-05'; AEENDTC='2024-02-07';
    AESTDY=12; AEENDY=14;
    AESEV='MILD'; AESER='N'; AEREL='UNLIKELY';
    AEACN='NONE'; AEOUT='RECOVERED/RESOLVED';
    AESCONG='N'; AESDISAB='N'; AESDTH='N'; AESHOSP='N'; AESMIE='N';
    AETOXGR='1';
    output;

    /* Subject 004 - Rash (Severe, led to discontinuation) */
    USUBJID='STUDY001-001-004'; AESEQ=1;
    AETERM='Rash generalized'; AEDECOD='Rash';
    AESOC='Skin and subcutaneous tissue disorders'; AESOCCD='10040785';
    AEHLT='Rash, eruption and exanthema'; AEHLTCD='10037649';
    AESTDTC='2024-04-01'; AEENDTC='2024-04-20';
    AESTDY=60; AEENDY=79;
    AESEV='SEVERE'; AESER='Y'; AEREL='PROBABLE';
    AEACN='DRUG WITHDRAWN'; AEOUT='RECOVERED/RESOLVED';
    AESCONG='N'; AESDISAB='N'; AESDTH='N'; AESHOSP='Y'; AESMIE='N';
    AETOXGR='3';
    output;

    /* Subject 005 - Cough (Mild) */
    USUBJID='STUDY001-001-005'; AESEQ=1;
    AETERM='Cough'; AEDECOD='Cough';
    AESOC='Respiratory, thoracic and mediastinal disorders'; AESOCCD='10038738';
    AEHLT='Cough and associated symptoms'; AEHLTCD='10011224';
    AESTDTC='2024-03-10'; AEENDTC='2024-03-15';
    AESTDY=34; AEENDY=39;
    AESEV='MILD'; AESER='N'; AEREL='NOT RELATED';
    AEACN='NONE'; AEOUT='RECOVERED/RESOLVED';
    AESCONG='N'; AESDISAB='N'; AESDTH='N'; AESHOSP='N'; AESMIE='N';
    AETOXGR='1';
    output;

    /* Subject 006 - Myocardial Infarction (Life-threatening, fatal) */
    USUBJID='STUDY001-002-006'; AESEQ=1;
    AETERM='Myocardial infarction'; AEDECOD='Myocardial infarction';
    AESOC='Cardiac disorders'; AESOCCD='10007541';
    AEHLT='Myocardial infarction and related conditions'; AEHLTCD='10028596';
    AESTDTC='2024-05-18'; AEENDTC='2024-05-20';
    AESTDY=98; AEENDY=100;
    AESEV='SEVERE'; AESER='Y'; AEREL='UNLIKELY';
    AEACN='DRUG WITHDRAWN'; AEOUT='FATAL';
    AESCONG='N'; AESDISAB='N'; AESDTH='Y'; AESHOSP='Y'; AESMIE='Y';
    AETOXGR='5';
    output;

    /* Subject 007 - Upper respiratory tract infection (Moderate) */
    USUBJID='STUDY001-002-007'; AESEQ=1;
    AETERM='Upper respiratory tract infection'; AEDECOD='Upper respiratory tract infection';
    AESOC='Infections and infestations'; AESOCCD='10021881';
    AEHLT='Upper respiratory tract infections'; AEHLTCD='10046306';
    AESTDTC='2024-04-20'; AEENDTC='2024-05-05';
    AESTDY=66; AEENDY=81;
    AESEV='MODERATE'; AESER='N'; AEREL='NOT RELATED';
    AEACN='CONCOMITANT THERAPY'; AEOUT='RECOVERED/RESOLVED';
    AESCONG='N'; AESDISAB='N'; AESDTH='N'; AESHOSP='N'; AESMIE='N';
    AETOXGR='2';
    output;

    /* Subject 008 - Arthralgia (Mild) */
    USUBJID='STUDY001-002-008'; AESEQ=1;
    AETERM='Arthralgia'; AEDECOD='Arthralgia';
    AESOC='Musculoskeletal and connective tissue disorders'; AESOCCD='10028395';
    AEHLT='Joint pain and discomfort'; AEHLTCD='10023222';
    AESTDTC='2024-03-15'; AEENDTC='2024-03-25';
    AESTDY=25; AEENDY=35;
    AESEV='MILD'; AESER='N'; AEREL='POSSIBLE';
    AEACN='CONCOMITANT THERAPY'; AEOUT='RECOVERED/RESOLVED';
    AESCONG='N'; AESDISAB='N'; AESDTH='N'; AESHOSP='N'; AESMIE='N';
    AETOXGR='1';
    output;

    /* Subject 009 - Diarrhea (Moderate) */
    USUBJID='STUDY001-002-009'; AESEQ=1;
    AETERM='Diarrhea'; AEDECOD='Diarrhea';
    AESOC='Gastrointestinal disorders'; AESOCCD='10017947';
    AEHLT='Diarrhea'; AEHLTCD='10012735';
    AESTDTC='2024-03-10'; AEENDTC='2024-03-14';
    AESTDY=14; AEENDY=18;
    AESEV='MODERATE'; AESER='N'; AEREL='PROBABLE';
    AEACN='DOSE NOT CHANGED'; AEOUT='RECOVERED/RESOLVED';
    AESCONG='N'; AESDISAB='N'; AESDTH='N'; AESHOSP='N'; AESMIE='N';
    AETOXGR='2';
    output;

    /* Subject 009 - Insomnia (Mild) */
    AESEQ=2;
    AETERM='Insomnia'; AEDECOD='Insomnia';
    AESOC='Psychiatric disorders'; AESOCCD='10037175';
    AEHLT='Sleep disorders and disturbances'; AEHLTCD='10041242';
    AESTDTC='2024-04-05'; AEENDTC='2024-04-15';
    AESTDY=40; AEENDY=50;
    AESEV='MILD'; AESER='N'; AEREL='POSSIBLE';
    AEACN='NONE'; AEOUT='RECOVERED/RESOLVED';
    AESCONG='N'; AESDISAB='N'; AESDTH='N'; AESHOSP='N'; AESMIE='N';
    AETOXGR='1';
    output;

    /* Subject 010 - Back pain (Mild) */
    USUBJID='STUDY001-002-010'; AESEQ=1;
    AETERM='Back pain'; AEDECOD='Back pain';
    AESOC='Musculoskeletal and connective tissue disorders'; AESOCCD='10028395';
    AEHLT='Musculoskeletal pain'; AEHLTCD='10028391';
    AESTDTC='2024-05-15'; AEENDTC='';
    AESTDY=76; AEENDY=.;
    AESEV='MILD'; AESER='N'; AEREL='UNLIKELY';
    AEACN='NONE'; AEOUT='NOT RECOVERED/NOT RESOLVED';
    AESCONG='N'; AESDISAB='N'; AESDTH='N'; AESHOSP='N'; AESMIE='N';
    AETOXGR='1';
    output;
run;

/* Sort by subject and sequence */
proc sort data=ae;
    by USUBJID AESEQ;
run;

/* Display dataset */
proc print data=ae(obs=10);
    title 'SDTM Adverse Events Dataset - First 10 Records';
run;
