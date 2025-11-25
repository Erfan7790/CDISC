# ADaM Macro Library Guide

## Overview

The ADaM macro library (`adam_macros.sas`) provides reusable SAS macros for common ADaM derivations. These macros standardize derivation logic and reduce code duplication across programs.

## Table of Contents

1. [Installation](#installation)
2. [Macro Catalog](#macro-catalog)
3. [Usage Examples](#usage-examples)
4. [Best Practices](#best-practices)

## Installation

Include the macro library at the beginning of your SAS program:

```sas
%include "codes/adam_macros.sas";
```

This loads all macros into your SAS session.

## Macro Catalog

### 1. derive_studyday

**Purpose**: Calculate study day from reference date and analysis date.

**Parameters**:
- `inds` - Input dataset name
- `outds` - Output dataset name
- `refdate` - Reference date variable (character, YYMMDD10)
- `anadate` - Analysis date variable (character, YYMMDD10)
- `studyday` - Output study day variable name

**Logic**:
- If analysis date >= reference date: study day = difference + 1
- If analysis date < reference date: study day = difference (negative)
- Missing dates result in missing study day

**Example**:
```sas
%derive_studyday(
    inds=mydata,
    outds=mydata_dy,
    refdate=RFSTDTC,
    anadate=AESTDTC,
    studyday=ASTDY
);
```

**Output**: Creates `ASTDY` variable in `mydata_dy` dataset.

---

### 2. derive_baseline

**Purpose**: Identify baseline records and merge baseline values to all records.

**Parameters**:
- `inds` - Input dataset name
- `outds` - Output dataset name
- `by_vars` - BY variables for grouping (e.g., USUBJID PARAMCD)
- `param` - Parameter variable containing values
- `baseline` - Output baseline value variable
- `baseline_flag` - Baseline flag variable name
- `baseline_cond` - Condition for identifying baseline records

**Logic**:
1. Identifies baseline records using specified condition
2. Creates baseline flag variable
3. Retains baseline value within each BY group
4. Merges baseline to all records in the group

**Example**:
```sas
%derive_baseline(
    inds=adlb_in,
    outds=adlb_base,
    by_vars=USUBJID PARAMCD,
    param=AVAL,
    baseline=BASE,
    baseline_flag=ABLFL,
    baseline_cond=VISITNUM=1
);
```

**Output**: Creates `BASE` and `ABLFL` variables.

---

### 3. derive_chg_pchg

**Purpose**: Calculate change from baseline and percent change from baseline.

**Parameters**:
- `inds` - Input dataset name
- `outds` - Output dataset name
- `aval` - Analysis value variable
- `base` - Baseline value variable
- `chg` - Change from baseline variable name
- `pchg` - Percent change variable name

**Formulas**:
- Change: CHG = AVAL - BASE
- Percent Change: PCHG = (CHG / BASE) × 100

**Example**:
```sas
%derive_chg_pchg(
    inds=adlb_base,
    outds=adlb_chg,
    aval=AVAL,
    base=BASE,
    chg=CHG,
    pchg=PCHG
);
```

**Output**: Creates `CHG` and `PCHG` variables.

---

### 4. derive_shift

**Purpose**: Create shift variable showing change in categorical status from baseline.

**Parameters**:
- `inds` - Input dataset name
- `outds` - Output dataset name
- `bnrind` - Baseline reference indicator
- `anrind` - Analysis reference indicator
- `shift` - Shift variable name

**Format**: "BASELINE_VALUE to CURRENT_VALUE"

**Example**:
```sas
%derive_shift(
    inds=adlb_chg,
    outds=adlb_shift,
    bnrind=BNRIND,
    anrind=ANRIND,
    shift=SHIFT1
);
```

**Output**: Creates `SHIFT1` variable (e.g., "NORMAL to HIGH").

---

### 5. derive_worst_flag

**Purpose**: Flag the worst occurrence based on severity within each group.

**Parameters**:
- `inds` - Input dataset name
- `outds` - Output dataset name
- `by_vars` - BY variables for grouping
- `sev_var` - Severity variable
- `worst_flag` - Worst flag variable name

**Severity Order**:
- MILD = 1
- MODERATE = 2
- SEVERE = 3

**Logic**: Identifies the most severe occurrence within each BY group.

**Example**:
```sas
%derive_worst_flag(
    inds=adae_in,
    outds=adae_worst,
    by_vars=USUBJID AEDECOD,
    sev_var=ASEV,
    worst_flag=AOCCMAXFL
);
```

**Output**: Creates `AOCCMAXFL='Y'` for worst occurrence.

---

### 6. derive_ady

**Purpose**: Derive analysis day (ADY) from reference date and analysis date variable.

**Parameters**:
- `inds` - Input dataset name
- `outds` - Output dataset name
- `rfstdtc` - Reference start date (character)
- `adt` - Analysis date (numeric)
- `ady` - Analysis day variable name

**Logic**: Same as derive_studyday but accepts numeric ADT input.

**Example**:
```sas
%derive_ady(
    inds=adlb_dates,
    outds=adlb_days,
    rfstdtc=RFSTDTC,
    adt=ADT,
    ady=ADY
);
```

**Output**: Creates `ADY` variable.

---

### 7. derive_dtype

**Purpose**: Create derived records (e.g., AVERAGE, MAXIMUM, MINIMUM).

**Parameters**:
- `inds` - Input dataset name
- `outds` - Output dataset name
- `by_vars` - BY variables for grouping
- `param` - Parameter variable to summarize
- `dtype` - Derivation type (AVERAGE, MAXIMUM, MINIMUM)
- `new_param` - New parameter code for derived records

**Example**:
```sas
%derive_dtype(
    inds=adlb_in,
    outds=adlb_avg,
    by_vars=USUBJID AVISITN,
    param=AVAL,
    dtype=AVERAGE,
    new_param=AVGVAL
);
```

**Output**: Appends derived records with DTYPE and new PARAMCD.

---

### 8. derive_locf

**Purpose**: Last Observation Carried Forward imputation.

**Parameters**:
- `inds` - Input dataset name
- `outds` - Output dataset name
- `by_vars` - BY variables for grouping
- `value_var` - Value variable to carry forward
- `locf_var` - LOCF variable name

**Logic**: Carries last non-missing value forward within BY groups.

**Example**:
```sas
%derive_locf(
    inds=adlb_in,
    outds=adlb_locf,
    by_vars=USUBJID PARAMCD,
    value_var=AVAL,
    locf_var=AVAL_LOCF
);
```

**Output**: Creates `AVAL_LOCF` with imputed values.

---

### 9. merge_supp

**Purpose**: Merge supplemental qualifiers to parent domain.

**Parameters**:
- `parent` - Parent dataset name
- `supp` - Supplemental dataset name
- `outds` - Output dataset name
- `idvar` - ID variable in SUPP dataset (e.g., AESEQ)

**Logic**: Transposes SUPP dataset and merges to parent by USUBJID and IDVAR.

**Example**:
```sas
%merge_supp(
    parent=ae,
    supp=suppae,
    outds=ae_merged,
    idvar=AESEQ
);
```

**Output**: Parent dataset with supplemental variables merged.

---

### 10. check_duplicates

**Purpose**: Check for and report duplicate records.

**Parameters**:
- `inds` - Input dataset name
- `key_vars` - Key variables for uniqueness check

**Logic**:
- Sorts by key variables
- Identifies duplicates
- Writes warnings to SAS log

**Example**:
```sas
%check_duplicates(
    inds=adsl,
    key_vars=STUDYID USUBJID
);
```

**Output**: Log messages showing any duplicate records.

## Usage Examples

### Example 1: Complete ADLB Derivation

```sas
/* Include macro library */
%include "codes/adam_macros.sas";

/* Step 1: Derive analysis day */
%derive_ady(
    inds=lb_with_dates,
    outds=lb_days,
    rfstdtc=RFSTDTC,
    adt=ADT,
    ady=ADY
);

/* Step 2: Derive baseline */
%derive_baseline(
    inds=lb_days,
    outds=lb_base,
    by_vars=USUBJID PARAMCD,
    param=AVAL,
    baseline=BASE,
    baseline_flag=ABLFL,
    baseline_cond=VISITNUM=1
);

/* Step 3: Calculate change from baseline */
%derive_chg_pchg(
    inds=lb_base,
    outds=lb_chg,
    aval=AVAL,
    base=BASE,
    chg=CHG,
    pchg=PCHG
);

/* Step 4: Derive shift */
%derive_shift(
    inds=lb_chg,
    outds=lb_shift,
    bnrind=BNRIND,
    anrind=ANRIND,
    shift=SHIFT1
);

/* Step 5: Check for duplicates */
%check_duplicates(
    inds=lb_shift,
    key_vars=USUBJID PARAMCD AVISITN ADY
);
```

### Example 2: ADAE Treatment-Emergent Flag

```sas
/* Derive analysis day for AE start */
%derive_studyday(
    inds=ae_merged,
    outds=ae_days,
    refdate=RFSTDTC,
    anadate=AESTDTC,
    studyday=ASTDY
);

/* Derive worst severity flag */
%derive_worst_flag(
    inds=ae_days,
    outds=ae_worst,
    by_vars=USUBJID AEDECOD,
    sev_var=ASEV,
    worst_flag=AOCCMAXFL
);
```

### Example 3: ADVS with Derived Parameters

```sas
/* Derive baseline for original parameters */
%derive_baseline(
    inds=vs_days,
    outds=vs_base,
    by_vars=USUBJID PARAMCD,
    param=AVAL,
    baseline=BASE,
    baseline_flag=ABLFL,
    baseline_cond=VISITNUM=1
);

/* Calculate change from baseline */
%derive_chg_pchg(
    inds=vs_base,
    outds=vs_chg,
    aval=AVAL,
    base=BASE,
    chg=CHG,
    pchg=PCHG
);
```

## Best Practices

### 1. Macro Naming Conventions
- Prefix all macro calls with `%`
- Use descriptive parameter names
- Follow CDISC naming for output variables

### 2. Error Handling
- Check SAS log after each macro call
- Validate output dataset existence
- Review variable counts and values

### 3. Documentation
- Comment macro calls explaining purpose
- Document any parameter customizations
- Note any deviations from standard usage

### 4. Testing
- Test macros with edge cases:
  - Missing values
  - Single-subject data
  - Multiple baseline records
- Validate results against expected outputs

### 5. Performance
- Sort data appropriately before macro calls
- Use WHERE clauses to filter data before processing
- Drop unnecessary variables early

### 6. Maintenance
- Keep macro library version controlled
- Document any modifications
- Test changes thoroughly

## Troubleshooting

### Common Issues

**Issue**: Macro not found
```
ERROR: The macro DERIVE_BASELINE does not exist.
```
**Solution**: Include the macro library before use:
```sas
%include "codes/adam_macros.sas";
```

**Issue**: Missing baseline values
**Solution**: Verify baseline condition matches your data:
```sas
/* Check baseline flag assignment */
proc freq data=mydata;
    tables ABLFL*VISITNUM / list missing;
run;
```

**Issue**: Incorrect BY variable sort
```
ERROR: BY variables are not properly sorted
```
**Solution**: Sort data before macro call:
```sas
proc sort data=mydata;
    by USUBJID PARAMCD;
run;
```

## Additional Resources

- CDISC ADaM Implementation Guide
- SAS Macro Language Reference
- Project-specific specifications

---

**Version**: 1.0
**Last Updated**: 2025-11-23
