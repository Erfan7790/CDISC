# Clinical Trial Data Pipeline: SDTM → ADaM → TLFs

A comprehensive SAS-based solution for complete clinical trial data processing from raw data through SDTM (Study Data Tabulation Model) to ADaM (Analysis Data Model) to TLFs (Tables, Listings, and Figures) for statistical analysis and regulatory submission.

## Overview

This project provides a complete end-to-end pipeline for clinical trial data transformation following CDISC standards:

**Raw Data → SDTM Datasets → ADaM Datasets → TLFs → Submission Ready**

The pipeline includes mock data generation, transformation programs for SDTM and ADaM domains, TLF generation programs, reusable macro libraries, automated quality checks, and comprehensive documentation.

### Key Features

- ✅ **Complete SDTM Implementation**: Five SDTM domains (DM, AE, VS, LB, EX)
- ✅ **Complete ADaM Implementation**: Five ADaM datasets (ADSL, ADAE, ADLB, ADVS, ADEX)
- ✅ **Complete TLF Suite**: 9 outputs (3 tables, 3 listings, 3 figures)
- ✅ **Mock Data Generation**: Realistic clinical trial data for 100 subjects
- ✅ **Dual Macro Libraries**: 20+ SDTM macros + 10+ ADaM macros
- ✅ **Automated Pipelines**: Single-command execution for SDTM, ADaM, and TLFs
- ✅ **Quality Checks**: Built-in data validation and duplicate detection
- ✅ **Comprehensive Documentation**: Implementation guides and specifications
- ✅ **CDISC Compliant**: Follows SDTM v1.7, ADaM v1.3, and ICH E3 standards

## Project Structure

```
SDTM/
├── data/                           # Mock SDTM data programs
│   ├── raw/                        # Raw data (generated)
│   ├── sdtm/                       # SDTM datasets (generated)
│   ├── create_sdtm_dm.sas         # Demographics mock data for ADaM
│   ├── create_sdtm_ae.sas         # Adverse Events mock data for ADaM
│   ├── create_sdtm_lb.sas         # Laboratory mock data for ADaM
│   ├── create_sdtm_vs.sas         # Vital Signs mock data for ADaM
│   ├── create_sdtm_ex.sas         # Exposure mock data for ADaM
│   └── create_sdtm_ds.sas         # Disposition mock data for ADaM
├── codes/
│   ├── SDTM Programs/
│   │   ├── generate_mock_data.sas  # Generate raw mock data
│   │   ├── macro_library.sas       # SDTM macro library (20+ macros)
│   │   ├── sdtm_dm.sas            # Demographics transformation
│   │   ├── sdtm_ae.sas            # Adverse Events transformation
│   │   ├── sdtm_vs.sas            # Vital Signs transformation
│   │   ├── sdtm_lb.sas            # Laboratory transformation
│   │   ├── sdtm_ex.sas            # Exposure transformation
│   │   └── master_pipeline.sas    # SDTM master execution
│   └── ADaM Programs/
│       ├── adam_macros.sas        # ADaM macro library (10+ macros)
│       ├── adsl.sas               # Subject-Level Analysis Dataset
│       ├── adae.sas               # Adverse Events Analysis
│       ├── adlb.sas               # Laboratory Analysis
│       ├── advs.sas               # Vital Signs Analysis
│       ├── adex.sas               # Exposure Analysis
│       └── run_all.sas            # ADaM master execution
├── tlf/                            # Tables, Listings, and Figures
│   ├── tables/                     # Summary tables (ICH E3)
│   │   ├── t_14_2_01_demographics.sas
│   │   ├── t_14_3_01_ae_summary.sas
│   │   └── t_14_3_05_lab_summary.sas
│   ├── listings/                   # Detailed listings
│   │   ├── l_14_1_01_demographics.sas
│   │   ├── l_14_3_01_ae_listing.sas
│   │   └── l_14_3_02_lab_listing.sas
│   ├── figures/                    # Graphical displays
│   │   ├── f_14_3_01_ae_over_time.sas
│   │   ├── f_14_3_02_lab_trends.sas
│   │   └── f_14_3_03_vital_signs_trends.sas
│   ├── outputs/                    # Generated RTF files
│   └── run_all_tlf.sas            # TLF master execution
└── documents/
    ├── SDTM_Implementation_Guide.md
    ├── Data_Specifications.md
    ├── pipeline_overview.md
    ├── macro_library_guide.md
    └── TLF_User_Guide.md
```

