/******************************************************************************
 * Program: generate_mock_data.sas
 * Purpose: Generate mock raw clinical trial data for SDTM transformation
 * Author: SDTM Development Team
 * Date: 2025-11-06
 *
 * Description: Creates realistic mock data for a clinical trial including:
 *              - Demographics
 *              - Adverse Events
 *              - Vital Signs
 *              - Laboratory Tests
 *              - Drug Exposure
 ******************************************************************************/

/* Include macro library */
%include "/home/user/SDTM/codes/macro_library.sas";

/* Set up library references */
%set_libnames(root_path=/home/user/SDTM);

%log_process_start(process_name=Mock Data Generation);

/******************************************************************************
 * Generate Demographics Raw Data
 ******************************************************************************/
data raw.demographics;
    call streaminit(12345); /* Set seed for reproducibility */

    length
        SITEID 8
        SUBJID 8
        INITIALS $3
        SEX $6
        RACE $20
        ETHNIC $20
        COUNTRY $3
        ARM $30
        ARMCD $8
    ;

    format BIRTHDT RFSTDTC RFENDTC date9.;

    /* Generate 100 subjects across 5 sites */
    do SITEID = 1 to 5;
        do SUBJID = 1 to 20;

            /* Subject initials */
            INITIALS = byte(65 + rand('integer', 25)) ||
                       byte(65 + rand('integer', 25)) ||
                       byte(65 + rand('integer', 25));

            /* Demographics */
            if rand('uniform') < 0.52 then SEX = 'Female';
            else SEX = 'Male';

            /* Race distribution */
            _race_rand = rand('uniform');
            if _race_rand < 0.75 then RACE = 'White';
            else if _race_rand < 0.90 then RACE = 'Black or African American';
            else if _race_rand < 0.95 then RACE = 'Asian';
            else RACE = 'Other';

            /* Ethnicity */
            if rand('uniform') < 0.15 then ETHNIC = 'Hispanic or Latino';
            else ETHNIC = 'Not Hispanic or Latino';

            /* Country */
            COUNTRY = 'USA';

            /* Birth date - Age range 18-75 */
            BIRTHDT = '01JAN2025'd - (365.25 * (18 + rand('integer', 57))) - rand('integer', 365);

            /* Treatment arm randomization */
            _arm_rand = rand('uniform');
            if _arm_rand < 0.33 then do;
                ARM = 'Placebo';
                ARMCD = 'PLACEBO';
            end;
            else if _arm_rand < 0.66 then do;
                ARM = 'Treatment A - Low Dose';
                ARMCD = 'TRT_A_L';
            end;
            else do;
                ARM = 'Treatment A - High Dose';
                ARMCD = 'TRT_A_H';
            end;

            /* Study dates */
            RFSTDTC = '01JUN2024'd + rand('integer', 150);
            RFENDTC = RFSTDTC + 84 + rand('integer', 30); /* ~12 week study */

            /* Informed consent date */
            RFICDTC = RFSTDTC - rand('integer', 7);

            output;
        end;
    end;

    drop _race_rand _arm_rand;
run;

%check_dataset(dsn=raw.demographics);

/******************************************************************************
 * Generate Adverse Events Raw Data
 ******************************************************************************/
