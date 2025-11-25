# SDTM Implementation Guide

## Overview

This document provides comprehensive guidance on the SDTM (Study Data Tabulation Model) implementation for clinical trial data transformation. The implementation follows CDISC SDTM standards version 1.7.

## Table of Contents

1. [Introduction to SDTM](#introduction-to-sdtm)
2. [Project Structure](#project-structure)
3. [SDTM Domains Implemented](#sdtm-domains-implemented)
4. [Data Flow](#data-flow)
5. [Implementation Details](#implementation-details)
6. [Quality Control](#quality-control)
7. [Troubleshooting](#troubleshooting)

## Introduction to SDTM

The Study Data Tabulation Model (SDTM) is a standard for organizing and formatting data to streamline the regulatory review process. SDTM provides a framework for data collected during clinical trials to be submitted to regulatory authorities.

### Key Principles

- **Standardization**: All data follows consistent structure and terminology
- **Traceability**: Clear mapping from raw data to SDTM datasets
- **Compliance**: Adherence to CDISC SDTM Implementation Guide
- **Quality**: Built-in validation and quality checks

## Project Structure

```
SDTM/
├── codes/
│   ├── macro_library.sas          # Reusable SAS macros
│   ├── generate_mock_data.sas     # Mock raw data generation
│   ├── sdtm_dm.sas                # Demographics domain
│   ├── sdtm_ae.sas                # Adverse Events domain
│   ├── sdtm_vs.sas                # Vital Signs domain
│   ├── sdtm_lb.sas                # Laboratory domain
│   ├── sdtm_ex.sas                # Exposure domain
│   └── master_pipeline.sas        # Master execution program
├── data/
│   ├── raw/                       # Raw clinical trial data
│   └── sdtm/                      # SDTM transformed data
└── documents/
    ├── SDTM_Implementation_Guide.md
    └── Data_Specifications.md
```

## SDTM Domains Implemented

### 1. DM - Demographics Domain

**Purpose**: Subject-level demographic and trial participation information

**Key Variables**:
- `STUDYID`: Study identifier
- `USUBJID`: Unique subject identifier
- `SUBJID`: Subject identifier within site
- `RFSTDTC`: Reference start date (first study treatment)
- `RFENDTC`: Reference end date (last study contact)
- `AGE`: Age at informed consent
- `SEX`: Sex (M/F/U)
- `RACE`: Race
- `ETHNIC`: Ethnicity
- `ARM`: Planned treatment arm
- `ACTARM`: Actual treatment arm

**Sorting**: USUBJID

### 2. AE - Adverse Events Domain

**Purpose**: Records of adverse events experienced by subjects

**Key Variables**:
- `AETERM`: Reported term for adverse event
- `AEDECOD`: Dictionary-derived term (MedDRA preferred term)
- `AEBODSYS`: Body system/organ class
- `AESEV`: Severity (MILD, MODERATE, SEVERE)
- `AESER`: Serious event flag (Y/N)
- `AEREL`: Relationship to study treatment
- `AEACN`: Action taken with study treatment
- `AEOUT`: Outcome of adverse event
- `AESTDTC/AEENDTC`: Start and end dates

**Sorting**: USUBJID, AESEQ

### 3. VS - Vital Signs Domain

**Purpose**: Vital signs measurements collected during the study

**Key Variables**:
- `VSTESTCD`: Test code (SYSBP, DIABP, HR, TEMP, WEIGHT, HEIGHT)
- `VSTEST`: Test name
- `VSORRES`: Result in original units
- `VSSTRESN`: Numeric result in standard units
- `VSPOS`: Position of subject during measurement
- `VISIT`: Visit name
- `VSBLFL`: Baseline flag

**Sorting**: USUBJID, VSTESTCD, VISITNUM, VSSEQ

### 4. LB - Laboratory Test Results Domain

**Purpose**: Laboratory test results from clinical and chemistry panels

**Key Variables**:
- `LBTESTCD`: Test code (HGB, WBC, PLAT, GLUC, CREAT, ALT, AST, BILI)
- `LBTEST`: Test name
- `LBCAT`: Category (HEMATOLOGY, CHEMISTRY)
- `LBSTRESN`: Numeric result in standard units
- `LBSTNRLO/LBSTNRHI`: Normal range limits
- `LBNRIND`: Reference range indicator (NORMAL, LOW, HIGH)
- `LBTOXGR`: Toxicity grade
- `LBBLFL`: Baseline flag

**Sorting**: USUBJID, LBTESTCD, VISITNUM, LBSEQ

### 5. EX - Exposure Domain

**Purpose**: Information about study treatment exposure

**Key Variables**:
- `EXTRT`: Treatment name
- `EXDOSE`: Dose administered
- `EXDOSU`: Dose units
- `EXDOSFRQ`: Dosing frequency (QD, BID, TID)
- `EXROUTE`: Route of administration
- `EXSTDTC/EXENDTC`: Start and end dates
- `EXDUR`: Duration of treatment

**Sorting**: USUBJID, EXSEQ

## Data Flow

### Overall Process

```
Raw Data → Data Cleaning → SDTM Transformation → Quality Checks → SDTM Datasets
```

### Detailed Flow

1. **Raw Data Generation**
   - Mock data created for 100 subjects across 5 sites
   - Demographics, adverse events, vital signs, laboratory, and exposure data

2. **Demographics (DM) Creation**
   - First domain to be created (foundation for others)
   - Creates USUBJID for subject identification
   - Establishes reference dates (RFSTDTC, RFENDTC)

3. **Event-Based Domains (AE, VS, LB, EX)**
   - Link to DM via USUBJID
   - Calculate study days relative to RFSTDTC
   - Apply baseline flags where appropriate
   - Calculate derived variables (CHG, PCHG for VS and LB)

4. **Quality Checks**
   - Required variable checks
   - Date consistency validation
   - Duplicate record detection
   - Reference range calculations

## Implementation Details

### Date Handling

All dates are converted to ISO 8601 format (YYYY-MM-DD):

```sas
RFSTDTC = put(RFSTDTC, yymmdd10.);
```

### Study Day Calculation

Study day is calculated relative to reference start date:

```sas
VSDY = _vsdt - _rfstdt;
if VSDY >= 0 then VSDY = VSDY + 1;  /* No day 0 */
```

### Baseline Identification

Baseline is identified by visit:

```sas
if VISIT = 'Baseline' then VSBLFL = 'Y';
```

### Change from Baseline

Calculated for VS and LB domains:

```sas
CHG = VSSTRESN - BASE;
PCHG = ((VSSTRESN - BASE) / BASE) * 100;
```

### Reference Range Indicator

For laboratory tests:

```sas
if LBSTRESN < LBSTNRLO then LBNRIND = 'LOW';
else if LBSTRESN > LBSTNRHI then LBNRIND = 'HIGH';
else LBNRIND = 'NORMAL';
```

## Quality Control

### Built-in Validations

1. **Data Completeness**
   - Check for missing required variables
   - Report missing counts for key variables

2. **Date Consistency**
   - Verify start date ≤ end date
   - Ensure event dates fall within study participation

3. **Duplicate Detection**
   - Check for duplicate USUBJID in DM
   - Verify sequence number uniqueness

4. **Cross-Domain Consistency**
   - Verify all subjects in event domains exist in DM
   - Validate USUBJID consistency across domains

### Running Quality Checks

Quality checks are automatically run as part of `master_pipeline.sas`. Review the output for any issues.

## Macro Library Usage

### Key Macros

#### set_libnames
Sets up library references:
```sas
%set_libnames(root_path=/home/user/SDTM);
```

#### create_usubjid
Creates unique subject identifier:
```sas
%create_usubjid(study=STUDY001, site=SITEID, subj=SUBJID);
```

#### create_age
Calculates age from dates:
```sas
%create_age(bdate=BIRTHDT, refdate=RFICDTC, age_var=AGE);
```

#### sort_sdtm
Sorts SDTM datasets:
```sas
%sort_sdtm(inds=sdtm.dm, outds=sdtm.dm, sortkeys=USUBJID);
```

## Execution Instructions

### Running the Complete Pipeline

1. Open SAS and submit:
```sas
%include "/home/user/SDTM/codes/master_pipeline.sas";
```

2. The pipeline will:
   - Generate mock raw data
   - Create all SDTM domains
   - Generate summary reports
   - Perform quality checks

### Running Individual Programs

To run a specific domain transformation:

```sas
/* Set up libraries first */
%include "/home/user/SDTM/codes/macro_library.sas";
%set_libnames(root_path=/home/user/SDTM);

/* Run specific domain */
%include "/home/user/SDTM/codes/sdtm_dm.sas";
```

## Troubleshooting

### Common Issues

1. **Library Not Assigned**
   - Ensure `%set_libnames()` is called
   - Check that directories exist

2. **Missing Input Data**
   - Run `generate_mock_data.sas` first
   - Verify RAW library contains data

3. **Date Format Issues**
   - Ensure dates are in SAS date format before conversion
   - Use `yymmdd10.` format for ISO 8601

4. **Hash Table Errors**
   - Ensure DM domain exists before creating other domains
   - Run domains in correct order (DM first)

## Best Practices

1. **Always run DM domain first** - Other domains depend on it
2. **Review logs** - Check for warnings and errors
3. **Validate output** - Review summary statistics
4. **Document changes** - Keep track of modifications
5. **Version control** - Use consistent versioning for datasets

## References

- CDISC SDTM Implementation Guide v3.3
- CDISC SDTM v1.7
- FDA Study Data Technical Conformance Guide

---

**Document Version**: 1.0
**Last Updated**: 2025-11-06
**Author**: SDTM Development Team