## Quick Start

### Prerequisites

- SAS 9.4 or later
- Base SAS license
- SAS/STAT (for summary statistics)
- Read/write access to the project directory

### Option 1: Run Complete End-to-End Pipeline

Transform raw data → SDTM → ADaM → TLFs in sequence:

```sas
/* Run SDTM pipeline first */
%include "codes/master_pipeline.sas";

/* Then run ADaM pipeline */
%include "codes/run_all.sas";

/* Finally generate TLFs */
%include "tlf/run_all_tlf.sas";
```

### Option 2: Run SDTM Pipeline Only

```sas
%include "codes/master_pipeline.sas";
```

This will:
- Generate mock raw clinical trial data (100 subjects)
- Transform to SDTM domains (DM, AE, VS, LB, EX)
- Perform quality checks
- Generate summary reports

**Output**: SDTM datasets in `data/sdtm/` directory

### Option 3: Run ADaM Pipeline Only

```sas
%include "codes/run_all.sas";
```

This will:
- Generate mock SDTM datasets (10 subjects for quick testing)
- Create all ADaM datasets (ADSL, ADAE, ADLB, ADVS, ADEX)
- Generate summary reports and quality checks
- Produce PDF summary report

**Output**: ADaM datasets in WORK library

### Option 4: Run TLF Pipeline Only

```sas
%include "tlf/run_all_tlf.sas";
```

This will:
- Load or create required ADaM datasets
- Generate 3 tables (demographics, AE summary, lab summary)
- Generate 3 listings (demographics, AE, lab)
- Generate 3 figures (AE over time, lab trends, vital signs trends)
- Create publication-quality RTF outputs

**Output**: RTF files in `tlf/outputs/` directory

## Pipeline Architecture

### Data Flow

```
┌─────────────┐
│  Raw Data   │ (100 subjects)
│ (Generated) │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│    SDTM     │ (DM, AE, VS, LB, EX)
│  Domains    │ CDISC SDTM v1.7
└──────┬──────┘
       │
       ▼
┌─────────────┐
│    ADaM     │ (ADSL, ADAE, ADLB, ADVS, ADEX)
│  Datasets   │ CDISC ADaM v1.3
└──────┬──────┘
       │
       ▼
┌─────────────┐
│    TLFs     │ (Tables, Listings, Figures)
│  Outputs    │ ICH E3, RTF Format
└──────┬──────┘
       │
       ▼
┌─────────────┐
│ Regulatory  │
│ Submission  │
└─────────────┘
```

## SDTM Pipeline

### SDTM Domains (100 Subjects)

#### DM - Demographics
Subject-level demographic and trial participation information.
- **Records**: 1 per subject (100 total)
- **Key Variables**: USUBJID, AGE, SEX, RACE, ETHNIC, ARM, RFSTDTC

#### AE - Adverse Events
Records of adverse events experienced during the study.
- **Records**: ~250 events
- **Key Variables**: AETERM, AEDECOD, AEBODSYS, AESEV, AESER, AEREL

#### VS - Vital Signs
Vital signs measurements at scheduled visits.
- **Records**: ~3,000 measurements
- **Key Variables**: VSTESTCD (SYSBP, DIABP, HR, TEMP, WEIGHT, HEIGHT), VSSTRESN

#### LB - Laboratory Tests
Clinical laboratory test results.
- **Records**: ~4,800 test results
- **Key Variables**: LBTESTCD, LBCAT, LBSTRESN, LBNRIND, LBTOXGR

#### EX - Exposure
Study treatment exposure information.
- **Records**: 1 per subject (100 total)
- **Key Variables**: EXTRT, EXDOSE, EXDOSFRQ, EXROUTE, EXSTDTC

### SDTM Macro Library (20+ Functions)

Located in `codes/macro_library.sas`:

**Library Management**
- `set_libnames()` - Set up library references
- `check_dataset()` - Verify dataset existence

**SDTM Variable Creation**
- `create_studyid()` - Assign STUDYID
- `create_usubjid()` - Create unique subject identifier
- `assign_domain()` - Assign domain variable
- `create_iso_date()` - Convert to ISO 8601 date
- `create_seq()` - Create sequence numbers

**Data Transformation**
- `create_age()` - Calculate age
- `standardize_sex()` - Standardize sex coding
- `sort_sdtm()` - Sort by standard keys

**Validation**
- `validate_required_vars()` - Check required variables
- `generate_data_summary()` - Summary statistics

