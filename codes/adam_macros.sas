/********************************************************************************
* Program: adam_macros.sas
* Purpose: Macro library for ADaM dataset creation
* Author: ADaM Pipeline
* Date: 2025-11-23
* Description: Contains reusable macros for common ADaM derivations
********************************************************************************/

/********************************************************************************
* Macro: derive_studyday
* Purpose: Derive study day from reference date and analysis date
* Parameters:
*   inds - Input dataset
*   outds - Output dataset
*   refdate - Reference date variable (e.g., RFSTDTC)
*   anadate - Analysis date variable (e.g., AESTDTC)
*   studyday - Output study day variable (e.g., ASTDY)
********************************************************************************/
%macro derive_studyday(inds=, outds=, refdate=, anadate=, studyday=);
    data &outds;
        set &inds;

        if &anadate ne '' and &refdate ne '' then do;
            _refdt = input(&refdate, yymmdd10.);
            _anadt = input(&anadate, yymmdd10.);

            if _anadt >= _refdt then
                &studyday = _anadt - _refdt + 1;
            else
                &studyday = _anadt - _refdt;
        end;
        else &studyday = .;

        drop _refdt _anadt;
    run;
%mend derive_studyday;

/********************************************************************************
* Macro: derive_baseline
* Purpose: Derive baseline records and baseline flag
* Parameters:
*   inds - Input dataset
*   outds - Output dataset
*   by_vars - BY variables for grouping (e.g., USUBJID PARAMCD)
*   param - Parameter variable (e.g., AVAL)
*   baseline - Output baseline variable (e.g., BASE)
*   baseline_flag - Baseline flag variable (e.g., ABLFL)
*   baseline_cond - Condition for baseline (e.g., VISITNUM=1)
********************************************************************************/
%macro derive_baseline(inds=, outds=, by_vars=, param=, baseline=,
                       baseline_flag=, baseline_cond=);
    /* Sort by BY variables and visit */
    proc sort data=&inds;
        by &by_vars;
    run;

    /* Derive baseline flag */
    data _temp1;
        set &inds;
        if &baseline_cond then &baseline_flag = 'Y';
        else &baseline_flag = '';
    run;

    /* Merge baseline value */
    data _temp2;
        set _temp1;
        by &by_vars;
        retain _base;

        if first.%scan(&by_vars, -1, %str( )) then _base = .;

        if &baseline_flag = 'Y' and &param ne . then _base = &param;

        &baseline = _base;

        drop _base;
    run;

    /* Output dataset */
    data &outds;
        set _temp2;
    run;

    /* Clean up temporary datasets */
    proc datasets library=work nolist;
        delete _temp1 _temp2;
    quit;
%mend derive_baseline;

/********************************************************************************
* Macro: derive_chg_pchg
* Purpose: Derive change from baseline and percent change
* Parameters:
*   inds - Input dataset
*   outds - Output dataset
*   aval - Analysis value variable (e.g., AVAL)
*   base - Baseline value variable (e.g., BASE)
*   chg - Change from baseline variable (e.g., CHG)
*   pchg - Percent change variable (e.g., PCHG)
********************************************************************************/
%macro derive_chg_pchg(inds=, outds=, aval=, base=, chg=, pchg=);
    data &outds;
        set &inds;

        /* Change from baseline */
        if &aval ne . and &base ne . then
            &chg = &aval - &base;
        else
            &chg = .;

        /* Percent change from baseline */
        if &chg ne . and &base ne . and &base ne 0 then
            &pchg = (&chg / &base) * 100;
        else
            &pchg = .;
    run;
%mend derive_chg_pchg;

/********************************************************************************
* Macro: derive_shift
* Purpose: Derive shift from baseline for categorical variables
* Parameters:
*   inds - Input dataset
*   outds - Output dataset
*   bnrind - Baseline reference indicator (e.g., BNRIND)
*   anrind - Analysis reference indicator (e.g., ANRIND)
*   shift - Shift variable (e.g., SHIFT1)
********************************************************************************/
%macro derive_shift(inds=, outds=, bnrind=, anrind=, shift=);
    data &outds;
        set &inds;
        length &shift $40;

        if &bnrind ne '' and &anrind ne '' then
            &shift = trim(&bnrind) || ' to ' || trim(&anrind);
        else
            &shift = '';
    run;
%mend derive_shift;

/********************************************************************************
* Macro: derive_worst_flag
* Purpose: Derive worst flag based on severity
* Parameters:
*   inds - Input dataset
*   outds - Output dataset
*   by_vars - BY variables for grouping
*   sev_var - Severity variable (e.g., ASEV)
*   sev_order - Severity order dataset
*   worst_flag - Worst flag variable (e.g., AWTFL)
********************************************************************************/
%macro derive_worst_flag(inds=, outds=, by_vars=, sev_var=, worst_flag=);
    /* Assign numeric severity */
    data _temp1;
        set &inds;
        if upcase(&sev_var) = 'MILD' then _sevn = 1;
        else if upcase(&sev_var) = 'MODERATE' then _sevn = 2;
        else if upcase(&sev_var) = 'SEVERE' then _sevn = 3;
        else _sevn = .;
    run;

    /* Sort and identify worst */
    proc sort data=_temp1;
        by &by_vars descending _sevn;
    run;

    data &outds;
        set _temp1;
        by &by_vars;

        if first.%scan(&by_vars, -1, %str( )) then &worst_flag = 'Y';
        else &worst_flag = '';

        drop _sevn;
    run;

    /* Clean up */
    proc datasets library=work nolist;
        delete _temp1;
    quit;