data raw.adverse_events;
    call streaminit(23456);

    length
        SITEID 8
        SUBJID 8
        AETERM $200
        AESEV $8
        AEREL $20
        AEOUT $20
        AEACN $50
    ;

    format AESTDT AEENDT date9.;

    array ae_terms[15] $200 _temporary_ (
        'Headache'
        'Nausea'
        'Fatigue'
        'Dizziness'
        'Diarrhea'
        'Upper Respiratory Infection'
        'Back Pain'
        'Insomnia'
        'Anxiety'
        'Rash'
        'Vomiting'
        'Muscle Pain'
        'Cough'
        'Fever'
        'Constipation'
    );

    /* Set merge with demographics to get subject pool */
    set raw.demographics;

    /* Each subject has 0-4 adverse events */
    num_aes = rand('binomial', 0.6, 4); /* 60% chance per AE, up to 4 */

    if num_aes > 0 then do i = 1 to num_aes;
        AESEQ = i;

        /* Random AE term */
        AETERM = ae_terms[rand('integer', 15)];

        /* Severity */
        _sev_rand = rand('uniform');
        if _sev_rand < 0.6 then AESEV = 'MILD';
        else if _sev_rand < 0.9 then AESEV = 'MODERATE';
        else AESEV = 'SEVERE';

        /* Relationship to study drug */
        _rel_rand = rand('uniform');
        if _rel_rand < 0.3 then AEREL = 'NOT RELATED';
        else if _rel_rand < 0.6 then AEREL = 'POSSIBLY RELATED';
        else if _rel_rand < 0.85 then AEREL = 'PROBABLY RELATED';
        else AEREL = 'RELATED';

        /* Start date (during study period) */
        AESTDT = RFSTDTC + rand('integer', intck('day', RFSTDTC, RFENDTC));

        /* Duration 1-30 days */
        duration = 1 + rand('integer', 29);
        AEENDT = AESTDT + duration;
        if AEENDT > RFENDTC then AEENDT = RFENDTC;

        /* Outcome */
        _out_rand = rand('uniform');
        if _out_rand < 0.7 then AEOUT = 'RECOVERED';
        else if _out_rand < 0.85 then AEOUT = 'RECOVERING';
        else if _out_rand < 0.95 then AEOUT = 'NOT RECOVERED';
        else AEOUT = 'UNKNOWN';

        /* Action taken */
        if AESEV = 'SEVERE' then do;
            if rand('uniform') < 0.5 then AEACN = 'DRUG WITHDRAWN';
            else AEACN = 'DOSE REDUCED';
        end;
        else if AESEV = 'MODERATE' then do;
            if rand('uniform') < 0.3 then AEACN = 'DOSE REDUCED';
            else if rand('uniform') < 0.5 then AEACN = 'DOSE NOT CHANGED';
            else AEACN = 'NONE';
        end;
        else AEACN = 'NONE';

        output;
    end;

    keep SITEID SUBJID AESEQ AETERM AESEV AEREL AESTDT AEENDT AEOUT AEACN;
run;

%check_dataset(dsn=raw.adverse_events);

/******************************************************************************
 * Generate Vital Signs Raw Data
 ******************************************************************************/
