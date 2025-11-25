# SDTM Data Specifications

## Document Information

**Study**: STUDY001 - Mock Clinical Trial
**Version**: 1.0
**Date**: 2025-11-06
**Author**: SDTM Development Team

## Purpose

This document provides detailed specifications for all SDTM domains implemented in this project, including variable definitions, controlled terminology, and data transformations.

## Table of Contents

1. [General Conventions](#general-conventions)
2. [DM - Demographics](#dm---demographics)
3. [AE - Adverse Events](#ae---adverse-events)
4. [VS - Vital Signs](#vs---vital-signs)
5. [LB - Laboratory Test Results](#lb---laboratory-test-results)
6. [EX - Exposure](#ex---exposure)
7. [Controlled Terminology](#controlled-terminology)

---

## General Conventions

### Date/Time Format

- All dates use ISO 8601 format: `YYYY-MM-DD`
- Partial dates are supported (e.g., `YYYY-MM`, `YYYY`)
- DateTime format: `YYYY-MM-DDTHH:MM:SS`

### Study Day Calculation

- Study Day 1 = Reference Start Date (RFSTDTC)
- Days before reference start are negative
- **No Day 0**: Days increment from -1 to 1

### Subject Identification

- **USUBJID Format**: `STUDY001-SSS-SSSSSSSS`
  - Study: STUDY001
  - Site: 3-digit zero-padded site number
  - Subject: 8-digit zero-padded subject number

### Missing Values

- Numeric: `.` (SAS missing)
- Character: Empty string `""`

---

## DM - Demographics

### Domain Description

The Demographics domain contains one record per subject, including demographic characteristics, study participation dates, and treatment assignment.

### Dataset Sorting

**Sort Keys**: USUBJID

### Variable Specifications

| Variable | Type | Length | Label | Core | Source |
|----------|------|--------|-------|------|--------|
| STUDYID | Char | 12 | Study Identifier | Req | Assigned |
| DOMAIN | Char | 2 | Domain Abbreviation | Req | Constant: "DM" |
| USUBJID | Char | 40 | Unique Subject Identifier | Req | Derived |
| SUBJID | Char | 8 | Subject Identifier for the Study | Req | RAW.SUBJID |
| RFSTDTC | Char | 10 | Subject Reference Start Date/Time | Exp | RAW.RFSTDTC |
| RFENDTC | Char | 10 | Subject Reference End Date/Time | Exp | RAW.RFENDTC |
| RFXSTDTC | Char | 10 | Date/Time of First Study Treatment | Exp | Derived from EX |
| RFXENDTC | Char | 10 | Date/Time of Last Study Treatment | Exp | Derived from EX |
| RFICDTC | Char | 10 | Date/Time of Informed Consent | Exp | RAW.RFICDTC |
| RFPENDTC | Char | 10 | Date/Time of End of Participation | Exp | RAW.RFENDTC |
| DTHDTC | Char | 10 | Date/Time of Death | Perm | RAW.DTHDTC |
| DTHFL | Char | 1 | Subject Death Flag | Perm | Derived |
| SITEID | Char | 6 | Study Site Identifier | Exp | RAW.SITEID |
| BRTHDTC | Char | 10 | Date/Time of Birth | Perm | RAW.BIRTHDT |
| AGE | Num | 8 | Age | Exp | Derived |
| AGEU | Char | 5 | Age Units | Exp | Constant: "YEARS" |
| SEX | Char | 1 | Sex | Req | RAW.SEX |
| RACE | Char | 50 | Race | Exp | RAW.RACE |
| ETHNIC | Char | 40 | Ethnicity | Perm | RAW.ETHNIC |
| ARMCD | Char | 20 | Planned Arm Code | Exp | RAW.ARMCD |
| ARM | Char | 200 | Description of Planned Arm | Req | RAW.ARM |
| ACTARMCD | Char | 20 | Actual Arm Code | Perm | RAW.ARMCD |
| ACTARM | Char | 200 | Description of Actual Arm | Perm | RAW.ARM |
| ACTARMN | Num | 8 | Actual Arm Number | Perm | Derived |
| COUNTRY | Char | 3 | Country | Exp | RAW.COUNTRY |
| DMDTC | Char | 10 | Date/Time of Collection | Perm | RAW.RFICDTC |
| DMDY | Num | 8 | Study Day of Collection | Perm | Derived |
| INITIALS | Char | 3 | Subject Initials | Perm | RAW.INITIALS |

### Derivations

**USUBJID**:
```
USUBJID = STUDY001-[SITEID(Z3)]-[SITEID*10000+SUBJID(Z8)]
```

**AGE**:
```
AGE = floor(yrdif(BIRTHDT, RFICDTC, 'AGE'))
```

**DMDY**:
```
DMDY = DMDTC - RFSTDTC
if DMDY >= 0 then DMDY = DMDY + 1
```

---

## AE - Adverse Events

### Domain Description

Records of adverse events experienced by subjects during the study.

### Dataset Sorting

**Sort Keys**: USUBJID, AESEQ

### Variable Specifications

| Variable | Type | Length | Label | Core | Source |
|----------|------|--------|-------|------|--------|
| STUDYID | Char | 12 | Study Identifier | Req | From DM |
| DOMAIN | Char | 2 | Domain Abbreviation | Req | Constant: "AE" |
| USUBJID | Char | 40 | Unique Subject Identifier | Req | From DM |
| AESEQ | Num | 8 | Sequence Number | Req | Derived |
| AETERM | Char | 200 | Reported Term for the Adverse Event | Req | RAW.AETERM |
| AEDECOD | Char | 200 | Dictionary-Derived Term | Req | MedDRA PT |
| AEBODSYS | Char | 200 | Body System or Organ Class | Exp | MedDRA SOC |
| AESEV | Char | 20 | Severity/Intensity | Perm | RAW.AESEV |
| AESER | Char | 1 | Serious Event | Exp | Derived |
| AEREL | Char | 20 | Causality | Exp | RAW.AEREL |
| AEACN | Char | 40 | Action Taken with Study Treatment | Perm | RAW.AEACN |
| AEOUT | Char | 40 | Outcome of Adverse Event | Exp | RAW.AEOUT |
| AESTDTC | Char | 10 | Start Date/Time of Adverse Event | Exp | RAW.AESTDT |
| AEENDTC | Char | 10 | End Date/Time of Adverse Event | Exp | RAW.AEENDT |
| AESTDY | Num | 8 | Study Day of Start of Adverse Event | Perm | Derived |
| AEENDY | Num | 8 | Study Day of End of Adverse Event | Perm | Derived |
| AEDUR | Num | 8 | Duration of Adverse Event (Days) | Perm | Derived |
| AEONGO | Char | 1 | Ongoing Adverse Event | Perm | Derived |
| AETOXGR | Char | 2 | Toxicity Grade | Perm | Derived |

### Body System Mapping

| Reported Term | Body System (AEBODSYS) |
|---------------|------------------------|
| Headache, Dizziness, Insomnia, Anxiety | NERVOUS SYSTEM DISORDERS |
| Nausea, Vomiting, Diarrhea, Constipation | GASTROINTESTINAL DISORDERS |
| Fatigue | GENERAL DISORDERS AND ADMINISTRATION SITE CONDITIONS |
| Upper Respiratory Infection, Cough | RESPIRATORY, THORACIC AND MEDIASTINAL DISORDERS |
| Back Pain, Muscle Pain | MUSCULOSKELETAL AND CONNECTIVE TISSUE DISORDERS |
| Rash | SKIN AND SUBCUTANEOUS TISSUE DISORDERS |
| Fever | INFECTIONS AND INFESTATIONS |

### Toxicity Grade Mapping

| Severity | CTCAE Grade |
|----------|-------------|
| MILD | 1 |
| MODERATE | 2 |
| SEVERE | 3 |

---

## VS - Vital Signs

### Domain Description

Vital signs measurements collected at scheduled study visits.

### Dataset Sorting

**Sort Keys**: USUBJID, VSTESTCD, VISITNUM, VSSEQ

### Variable Specifications

| Variable | Type | Length | Label | Core | Source |
|----------|------|--------|-------|------|--------|
| STUDYID | Char | 12 | Study Identifier | Req | From DM |
| DOMAIN | Char | 2 | Domain Abbreviation | Req | Constant: "VS" |
| USUBJID | Char | 40 | Unique Subject Identifier | Req | From DM |
| VSSEQ | Num | 8 | Sequence Number | Req | Derived |
| VSTESTCD | Char | 8 | Vital Signs Test Short Name | Req | RAW.VSTESTCD |
| VSTEST | Char | 40 | Vital Signs Test Name | Req | RAW.VSTEST |
| VSCAT | Char | 40 | Category for Vital Signs | Perm | Constant: "VITAL SIGNS" |
| VSORRES | Char | 200 | Result or Finding in Original Units | Exp | RAW.VSORRES |
| VSORRESU | Char | 40 | Original Units | Exp | RAW.VSORRESU |
| VSSTRESC | Char | 200 | Character Result/Finding in Std Format | Exp | VSORRES |
| VSSTRESN | Num | 8 | Numeric Result/Finding in Standard Units | Exp | Numeric VSORRES |
| VSSTRESU | Char | 40 | Standard Units | Exp | VSORRESU |
| VSPOS | Char | 40 | Vital Signs Position of Subject | Perm | Derived |
| VSLOC | Char | 40 | Location of Vital Signs Measurement | Perm | Derived |
| VISIT | Char | 40 | Visit Name | Exp | RAW.VISIT |
| VISITNUM | Num | 8 | Visit Number | Exp | RAW.VISITNUM |
| VSDTC | Char | 10 | Date/Time of Collection | Exp | RAW.VSDT |
| VSDY | Num | 8 | Study Day of Collection | Perm | Derived |
| VSBLFL | Char | 1 | Baseline Flag | Exp | Derived |
| BASE | Num | 8 | Baseline Value | Perm | Derived |
| CHG | Num | 8 | Change from Baseline | Perm | Derived |

### Test Codes and Units

| VSTESTCD | VSTEST | VSSTRESU | Position | Location |
|----------|--------|----------|----------|----------|
| SYSBP | Systolic Blood Pressure | mmHg | SITTING | ARM |
| DIABP | Diastolic Blood Pressure | mmHg | SITTING | ARM |
| HR | Heart Rate | beats/min | SITTING | - |
| TEMP | Temperature | C | - | ORAL |
| WEIGHT | Weight | kg | STANDING | - |
| HEIGHT | Height | cm | STANDING | - |

---

## LB - Laboratory Test Results

### Domain Description

Laboratory test results from hematology and chemistry panels.

### Dataset Sorting

**Sort Keys**: USUBJID, LBTESTCD, VISITNUM, LBSEQ

### Variable Specifications

| Variable | Type | Length | Label | Core | Source |
|----------|------|--------|-------|------|--------|
| STUDYID | Char | 12 | Study Identifier | Req | From DM |
| DOMAIN | Char | 2 | Domain Abbreviation | Req | Constant: "LB" |
| USUBJID | Char | 40 | Unique Subject Identifier | Req | From DM |
| LBSEQ | Num | 8 | Sequence Number | Req | Derived |
| LBTESTCD | Char | 8 | Lab Test Short Name | Req | RAW.LBTESTCD |
| LBTEST | Char | 40 | Lab Test Name | Req | RAW.LBTEST |
| LBCAT | Char | 40 | Category for Lab Test | Exp | RAW.LBCAT |
| LBSPEC | Char | 40 | Specimen Type | Perm | Derived |
| LBSTRESN | Num | 8 | Numeric Result/Finding in Standard Units | Exp | Numeric LBORRES |
| LBSTRESU | Char | 40 | Standard Units | Exp | LBORRESU |
| LBSTNRLO | Num | 8 | Reference Range Lower Limit-Std Units | Exp | RAW.LBORNRLO |
| LBSTNRHI | Num | 8 | Reference Range Upper Limit-Std Units | Exp | RAW.LBORNRHI |
| LBNRIND | Char | 20 | Reference Range Indicator | Perm | Derived |
| LBTOXGR | Char | 2 | Toxicity Grade | Perm | Derived |
| VISIT | Char | 40 | Visit Name | Exp | RAW.VISIT |
| VISITNUM | Num | 8 | Visit Number | Exp | RAW.VISITNUM |
| LBDTC | Char | 10 | Date/Time of Specimen Collection | Exp | RAW.LBDT |
| LBDY | Num | 8 | Study Day of Specimen Collection | Perm | Derived |
| LBBLFL | Char | 1 | Baseline Flag | Exp | Derived |
| BASE | Num | 8 | Baseline Value | Perm | Derived |
| CHG | Num | 8 | Change from Baseline | Perm | Derived |
| PCHG | Num | 8 | Percent Change from Baseline | Perm | Derived |

### Laboratory Test Specifications

#### Hematology Panel

| LBTESTCD | LBTEST | LBSTRESU | Normal Range Low | Normal Range High |
|----------|--------|----------|------------------|-------------------|
| HGB | Hemoglobin | g/dL | 12.0 | 16.0 |
| WBC | White Blood Cell Count | 10^9/L | 4.0 | 11.0 |
| PLAT | Platelet Count | 10^9/L | 150 | 400 |

#### Chemistry Panel

| LBTESTCD | LBTEST | LBSTRESU | Normal Range Low | Normal Range High |
|----------|--------|----------|------------------|-------------------|
| GLUC | Glucose | mg/dL | 70 | 100 |
| CREAT | Creatinine | mg/dL | 0.7 | 1.3 |
| ALT | Alanine Aminotransferase | U/L | 7 | 56 |
| AST | Aspartate Aminotransferase | U/L | 10 | 40 |
| BILI | Bilirubin | mg/dL | 0.3 | 1.2 |

### Reference Range Indicator Logic

```
if LBSTRESN < LBSTNRLO then LBNRIND = 'LOW'
else if LBSTRESN > LBSTNRHI then LBNRIND = 'HIGH'
else LBNRIND = 'NORMAL'
```

---

## EX - Exposure

### Domain Description

Study treatment exposure information for each subject.

### Dataset Sorting

**Sort Keys**: USUBJID, EXSEQ

### Variable Specifications

| Variable | Type | Length | Label | Core | Source |
|----------|------|--------|-------|------|--------|
| STUDYID | Char | 12 | Study Identifier | Req | From DM |
| DOMAIN | Char | 2 | Domain Abbreviation | Req | Constant: "EX" |
| USUBJID | Char | 40 | Unique Subject Identifier | Req | From DM |
| EXSEQ | Num | 8 | Sequence Number | Req | Derived |
| EXTRT | Char | 200 | Name of Treatment | Req | RAW.EXTRT |
| EXCAT | Char | 40 | Category for Treatment | Perm | Constant: "STUDY TREATMENT" |
| EXDOSE | Num | 8 | Dose | Exp | RAW.EXDOSE |
| EXDOSU | Char | 40 | Dose Units | Exp | RAW.EXDOSU |
| EXDOSFRM | Char | 40 | Dose Form | Perm | Constant: "TABLET" |
| EXDOSFRQ | Char | 20 | Dosing Frequency per Interval | Exp | RAW.EXDOSFRQ |
| EXROUTE | Char | 40 | Route of Administration | Exp | RAW.EXROUTE |
| EXSTDTC | Char | 10 | Start Date/Time of Treatment | Exp | RAW.EXSTDT |
| EXENDTC | Char | 10 | End Date/Time of Treatment | Exp | RAW.EXENDT |
| EXSTDY | Num | 8 | Study Day of Start of Treatment | Perm | Derived |
| EXENDY | Num | 8 | Study Day of End of Treatment | Perm | Derived |
| EXDUR | Num | 8 | Duration of Treatment (Days) | Perm | Derived |
| EXONGO | Char | 1 | Ongoing Treatment | Perm | RAW.EXONGO |
| EPOCH | Char | 40 | Epoch | Perm | Constant: "TREATMENT" |

### Treatment Arms

| EXTRT | EXDOSE | EXDOSU | EXDOSFRQ | EXROUTE |
|-------|--------|--------|----------|---------|
| Placebo | . | | QD | ORAL |
| Treatment A | 50 | mg | QD | ORAL |
| Treatment A | 100 | mg | QD | ORAL |

---

## Controlled Terminology

### Sex (SEX)

| Code | Decode |
|------|--------|
| M | Male |
| F | Female |
| U | Unknown |

### Severity (AESEV, VSSTAT)

| Term | Definition |
|------|------------|
| MILD | Awareness of signs or symptoms, but easily tolerated |
| MODERATE | Sufficient discomfort to cause interference with usual activity |
| SEVERE | Incapacitating with inability to work or do usual activity |

### Causality (AEREL)

| Term | Definition |
|------|------------|
| NOT RELATED | No relationship to study treatment |
| POSSIBLY RELATED | Possible relationship to study treatment |
| PROBABLY RELATED | Probable relationship to study treatment |
| RELATED | Definite relationship to study treatment |

### Outcome (AEOUT)

| Term | Definition |
|------|------------|
| RECOVERED | Adverse event completely resolved |
| RECOVERING | Adverse event improving but not fully resolved |
| NOT RECOVERED | Adverse event not improving |
| UNKNOWN | Outcome unknown |

### Dosing Frequency (EXDOSFRQ)

| Code | Definition |
|------|------------|
| QD | Once daily |
| BID | Twice daily |
| TID | Three times daily |

### Route of Administration (EXROUTE)

| Code | Definition |
|------|------------|
| ORAL | Oral |
| IV | Intravenous |
| SC | Subcutaneous |
| IM | Intramuscular |

---

**Document Version**: 1.0
**Last Updated**: 2025-11-06
**Author**: SDTM Development Team
