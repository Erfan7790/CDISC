/********************************************************************************
* Program: create_sdtm_vs.sas
* Purpose: Create mock SDTM Vital Signs (VS) dataset
* Author: ADaM Pipeline
* Date: 2025-11-23
********************************************************************************/

data vs;
    length STUDYID $20 DOMAIN $2 USUBJID $40 VSSEQ 8
           VSTESTCD $8 VSTEST $40 VSPOS $40 VSLOC $40
           VSORRES $20 VSORRESU $20 VSSTRESC $20 VSSTRESN 8
           VSSTRESU $20 VSSTAT $20 VSDTC $10 VSDY 8
           VISITNUM 8 VISIT $40 VSBLFL $1;

    format VSSEQ VSSTRESN VSDY VISITNUM 8.2;

    /* Subject 001 - Baseline */
    STUDYID='STUDY001'; DOMAIN='VS'; USUBJID='STUDY001-001-001';
    VISITNUM=1; VISIT='Baseline'; VSDTC='2024-01-10'; VSDY=-5; VSBLFL='Y';
    VSPOS='SITTING'; VSLOC='ARM'; VSSTAT='';

    /* Systolic Blood Pressure */
    VSSEQ=1; VSTESTCD='SYSBP'; VSTEST='Systolic Blood Pressure';
    VSORRES='128'; VSORRESU='mmHg'; VSSTRESC='128'; VSSTRESN=128; VSSTRESU='mmHg';
    output;

    /* Diastolic Blood Pressure */
    VSSEQ=2; VSTESTCD='DIABP'; VSTEST='Diastolic Blood Pressure';
    VSORRES='82'; VSORRESU='mmHg'; VSSTRESC='82'; VSSTRESN=82; VSSTRESU='mmHg';
    output;

    /* Heart Rate */
    VSSEQ=3; VSTESTCD='HR'; VSTEST='Heart Rate'; VSLOC='';
    VSORRES='72'; VSORRESU='beats/min'; VSSTRESC='72'; VSSTRESN=72; VSSTRESU='beats/min';
    output;

    /* Respiratory Rate */
    VSSEQ=4; VSTESTCD='RESP'; VSTEST='Respiratory Rate';
    VSORRES='16'; VSORRESU='breaths/min'; VSSTRESC='16'; VSSTRESN=16; VSSTRESU='breaths/min';
    output;

    /* Temperature */
    VSSEQ=5; VSTESTCD='TEMP'; VSTEST='Temperature'; VSPOS=''; VSLOC='ORAL';
    VSORRES='36.8'; VSORRESU='C'; VSSTRESC='36.8'; VSSTRESN=36.8; VSSTRESU='C';
    output;

    /* Weight */
    VSSEQ=6; VSTESTCD='WEIGHT'; VSTEST='Weight'; VSPOS='STANDING'; VSLOC='';
    VSORRES='78.5'; VSORRESU='kg'; VSSTRESC='78.5'; VSSTRESN=78.5; VSSTRESU='kg';
    output;

    /* Height */
    VSSEQ=7; VSTESTCD='HEIGHT'; VSTEST='Height';
    VSORRES='175'; VSORRESU='cm'; VSSTRESC='175'; VSSTRESN=175; VSSTRESU='cm';
    output;

    /* Subject 001 - Week 4 */
    VISITNUM=4; VISIT='Week 4'; VSDTC='2024-02-12'; VSDY=29; VSBLFL='';
    VSPOS='SITTING'; VSLOC='ARM';

    VSSEQ=8; VSTESTCD='SYSBP'; VSTEST='Systolic Blood Pressure';
    VSORRES='125'; VSORRESU='mmHg'; VSSTRESC='125'; VSSTRESN=125; VSSTRESU='mmHg';
    output;

    VSSEQ=9; VSTESTCD='DIABP'; VSTEST='Diastolic Blood Pressure';
    VSORRES='80'; VSORRESU='mmHg'; VSSTRESC='80'; VSSTRESN=80; VSSTRESU='mmHg';
    output;

    VSSEQ=10; VSTESTCD='HR'; VSTEST='Heart Rate'; VSLOC='';
    VSORRES='70'; VSORRESU='beats/min'; VSSTRESC='70'; VSSTRESN=70; VSSTRESU='beats/min';
    output;

    VSSEQ=11; VSTESTCD='WEIGHT'; VSTEST='Weight'; VSPOS='STANDING';
    VSORRES='77.8'; VSORRESU='kg'; VSSTRESC='77.8'; VSSTRESN=77.8; VSSTRESU='kg';
    output;

    /* Subject 002 - Baseline */
    USUBJID='STUDY001-001-002';
    VISITNUM=1; VISIT='Baseline'; VSDTC='2024-01-15'; VSDY=-5; VSBLFL='Y';
    VSPOS='SITTING'; VSLOC='ARM';

    VSSEQ=12; VSTESTCD='SYSBP'; VSTEST='Systolic Blood Pressure';
    VSORRES='118'; VSORRESU='mmHg'; VSSTRESC='118'; VSSTRESN=118; VSSTRESU='mmHg';
    output;

    VSSEQ=13; VSTESTCD='DIABP'; VSTEST='Diastolic Blood Pressure';
    VSORRES='75'; VSORRESU='mmHg'; VSSTRESC='75'; VSSTRESN=75; VSSTRESU='mmHg';
    output;

    VSSEQ=14; VSTESTCD='HR'; VSTEST='Heart Rate'; VSLOC='';
    VSORRES='68'; VSORRESU='beats/min'; VSSTRESC='68'; VSSTRESN=68; VSSTRESU='beats/min';
    output;

    VSSEQ=15; VSTESTCD='WEIGHT'; VSTEST='Weight'; VSPOS='STANDING';
    VSORRES='65.2'; VSORRESU='kg'; VSSTRESC='65.2'; VSSTRESN=65.2; VSSTRESU='kg';
    output;

    VSSEQ=16; VSTESTCD='HEIGHT'; VSTEST='Height';
    VSORRES='162'; VSORRESU='cm'; VSSTRESC='162'; VSSTRESN=162; VSSTRESU='cm';
    output;

    /* Subject 003 - Baseline */
    USUBJID='STUDY001-001-003';
    VISITNUM=1; VISIT='Baseline'; VSDTC='2024-01-20'; VSDY=-5; VSBLFL='Y';
    VSPOS='SITTING'; VSLOC='ARM';

    VSSEQ=17; VSTESTCD='SYSBP'; VSTEST='Systolic Blood Pressure';
    VSORRES='142'; VSORRESU='mmHg'; VSSTRESC='142'; VSSTRESN=142; VSSTRESU='mmHg';
    output;

    VSSEQ=18; VSTESTCD='DIABP'; VSTEST='Diastolic Blood Pressure';
    VSORRES='88'; VSORRESU='mmHg'; VSSTRESC='88'; VSSTRESN=88; VSSTRESU='mmHg';
    output;

    VSSEQ=19; VSTESTCD='HR'; VSTEST='Heart Rate'; VSLOC='';
    VSORRES='75'; VSORRESU='beats/min'; VSSTRESC='75'; VSSTRESN=75; VSSTRESU='beats/min';
    output;

    VSSEQ=20; VSTESTCD='WEIGHT'; VSTEST='Weight'; VSPOS='STANDING';
    VSORRES='82.3'; VSORRESU='kg'; VSSTRESC='82.3'; VSSTRESN=82.3; VSSTRESU='kg';
    output;

    VSSEQ=21; VSTESTCD='HEIGHT'; VSTEST='Height';
    VSORRES='178'; VSORRESU='cm'; VSSTRESC='178'; VSSTRESN=178; VSSTRESU='cm';
    output;

    /* Subject 004 - Baseline */
    USUBJID='STUDY001-001-004';
    VISITNUM=1; VISIT='Baseline'; VSDTC='2024-01-28'; VSDY=-4; VSBLFL='Y';
    VSPOS='SITTING'; VSLOC='ARM';

    VSSEQ=22; VSTESTCD='SYSBP'; VSTEST='Systolic Blood Pressure';
    VSORRES='115'; VSORRESU='mmHg'; VSSTRESC='115'; VSSTRESN=115; VSSTRESU='mmHg';
    output;

    VSSEQ=23; VSTESTCD='DIABP'; VSTEST='Diastolic Blood Pressure';
    VSORRES='72'; VSORRESU='mmHg'; VSSTRESC='72'; VSSTRESN=72; VSSTRESU='mmHg';
    output;

    VSSEQ=24; VSTESTCD='HR'; VSTEST='Heart Rate'; VSLOC='';
    VSORRES='65'; VSORRESU='beats/min'; VSSTRESC='65'; VSSTRESN=65; VSSTRESU='beats/min';
    output;

    VSSEQ=25; VSTESTCD='WEIGHT'; VSTEST='Weight'; VSPOS='STANDING';
    VSORRES='58.7'; VSORRESU='kg'; VSSTRESC='58.7'; VSSTRESN=58.7; VSSTRESU='kg';
    output;

    VSSEQ=26; VSTESTCD='HEIGHT'; VSTEST='Height';
    VSORRES='168'; VSORRESU='cm'; VSSTRESC='168'; VSSTRESN=168; VSSTRESU='cm';
    output;

    /* Subject 005 - Baseline */
    USUBJID='STUDY001-001-005';
    VISITNUM=1; VISIT='Baseline'; VSDTC='2024-02-01'; VSDY=-4; VSBLFL='Y';
    VSPOS='SITTING'; VSLOC='ARM';

    VSSEQ=27; VSTESTCD='SYSBP'; VSTEST='Systolic Blood Pressure';
    VSORRES='135'; VSORRESU='mmHg'; VSSTRESC='135'; VSSTRESN=135; VSSTRESU='mmHg';
    output;

    VSSEQ=28; VSTESTCD='DIABP'; VSTEST='Diastolic Blood Pressure';
    VSORRES='85'; VSORRESU='mmHg'; VSSTRESC='85'; VSSTRESN=85; VSSTRESU='mmHg';
    output;

    VSSEQ=29; VSTESTCD='HR'; VSTEST='Heart Rate'; VSLOC='';
    VSORRES='78'; VSORRESU='beats/min'; VSSTRESC='78'; VSSTRESN=78; VSSTRESU='beats/min';
    output;

    VSSEQ=30; VSTESTCD='WEIGHT'; VSTEST='Weight'; VSPOS='STANDING';
    VSORRES='88.4'; VSORRESU='kg'; VSSTRESC='88.4'; VSSTRESN=88.4; VSSTRESU='kg';
    output;

    VSSEQ=31; VSTESTCD='HEIGHT'; VSTEST='Height';
    VSORRES='180'; VSORRESU='cm'; VSSTRESC='180'; VSSTRESN=180; VSSTRESU='cm';
    output;
run;

/* Sort dataset */
proc sort data=vs;
    by USUBJID VISITNUM VSSEQ;
run;

/* Display dataset */
proc print data=vs(obs=20);
    title 'SDTM Vital Signs Dataset - First 20 Records';
run;