data raw.vital_signs;
    call streaminit(34567);

    length
        SITEID 8
        SUBJID 8
        VISIT $20
        VSTEST $40
    ;

    format VSDT date9.;

    array visit_names[6] $20 _temporary_ (
        'Screening'
        'Baseline'
        'Week 4'
        'Week 8'
        'Week 12'
        'Follow-up'
    );

    array visit_days[6] _temporary_ (-7, 1, 28, 56, 84, 98);

    set raw.demographics;

    /* Generate vital signs for each visit */
    do visit_num = 1 to 6;
        VISIT = visit_names[visit_num];
        VISITNUM = visit_num;
        VSDT = RFSTDTC + visit_days[visit_num];

        /* Skip if date is beyond study end */
        if VSDT <= RFENDTC then do;

            /* Systolic Blood Pressure */
            VSTEST = 'Systolic Blood Pressure';
            VSTESTCD = 'SYSBP';
            VSORRES = 110 + rand('normal', 15) * 10; /* Mean 110, SD 10 */
            VSORRESU = 'mmHg';
            output;

            /* Diastolic Blood Pressure */
            VSTEST = 'Diastolic Blood Pressure';
            VSTESTCD = 'DIABP';
            VSORRES = 70 + rand('normal', 10) * 5; /* Mean 70, SD 5 */
            VSORRESU = 'mmHg';
            output;

            /* Heart Rate */
            VSTEST = 'Heart Rate';
            VSTESTCD = 'HR';
            VSORRES = 72 + rand('normal', 12) * 8; /* Mean 72, SD 8 */
            VSORRESU = 'beats/min';
            output;

            /* Temperature */
            VSTEST = 'Temperature';
            VSTESTCD = 'TEMP';
            VSORRES = 36.5 + rand('normal') * 0.5; /* Mean 36.5, SD 0.5 */
            VSORRESU = 'C';
            output;

            /* Weight (with slight variation over time) */
            VSTEST = 'Weight';
            VSTESTCD = 'WEIGHT';
            if visit_num = 1 then do;
                base_weight = 65 + rand('normal', 15) * 15; /* Mean 65kg, SD 15kg */
                call symputx('wt_' || compress(put(SITEID, 3.)) || '_' || compress(put(SUBJID, 3.)), base_weight);
            end;
            else do;
                base_weight = symget('wt_' || compress(put(SITEID, 3.)) || '_' || compress(put(SUBJID, 3.)));
                base_weight = input(base_weight, 8.);
            end;
            VSORRES = base_weight + rand('normal') * 2; /* Slight variation */
            VSORRESU = 'kg';
            output;

            /* Height (constant) */
            if visit_num = 1 then do;
                VSTEST = 'Height';
                VSTESTCD = 'HEIGHT';
                VSORRES = 160 + rand('normal', 15) * 10; /* Mean 170cm, SD 10cm */
                VSORRESU = 'cm';
                output;
            end;
        end;
    end;

    keep SITEID SUBJID VISIT VISITNUM VSDT VSTEST VSTESTCD VSORRES VSORRESU;
run;

%check_dataset(dsn=raw.vital_signs);

/******************************************************************************
 * Generate Laboratory Test Raw Data
 ******************************************************************************/
data raw.laboratory;
    call streaminit(45678);

    length
        SITEID 8
        SUBJID 8
        VISIT $20
        LBTEST $50
        LBCAT $30
    ;

    format LBDT date9.;

    array visit_names[6] $20 _temporary_ (
        'Screening'
        'Baseline'
        'Week 4'
        'Week 8'
        'Week 12'
        'Follow-up'
    );

    array visit_days[6] _temporary_ (-7, 1, 28, 56, 84, 98);

    set raw.demographics;

    /* Generate lab tests for each visit */
    do visit_num = 1 to 6;
        VISIT = visit_names[visit_num];
        VISITNUM = visit_num;
        LBDT = RFSTDTC + visit_days[visit_num];

        if LBDT <= RFENDTC then do;

            /* Hematology */
            LBCAT = 'HEMATOLOGY';

            /* Hemoglobin */
            LBTEST = 'Hemoglobin';
            LBTESTCD = 'HGB';
            if SEX = 'Male' then LBORRES = 14 + rand('normal') * 2;
            else LBORRES = 12.5 + rand('normal') * 1.5;
            LBORRESU = 'g/dL';
            LBORNRLO = '12.0';
            LBORNRHI = '16.0';
            output;

            /* White Blood Cell Count */
            LBTEST = 'White Blood Cell Count';
            LBTESTCD = 'WBC';
            LBORRES = 7 + rand('normal') * 2;
            LBORRESU = '10^9/L';
            LBORNRLO = '4.0';
            LBORNRHI = '11.0';
            output;

            /* Platelet Count */
            LBTEST = 'Platelet Count';
            LBTESTCD = 'PLAT';
            LBORRES = 250 + rand('normal') * 50;
            LBORRESU = '10^9/L';
            LBORNRLO = '150';
            LBORNRHI = '400';
            output;

            /* Chemistry */
            LBCAT = 'CHEMISTRY';

            /* Glucose */
            LBTEST = 'Glucose';
            LBTESTCD = 'GLUC';
            LBORRES = 95 + rand('normal') * 10;
            LBORRESU = 'mg/dL';
            LBORNRLO = '70';
            LBORNRHI = '100';
            output;

            /* Creatinine */
            LBTEST = 'Creatinine';
            LBTESTCD = 'CREAT';
            LBORRES = 1.0 + rand('normal') * 0.2;
            LBORRESU = 'mg/dL';
            LBORNRLO = '0.7';
            LBORNRHI = '1.3';
            output;

            /* ALT (Alanine Aminotransferase) */
            LBTEST = 'Alanine Aminotransferase';
            LBTESTCD = 'ALT';
            LBORRES = 25 + rand('normal') * 10;
            LBORRESU = 'U/L';
            LBORNRLO = '7';
            LBORNRHI = '56';
            output;

            /* AST (Aspartate Aminotransferase) */
            LBTEST = 'Aspartate Aminotransferase';
            LBTESTCD = 'AST';
            LBORRES = 23 + rand('normal') * 8;
            LBORRESU = 'U/L';
            LBORNRLO = '10';
            LBORNRHI = '40';
            output;

            /* Total Bilirubin */
            LBTEST = 'Bilirubin';
            LBTESTCD = 'BILI';
            LBORRES = 0.8 + rand('normal') * 0.3;
            LBORRESU = 'mg/dL';
            LBORNRLO = '0.3';
            LBORNRHI = '1.2';
            output;
        end;
    end;

    keep SITEID SUBJID VISIT VISITNUM LBDT LBCAT LBTEST LBTESTCD
         LBORRES LBORRESU LBORNRLO LBORNRHI;