## ADaM Pipeline

### ADaM Datasets (10 Subjects for Testing)

#### ADSL - Subject-Level Analysis Dataset
One record per subject with demographics, treatment, and disposition.
- **Records**: 1 per subject (10 total)
- **Key Variables**: Demographics, TRT01P/A, population flags (SAFFL, ITTFL, etc.)

#### ADAE - Adverse Events Analysis Dataset
One record per adverse event with treatment-emergent flags.
- **Records**: 11 events
- **Key Variables**: APT, ASOC, ASEV, TRTEMFL, AESER, occurrence flags

#### ADLB - Laboratory Analysis Dataset
One record per subject, parameter, and time point.
- **Records**: 22 results
- **Key Variables**: AVAL, BASE, CHG, PCHG, ANRIND, SHIFT1

#### ADVS - Vital Signs Analysis Dataset
One record per subject, parameter, and time point (includes derived BMI, MAP).
- **Records**: 36 records (including derived)
- **Key Variables**: AVAL, BASE, CHG, PCHG, derived parameters

#### ADEX - Exposure Analysis Dataset
One record per subject and exposure period.
- **Records**: 30 periods
- **Key Variables**: AVAL, TOTDOSE, CUMDOSE, ADURN

### ADaM Macro Library (10+ Functions)

Located in `codes/adam_macros.sas`:

**Core Derivations**
- `derive_studyday()` - Calculate study days
- `derive_baseline()` - Identify baseline records
- `derive_chg_pchg()` - Change and percent change
- `derive_shift()` - Shift tables
- `derive_worst_flag()` - Worst severity flags
- `derive_ady()` - Analysis day derivation
- `derive_dtype()` - Derived records
- `derive_locf()` - Last observation carried forward
- `merge_supp()` - Merge supplemental data
- `check_duplicates()` - Quality control

## TLF Pipeline

### Tables, Listings, and Figures (9 Outputs)

The TLF suite provides publication-quality outputs following **ICH E3** guidelines for Clinical Study Reports and regulatory submissions.

#### Tables (3)

**T_14_2_01 - Demographics and Baseline Characteristics**
- Summary of subject demographics by treatment group
- Age (continuous and categorical), sex, race, ethnicity
- Baseline weight, height, BMI
- N, Mean (SD), Median, Min/Max

**T_14_3_01 - Adverse Events Summary**
- AE incidence by treatment group
- Subjects with ≥1 AE, serious AEs, severe AEs
- Related AEs, deaths, discontinuations
- n (%) format

**T_14_3_05 - Laboratory Test Results Summary**
- Lab parameter summaries by visit
- Baseline and change from baseline
- Key parameters: HGB, WBC, PLAT, ALT, AST, CREAT
- Summary statistics by treatment

#### Listings (3)

**L_14_1_01 - Subject Demographics Listing**
- Complete subject-level demographics
- Site ID, treatment, dates, population flags
- Sorted by site and subject ID

**L_14_3_01 - Adverse Events Listing**
- Detailed AE listing with all attributes
- SOC, preferred term, dates, severity
- Relationship, action taken, outcome
- Treatment-emergent events only

**L_14_3_02 - Laboratory Values Listing**
- Complete lab results by subject and visit
- Baseline and result values with units
- Reference range indicators
- Abnormal values highlighted in bold

#### Figures (3)

**F_14_3_01 - Adverse Events Over Time**
- Line plot of AE incidence rate by study week
- Separate lines by treatment group
- Weekly incidence percentages

**F_14_3_02 - Laboratory Parameter Trends**
- Mean lab values over time with error bands
- Plots for HGB, ALT, CREAT
- Mean +/- SE with shaded bands
- Treatment comparison

**F_14_3_03 - Vital Signs Trends**
- Mean vital signs over time with error bands
- Plots for SYSBP, DIABP, PULSE
- Mean +/- SE with shaded bands
- Treatment comparison

### TLF Specifications

**Output Format**: RTF (Rich Text Format)
- Compatible with Microsoft Word
- Easy conversion to PDF
- Regulatory submission ready

**Styling**: Journal style
- Clean, professional appearance
- Black and white for printing
- Standard fonts (Arial, Times New Roman)

**Figure Size**: 8" x 5" (width x height)
**Figure Format**: PNG embedded in RTF
**Orientation**: Portrait (tables), Landscape (listings)

### TLF Naming Convention