%mend derive_worst_flag;

/********************************************************************************
* Macro: derive_ady
* Purpose: Derive analysis day (ADY) from RFSTDTC and ADT
* Parameters:
*   inds - Input dataset
*   outds - Output dataset
*   rfstdtc - Reference start date variable
*   adt - Analysis date variable
*   ady - Analysis day variable
********************************************************************************/
%macro derive_ady(inds=, outds=, rfstdtc=, adt=, ady=);
    data &outds;
        set &inds;

        if &adt ne . and &rfstdtc ne '' then do;
            _rfstdt = input(&rfstdtc, yymmdd10.);

            if &adt >= _rfstdt then
                &ady = &adt - _rfstdt + 1;
            else
                &ady = &adt - _rfstdt;
        end;
        else &ady = .;

        drop _rfstdt;
    run;
%mend derive_ady;

/********************************************************************************
* Macro: derive_dtype
* Purpose: Create derived records (e.g., average, max, min)
* Parameters:
*   inds - Input dataset
*   outds - Output dataset
*   by_vars - BY variables for grouping
*   param - Parameter variable
*   dtype - Derivation type (AVERAGE, MAXIMUM, MINIMUM)
*   new_param - New parameter code
********************************************************************************/
%macro derive_dtype(inds=, outds=, by_vars=, param=, dtype=, new_param=);
    /* Calculate derived value */
    proc means data=&inds noprint;
        by &by_vars;
        var &param;
        output out=_derived
            %if %upcase(&dtype) = AVERAGE %then mean=_val;
            %else %if %upcase(&dtype) = MAXIMUM %then max=_val;
            %else %if %upcase(&dtype) = MINIMUM %then min=_val;
        ;
    run;

    /* Create derived records */
    data &outds;
        set &inds _derived(in=derived);

        if derived then do;
            &param = _val;
            PARAMCD = "&new_param";
            DTYPE = "&dtype";
        end;

        drop _TYPE_ _FREQ_ _val;
    run;

    /* Clean up */
    proc datasets library=work nolist;
        delete _derived;
    quit;
%mend derive_dtype;

/********************************************************************************
* Macro: derive_last_obs
* Purpose: Derive last observation carried forward (LOCF)
* Parameters:
*   inds - Input dataset
*   outds - Output dataset
*   by_vars - BY variables for grouping
*   value_var - Value variable to carry forward
*   locf_var - LOCF variable
********************************************************************************/
%macro derive_locf(inds=, outds=, by_vars=, value_var=, locf_var=);
    proc sort data=&inds;
        by &by_vars;
    run;

    data &outds;
        set &inds;
        by &by_vars;

        retain _last_val;

        if first.%scan(&by_vars, -1, %str( )) then _last_val = .;

        if &value_var ne . then _last_val = &value_var;

        &locf_var = _last_val;

        drop _last_val;
    run;
%mend derive_locf;

/********************************************************************************
* Macro: merge_supp
* Purpose: Merge supplemental qualifiers to parent domain
* Parameters:
*   parent - Parent dataset
*   supp - Supplemental dataset
*   outds - Output dataset
*   idvar - ID variable in SUPP dataset
********************************************************************************/
%macro merge_supp(parent=, supp=, outds=, idvar=);
    /* Transpose supplemental dataset */
    proc transpose data=&supp out=_supp_trans prefix=_;
        by STUDYID USUBJID &idvar;
        id QNAM;
        var QVAL;
    run;

    /* Merge with parent */
    data &outds;
        merge &parent(in=a) _supp_trans(drop=_NAME_);
        by STUDYID USUBJID &idvar;
        if a;
    run;

    /* Clean up */
    proc datasets library=work nolist;
        delete _supp_trans;
    quit;
%mend merge_supp;

/********************************************************************************
* Macro: check_duplicates
* Purpose: Check for duplicate records
* Parameters:
*   inds - Input dataset
*   key_vars - Key variables for duplicate check
********************************************************************************/
%macro check_duplicates(inds=, key_vars=);
    proc sort data=&inds out=_dup_check nodupkey dupout=_duplicates;
        by &key_vars;
    run;

    data _null_;
        set _duplicates nobs=ndup;
        if _n_ = 1 then do;
            put "WARNING: Found " ndup "duplicate records in &inds";
            put "Key variables: &key_vars";
        end;
        put &key_vars;
    run;

    /* Clean up */
    proc datasets library=work nolist;
        delete _dup_check _duplicates;
    quit;
%mend check_duplicates;

/* End of macro library */
%put NOTE: ADaM macro library loaded successfully;