run;

%check_dataset(dsn=raw.laboratory);

/******************************************************************************
 * Generate Drug Exposure Raw Data
 ******************************************************************************/
data raw.drug_exposure;
    call streaminit(56789);

    length
        SITEID 8
        SUBJID 8
        EXTRT $50
    ;

    format EXSTDT EXENDT date9.;

    set raw.demographics;

    /* Set treatment based on randomization arm */
    if ARMCD = 'PLACEBO' then do;
        EXTRT = 'Placebo';
        EXDOSE = .;
        EXDOSU = '';
    end;
    else if ARMCD = 'TRT_A_L' then do;
        EXTRT = 'Treatment A';
        EXDOSE = 50;
        EXDOSU = 'mg';
    end;
    else if ARMCD = 'TRT_A_H' then do;
        EXTRT = 'Treatment A';
        EXDOSE = 100;
        EXDOSU = 'mg';
    end;

    EXDOSFRQ = 'QD'; /* Once daily */
    EXROUTE = 'ORAL';
    EXSTDT = RFSTDTC;

    /* Most subjects complete treatment, some discontinue early */
    if rand('uniform') < 0.85 then do;
        EXENDT = RFENDTC;
        EXONGO = 'N';
    end;
    else do;
        /* Early discontinuation */
        EXENDT = EXSTDT + rand('integer', intck('day', RFSTDTC, RFENDTC));
        EXONGO = 'N';
    end;

    keep SITEID SUBJID EXTRT EXDOSE EXDOSU EXDOSFRQ EXROUTE EXSTDT EXENDT EXONGO;
run;

%check_dataset(dsn=raw.drug_exposure);

/******************************************************************************
 * Print summary of generated data
 ******************************************************************************/
title 'Mock Data Generation Summary';

proc sql;
    select
        'Demographics' as Dataset,
        count(*) as Records
    from raw.demographics

    union all

    select
        'Adverse Events' as Dataset,
        count(*) as Records
    from raw.adverse_events

    union all

    select
        'Vital Signs' as Dataset,
        count(*) as Records
    from raw.vital_signs

    union all

    select
        'Laboratory' as Dataset,
        count(*) as Records
    from raw.laboratory

    union all

    select
        'Drug Exposure' as Dataset,
        count(*) as Records
    from raw.drug_exposure;
quit;

title;

%log_process_end(process_name=Mock Data Generation);

/******************************************************************************
 * End of generate_mock_data.sas
 ******************************************************************************/