Following CDISC and ICH E3 standards:
- **t_14_x_xx** = Tables (Section 14.x)
- **l_14_x_xx** = Listings (Section 14.x)
- **f_14_x_xx** = Figures (Section 14.x)

Where:
- 14-1 = Demographics and baseline
- 14-2 = Disposition and populations
- 14-3 = Adverse events and safety
- 14-4 = Laboratory evaluations
- 14-5 = Vital signs

## Usage Examples

### Complete End-to-End Workflow

```sas
/* 1. Generate raw data and create SDTM */
%include "codes/macro_library.sas";
%set_libnames(root_path=/home/user/SDTM);
%include "codes/generate_mock_data.sas";
%include "codes/master_pipeline.sas";

/* 2. Create ADaM from SDTM */
%include "codes/adam_macros.sas";
%include "codes/run_all.sas";

/* 3. Generate TLFs from ADaM */
%include "tlf/run_all_tlf.sas";
```

### SDTM Only

```sas
/* Run complete SDTM pipeline */
%include "codes/master_pipeline.sas";

/* Or run domains individually */
%include "codes/macro_library.sas";
%set_libnames(root_path=/home/user/SDTM);
%include "codes/generate_mock_data.sas";
%include "codes/sdtm_dm.sas";  /* Must be first */
%include "codes/sdtm_ae.sas";
%include "codes/sdtm_vs.sas";
%include "codes/sdtm_lb.sas";
%include "codes/sdtm_ex.sas";
```

### ADaM Only

```sas
/* Run complete ADaM pipeline */
%include "codes/run_all.sas";

/* Or run datasets individually */
%include "codes/adam_macros.sas";

/* Create SDTM mock data first */
%include "data/create_sdtm_dm.sas";
%include "data/create_sdtm_ae.sas";
/* ... other SDTM datasets */

/* Create ADaM - ADSL first! */
%include "codes/adsl.sas";
%include "codes/adae.sas";
%include "codes/adlb.sas";
%include "codes/advs.sas";
%include "codes/adex.sas";
```

### TLF Only

```sas
/* Run complete TLF pipeline */
%include "tlf/run_all_tlf.sas";

/* Or run individual TLFs */

/* Tables */
%include "tlf/tables/t_14_2_01_demographics.sas";
%include "tlf/tables/t_14_3_01_ae_summary.sas";
%include "tlf/tables/t_14_3_05_lab_summary.sas";

/* Listings */
%include "tlf/listings/l_14_1_01_demographics.sas";
%include "tlf/listings/l_14_3_01_ae_listing.sas";
%include "tlf/listings/l_14_3_02_lab_listing.sas";

/* Figures */
%include "tlf/figures/f_14_3_01_ae_over_time.sas";
%include "tlf/figures/f_14_3_02_lab_trends.sas";
%include "tlf/figures/f_14_3_03_vital_signs_trends.sas";
```

## Mock Data Specifications

### SDTM Data (100 Subjects)
- **Study ID**: STUDY001
- **Sites**: 5 sites, 20 subjects each
- **Duration**: ~12 weeks
- **Treatment Arms**: Placebo, Treatment A Low (50mg), Treatment A High (100mg)
- **Demographics**: Age 18-75, diverse race/ethnicity
- **AE Rate**: 60% probability per event, Mild (60%), Moderate (30%), Severe (10%)
- **Visits**: 6 visits (Screening, Baseline, Weeks 4, 8, 12, Follow-up)

### ADaM Data (10 Subjects for Testing)
- **Study ID**: STUDY001
- **Sites**: 2 sites
- **Duration**: ~6 months
- **Treatment Arms**: Placebo, Treatment A 100mg, Treatment B 200mg
- **Quick testing**: Smaller dataset for rapid ADaM development/validation

## Data Quality Checks

Both pipelines include automated quality checks:

### SDTM QC
- Required variables present
- Date logic validation (start ≤ end)
- Cross-domain subject linkage
- Duplicate USUBJID detection
- Missing value reporting

### ADaM QC
- Duplicate detection by key variables
- Missing critical variables
- Treatment-emergent window validation
- Baseline value availability
- Population flag consistency
- Cross-dataset subject counts

## Documentation

Comprehensive documentation in `documents/` folder:

### SDTM Documentation
- **SDTM_Implementation_Guide.md**: Complete SDTM implementation guide
- **Data_Specifications.md**: Detailed variable specifications

### ADaM Documentation
- **pipeline_overview.md**: ADaM implementation guide
- **macro_library_guide.md**: Macro usage with examples

