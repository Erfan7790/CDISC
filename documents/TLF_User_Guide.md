# TLF User Guide: Tables, Listings, and Figures

## Overview

This guide provides comprehensive documentation for the TLF (Tables, Listings, and Figures) generation system. The TLF programs create standardized outputs following CDISC and ICH E3 guidelines for clinical trial reporting and regulatory submissions.

## Table of Contents

1. [Introduction](#introduction)
2. [TLF Structure](#tlf-structure)
3. [Quick Start](#quick-start)
4. [Tables](#tables)
5. [Listings](#listings)
6. [Figures](#figures)
7. [Output Specifications](#output-specifications)
8. [Best Practices](#best-practices)
9. [Troubleshooting](#troubleshooting)

---

## Introduction

### Purpose

The TLF programs generate publication-quality outputs for:
- **Regulatory submissions** (FDA, EMA, etc.)
- **Clinical Study Reports** (CSR)
- **Data monitoring committees**
- **Internal reviews and presentations**

### Standards Compliance

All TLFs follow:
- **ICH E3** structure and numbering
- **CDISC ADaM v1.3** standards
- **FDA Study Data Standards** requirements
- **Good Clinical Practice (GCP)** guidelines

### File Organization

```
tlf/
├── tables/                    # Summary table programs
│   ├── t_14_2_01_demographics.sas
│   ├── t_14_3_01_ae_summary.sas
│   └── t_14_3_05_lab_summary.sas
├── listings/                  # Detailed listing programs
│   ├── l_14_1_01_demographics.sas
│   ├── l_14_3_01_ae_listing.sas
│   └── l_14_3_02_lab_listing.sas
├── figures/                   # Graphical display programs
│   ├── f_14_3_01_ae_over_time.sas
│   ├── f_14_3_02_lab_trends.sas
│   └── f_14_3_03_vital_signs_trends.sas
├── outputs/                   # Generated RTF files
└── run_all_tlf.sas           # Master execution script
```

---

## TLF Structure

### Naming Convention

**Tables**: `t_[section]_[subsection]_[sequence]_[description].sas`
- Example: `t_14_3_01_ae_summary.sas`
- Section 14 = Safety data (ICH E3)
- Subsection 3 = Adverse events
- Sequence 01 = First table in subsection

**Listings**: `l_[section]_[subsection]_[sequence]_[description].sas`
- Example: `l_14_3_01_ae_listing.sas`

**Figures**: `f_[section]_[subsection]_[sequence]_[description].sas`
- Example: `f_14_3_01_ae_over_time.sas`

### ICH E3 Section Mapping

- **14-1**: Demographics and baseline characteristics
- **14-2**: Disposition and analysis populations
- **14-3**: Adverse events and safety data
- **14-4**: Laboratory evaluations
- **14-5**: Vital signs
- **14-6**: Efficacy evaluations

---

## Quick Start

### Option 1: Run All TLFs (Recommended)

```sas
/* Generate all tables, listings, and figures */
%include "tlf/run_all_tlf.sas";
```

This will:
1. Load or create required ADaM datasets
2. Generate all 3 tables
3. Generate all 3 listings
4. Generate all 3 figures
5. Output all files to `tlf/outputs/`

### Option 2: Run Individual TLFs

```sas
/* Run a specific table */
%include "tlf/tables/t_14_2_01_demographics.sas";

/* Run a specific listing */
%include "tlf/listings/l_14_3_01_ae_listing.sas";

/* Run a specific figure */
%include "tlf/figures/f_14_3_01_ae_over_time.sas";
```

### Prerequisites

Before running TLF programs, ensure:
1. **ADaM datasets exist** (ADSL, ADAE, ADLB, ADVS, ADEX)
2. **SAS/GRAPH or SAS/STAT** licensed (for figures)
3. **Write permissions** to `tlf/outputs/` directory

---

## Tables

### T_14_2_01: Demographics and Baseline Characteristics

**Purpose**: Summarizes subject demographics and baseline characteristics by treatment group

**Input Dataset**: ADSL

**Key Features**:
- Age (continuous and categorical)
- Sex, race, ethnicity
- Baseline weight, height, BMI
- Summary statistics: N, Mean (SD), Median, Min/Max

**Output Format**: RTF table with treatment groups as columns

**Example Output**:
```
Characteristic          | Placebo    | Treatment A | Treatment B
Age (years)
  n                     | 10         | 10          | 10
  Mean (SD)             | 45.2 (12.3)| 47.8 (14.1) | 46.5 (13.2)
  Median                | 44.0       | 46.5        | 45.0
```

**Usage**:
```sas
%include "tlf/tables/t_14_2_01_demographics.sas";
```

---

### T_14_3_01: Adverse Events Summary

**Purpose**: Summarizes adverse event incidence by treatment group

**Input Datasets**: ADSL, ADAE

**Key Features**:
- Subjects with at least one AE
- Subjects with no AEs
- Serious AEs (SAEs)
- Severe AEs
- Related AEs
- Deaths
- Discontinuations due to AEs

**Output Format**: RTF table with n (%) for each category

**Treatment-Emergent Definition**: Events with start date ≥ first dose date

**Usage**:
```sas
%include "tlf/tables/t_14_3_01_ae_summary.sas";
```

---

### T_14_3_05: Laboratory Test Results Summary

**Purpose**: Summarizes laboratory parameter values over time by treatment

**Input Dataset**: ADLB

**Key Features**:
- Baseline values
- Post-baseline values by visit
- Change from baseline
- Summary statistics: N, Mean (SD), Median, Min/Max
- Key parameters: HGB, WBC, PLAT, ALT, AST, CREAT

**Output Format**: RTF table with visits in rows, treatments in columns

**Usage**:
```sas
%include "tlf/tables/t_14_3_05_lab_summary.sas";
```

---

## Listings

### L_14_1_01: Subject Demographics Listing

**Purpose**: Detailed listing of each subject's demographics and baseline characteristics

**Input Dataset**: ADSL

**Key Features**:
- Complete subject-level data
- Site ID, Subject ID
- Treatment assignment
- All demographic variables
- Study dates
- Population flags (SAFFL, ITTFL)

**Output Format**: RTF listing in landscape orientation

**Sorting**: By Site ID, then Subject ID

**Usage**:
```sas
%include "tlf/listings/l_14_1_01_demographics.sas";
```

---

### L_14_3_01: Adverse Events Listing

**Purpose**: Detailed listing of all adverse events

**Input Dataset**: ADAE

**Key Features**:
- Subject ID and treatment
- System Organ Class and Preferred Term
- Start and end dates
- Start and end study days
- Severity (Mild/Moderate/Severe)
- Serious flag
- Relationship to study drug
- Action taken
- Outcome

**Output Format**: RTF listing in landscape orientation

**Sorting**: By Subject ID, then start day

**Highlighting**: Serious AEs may be flagged

**Usage**:
```sas
%include "tlf/listings/l_14_3_01_ae_listing.sas";
```

---

### L_14_3_02: Laboratory Values Listing

**Purpose**: Detailed listing of all laboratory test results

**Input Dataset**: ADLB

**Key Features**:
- Subject ID and treatment
- Laboratory parameter
- Visit and assessment date
- Baseline value and range
- Result value and range
- Change from baseline
- Units

**Output Format**: RTF listing in landscape orientation

**Sorting**: By Subject ID, Parameter, Visit

**Highlighting**: Abnormal values (High/Low) displayed in bold

**Usage**:
```sas
%include "tlf/listings/l_14_3_02_lab_listing.sas";
```

---

## Figures

### F_14_3_01: Adverse Events Over Time

**Purpose**: Line plot showing AE incidence rate over study weeks

**Input Datasets**: ADSL, ADAE

**Key Features**:
- X-axis: Study week (1-12)
- Y-axis: Incidence rate (%)
- Separate lines by treatment group
- Markers at each data point

**Output Format**: RTF with embedded PNG graphic (8" x 5")

**Calculation**: Percentage of subjects experiencing at least one AE during each week

**Usage**:
```sas
%include "tlf/figures/f_14_3_01_ae_over_time.sas";
```

---

### F_14_3_02: Laboratory Parameter Trends

**Purpose**: Mean laboratory values over time with error bands

**Input Dataset**: ADLB

**Key Features**:
- Multiple plots (one per parameter)
- Parameters: HGB, ALT, CREAT
- Mean +/- standard error
- Shaded error bands
- Separate lines by treatment

**Output Format**: RTF with multiple plots

**Statistical Method**: Mean and standard error at each visit

**Usage**:
```sas
%include "tlf/figures/f_14_3_02_lab_trends.sas";
```

---

### F_14_3_03: Vital Signs Trends

**Purpose**: Mean vital signs over time with error bands

**Input Dataset**: ADVS

**Key Features**:
- Multiple plots for SYSBP, DIABP, PULSE
- Mean +/- standard error
- Shaded error bands
- Separate lines by treatment

**Output Format**: RTF with multiple plots

**Usage**:
```sas
%include "tlf/figures/f_14_3_03_vital_signs_trends.sas";
```

---

## Output Specifications

### File Format

All outputs are generated as **RTF (Rich Text Format)** files for:
- Easy viewing in Microsoft Word
- Compatibility across platforms
- Easy conversion to PDF
- Regulatory submission compatibility

### Style Templates

**Tables and Listings**: `style=journal`
- Clean, professional appearance
- Black and white for printing
- Standard font (typically Arial or Times New Roman)

**Figures**:
- Size: 8" width x 5" height
- Resolution: 300 DPI (for figures)
- Format: PNG embedded in RTF

### Orientation

- **Portrait**: Tables and most listings
- **Landscape**: Wide listings with many columns

### Fonts

- Header: Bold, 10pt
- Body: Regular, 8-10pt
- Footnotes: Regular, 8pt

---

## Best Practices

### 1. Data Preparation

**Always verify ADaM datasets before running TLFs**:
```sas
/* Check dataset existence */
proc datasets library=work;
run;

/* Verify key variables */
proc contents data=adsl short; run;
proc contents data=adae short; run;
```

### 2. Quality Control

**Review checklist**:
- [ ] All n's match between tables
- [ ] Percentages calculated correctly
- [ ] No missing titles or footnotes
- [ ] Dates formatted correctly (YYYY-MM-DD)
- [ ] All treatment groups included
- [ ] Population flags applied correctly

### 3. Output Review

**Check each output for**:
- Spelling and grammar
- Alignment and formatting
- Page breaks (listings shouldn't split rows)
- Consistent terminology
- Regulatory compliance

### 4. Documentation

**Each TLF program includes**:
- Header block with metadata
- Input/output specifications
- Clear section comments
- Footnotes with program name and date

### 5. Version Control

**Maintain program versions**:
- Use descriptive commit messages
- Tag releases for submissions
- Document any deviations from standards
- Keep change log in header

---

## Troubleshooting

### Common Issues

#### Issue 1: Dataset Not Found
```
ERROR: File WORK.ADSL.DATA does not exist.
```

**Solution**: Load ADaM datasets first
```sas
%include "codes/run_all.sas";  /* Creates all ADaM datasets */
```

---

#### Issue 2: No Output File Generated
```
WARNING: No output destinations active.
```

**Solution**: Check ODS destination
```sas
ods rtf file="tlf/outputs/myfile.rtf";
/* ... program code ... */
ods rtf close;
```

---

#### Issue 3: Graphics Not Generated
```
ERROR: The SAS/GRAPH product is not licensed.
```

**Solution**: Verify SAS/GRAPH or use ODS graphics
```sas
ods graphics on;
/* Uses ODS statistical graphics instead */
```

---

#### Issue 4: Missing Values in Output

**Solution**: Check population flags
```sas
/* Verify safety population */
proc freq data=adsl;
    tables saffl;
run;

/* Check treatment-emergent flag */
proc freq data=adae;
    tables trtemfl;
run;
```

---

#### Issue 5: Incorrect Percentages

**Solution**: Verify denominators
```sas
/* Check treatment counts */
proc freq data=adsl;
    where saffl = 'Y';
    tables trt01an;
run;
```

---

### Log Review

**Always check SAS log for**:
- Errors (ERROR:)
- Warnings (WARNING:)
- Notes about missing values
- Merge issues (unmatched records)
- Division by zero

---

## Customization Guide

### Adding New Parameters

**To add a new lab parameter to tables/figures**:

1. Modify the WHERE clause:
```sas
/* Old */
where paramcd in ('HGB', 'WBC', 'PLAT');

/* New */
where paramcd in ('HGB', 'WBC', 'PLAT', 'GLUCOSE');
```

2. Update documentation
3. Test with new parameter

### Changing Output Format

**To change from RTF to PDF**:
```sas
/* Old */
ods rtf file="output.rtf";

/* New */
ods pdf file="output.pdf";
```

### Modifying Styling

**To customize table appearance**:
```sas
proc report data=mydata
    style(header)=[background=lightblue font_weight=bold]
    style(column)=[font_size=9pt];
    /* ... */
run;
```

---

## Validation

### Validation Requirements

For regulatory submissions, TLF programs should be:
1. **Independently validated** by a second programmer
2. **Compared to specifications** (mock shells)
3. **Reviewed by statistician** for correctness
4. **QC'd against source data** (spot checks)

### Validation Checklist

- [ ] Program runs without errors
- [ ] Output matches specifications
- [ ] All footnotes accurate
- [ ] Population counts verified
- [ ] Denominators correct
- [ ] Percentages calculated correctly
- [ ] Dates formatted per standards
- [ ] Missing data handled appropriately

---

## References

### CDISC Standards
- [ICH E3 Guidance](https://www.ich.org/page/efficacy-guidelines)
- [CDISC ADaM Implementation Guide](https://www.cdisc.org/standards/foundational/adamig)
- [FDA Study Data Standards](https://www.fda.gov/industry/fda-resources-data-standards)

### Additional Resources
- CDISC Analysis Results Metadata (ARM) for TLF documentation
- PhUSE working groups on standardization
- CDISC Library for controlled terminology

---

## Contact and Support

For questions or issues with TLF programs:
1. Review this guide and troubleshooting section
2. Check SAS log for error messages
3. Verify ADaM datasets are correct
4. Consult CDISC standards documentation

---

**Document Version**: 1.0
**Last Updated**: 2025-11-23
**Maintained by**: Clinical Programming Team
**Standards**: CDISC ADaM v1.3, ICH E3