### TLF Documentation
- **TLF_User_Guide.md**: Complete TLF implementation guide with specifications

## Standards Compliance

This implementation follows:

- **CDISC SDTM v1.7** for tabulation data
- **CDISC SDTM IG v3.3** for implementation
- **CDISC ADaM v1.3** for analysis datasets
- **CDISC ADaM IG v1.3** for implementation
- **ICH E3** for TLF structure and content
- **ISO 8601** for date/time formats
- **ICH E6 GCP** guidelines
- **FDA Study Data Standards**

## Best Practices

### General
1. **Follow the order**: Raw → SDTM → ADaM → TLFs
2. **Check logs**: Review SAS log after each execution
3. **Validate outputs**: Review summary statistics and TLF outputs
4. **Document changes**: Comment modifications
5. **Backup data**: Maintain copies before changes

### SDTM Specific
1. **Run DM first**: Other domains require USUBJID from DM
2. **Set libraries**: Always call `%set_libnames()` first
3. **Validate dates**: Check ISO 8601 format compliance

### ADaM Specific
1. **Create ADSL first**: All other ADaM datasets require ADSL
2. **Load macros**: Include adam_macros.sas before programs
3. **Check baseline**: Verify baseline flags in SDTM data
4. **Test incrementally**: Run programs individually first

### TLF Specific
1. **Verify ADaM first**: Ensure all required ADaM datasets exist
2. **Check population flags**: Confirm SAFFL and other flags are set correctly
3. **Review outputs**: Open RTF files to verify formatting and content
4. **Validate numbers**: Cross-check n's between tables
5. **QC listings**: Verify sorting and data completeness

## Troubleshooting

### Common SDTM Issues

**Problem**: Library not assigned
```
ERROR: Library reference RAW is not assigned.
```
**Solution**: Call `%set_libnames(root_path=/home/user/SDTM)` first

**Problem**: Missing DM domain
```
ERROR: File SDTM.DM.DATA does not exist.
```
**Solution**: Run `sdtm_dm.sas` before other domains

### Common ADaM Issues

**Problem**: Macro not found
```
ERROR: The macro DERIVE_BASELINE does not exist.
```
**Solution**: Include `%include "codes/adam_macros.sas";`

**Problem**: ADSL not found
```
ERROR: File WORK.ADSL.DATA does not exist.
```
**Solution**: Run `adsl.sas` before other ADaM programs

**Problem**: No subjects in population flags
**Solution**: Verify TRTSDT is populated in SDTM DM/EX

## Performance Considerations

### SDTM Pipeline
- **Runtime**: ~1-2 minutes for 100 subjects
- **Memory**: Standard SAS allocation sufficient
- **Disk Space**: ~5 MB for complete datasets
- **Scalability**: Tested up to 10,000 subjects

### ADaM Pipeline
- **Runtime**: <1 minute for 10 subjects
- **Memory**: Standard allocation sufficient
- **Disk Space**: ~1 MB for complete datasets
- **Scalability**: Tested with up to 1000 subjects

## Customization

### Adapting for Your Study

1. **Modify Study Parameters**:
   - Edit STUDYID in transformation programs
   - Update treatment arms and doses
   - Adjust visit schedules and windows

2. **Add Subjects**:
   - Edit `generate_mock_data.sas` for SDTM
   - Edit `create_sdtm_*.sas` for ADaM testing

3. **Add Domains/Datasets**:
   - Use existing programs as templates
   - Follow SDTM IG or ADaM IG
   - Utilize macro library functions

4. **Add Custom Derivations**:
   - Add macros to appropriate macro library
   - Follow existing patterns
   - Document thoroughly

## Future Enhancements

Potential areas for expansion:

### SDTM
- Additional domains (CM, MH, SU, PR, SC)
- Supplemental qualifiers (SUPP--)
- Define.xml generation
- Validation rule engine

### ADaM
- Additional datasets (ADTTE, ADCM, ADMH, ADQS)
- Analysis Results Metadata (ARM)
- Automated validation against define

### TLF
- Additional tables (efficacy, exposure, disposition)
- Additional figures (Kaplan-Meier, forest plots, box plots)
- Interactive HTML outputs
- Automated shell generation

### Infrastructure
- Automated test framework
- Interactive reporting
- Database integration
- Parallel processing for large studies

## Version History

### Version 3.0 (2025-11-23)
- **Complete TLF implementation added**
- 9 TLF outputs (3 tables, 3 listings, 3 figures)
- Publication-quality RTF outputs following ICH E3
- Master TLF execution script
- Comprehensive TLF user guide
- End-to-end SDTM → ADaM → TLF pipeline

### Version 2.0 (2025-11-23)
- Complete ADaM implementation added
- Five ADaM datasets (ADSL, ADAE, ADLB, ADVS, ADEX)
- ADaM macro library with 10 functions
- ADaM documentation and guides
- End-to-end SDTM → ADaM pipeline

### Version 1.0 (2025-11-06)
- Initial SDTM implementation
- Five SDTM domains (DM, AE, VS, LB, EX)
- SDTM macro library with 20+ functions
- Mock data generation for 100 subjects
- Comprehensive SDTM documentation

## References

### CDISC Standards
- [CDISC SDTM Homepage](https://www.cdisc.org/standards/foundational/sdtm)
- [CDISC SDTM Implementation Guide](https://www.cdisc.org/standards/foundational/sdtmig)
- [CDISC ADaM Homepage](https://www.cdisc.org/standards/foundational/adam)
- [CDISC ADaM Implementation Guide](https://www.cdisc.org/standards/foundational/adamig)

### Regulatory
- [ICH E3 Guideline - Structure and Content of CSRs](https://www.ich.org/page/efficacy-guidelines)
- [FDA Study Data Standards](https://www.fda.gov/industry/fda-resources-data-standards/study-data-standards-resources)
- [FDA Study Data Technical Conformance Guide](https://www.fda.gov/regulatory-information/search-fda-guidance-documents/study-data-technical-conformance-guide)

### Community
- [PhUSE Wiki](https://advance.phuse.global)
- [CDISC Library](https://library.cdisc.org)

---

## Quick Reference Card

```sas
/* ===== COMPLETE END-TO-END PIPELINE ===== */

/* Option 1: SDTM → ADaM → TLF (Full pipeline) */
%include "codes/master_pipeline.sas";  /* SDTM: 100 subjects */
%include "codes/run_all.sas";          /* ADaM: uses SDTM data */
%include "tlf/run_all_tlf.sas";        /* TLF: publication outputs */

/* Option 2: SDTM only (100 subjects) */
%include "codes/master_pipeline.sas";

/* Option 3: ADaM only (10 subjects, quick testing) */
%include "codes/run_all.sas";

/* Option 4: TLF only (requires ADaM) */
%include "tlf/run_all_tlf.sas";

/* ===== STEP-BY-STEP EXECUTION ===== */

/* SDTM Pipeline */
%include "codes/macro_library.sas";
%set_libnames(root_path=/home/user/SDTM);
%include "codes/generate_mock_data.sas";
%include "codes/sdtm_dm.sas";  /* First! */
%include "codes/sdtm_ae.sas";
%include "codes/sdtm_vs.sas";
%include "codes/sdtm_lb.sas";
%include "codes/sdtm_ex.sas";

/* ADaM Pipeline */
%include "codes/adam_macros.sas";
/* Create SDTM mock data */
%include "data/create_sdtm_dm.sas";
%include "data/create_sdtm_ae.sas";
%include "data/create_sdtm_lb.sas";
%include "data/create_sdtm_vs.sas";
%include "data/create_sdtm_ex.sas";
%include "data/create_sdtm_ds.sas";
/* Create ADaM */
%include "codes/adsl.sas";     /* First! */
%include "codes/adae.sas";
%include "codes/adlb.sas";
%include "codes/advs.sas";
%include "codes/adex.sas";

/* TLF Pipeline */
%include "tlf/run_all_tlf.sas";  /* All TLFs at once */
/* Or run individual TLFs */
%include "tlf/tables/t_14_2_01_demographics.sas";
%include "tlf/listings/l_14_3_01_ae_listing.sas";
%include "tlf/figures/f_14_3_01_ae_over_time.sas";

/* ===== CHECK RESULTS ===== */
proc datasets library=sdtm; run;  /* SDTM datasets */
proc datasets library=work; run;  /* ADaM datasets */
/* TLF outputs in tlf/outputs/ directory */
```

---

**Project**: Complete Clinical Trial Data Pipeline (SDTM → ADaM → TLF)
**Version**: 3.0
**Last Updated**: 2025-11-23
**Standards**: CDISC SDTM v1.7, CDISC ADaM v1.3, ICH E3
**License**: Educational and reference purposes

---
