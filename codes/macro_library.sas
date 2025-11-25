/******************************************************************************
 * Program: macro_library.sas
 * Purpose: Library of reusable SAS macros for SDTM transformations
 * Author: SDTM Development Team
 * Date: 2025-11-06
 ******************************************************************************/

/******************************************************************************
 * Macro: set_libnames
 * Purpose: Set up library references for raw and SDTM data
 ******************************************************************************/
%macro set_libnames(root_path=);
    libname raw "&root_path./data/raw";
    libname sdtm "&root_path./data/sdtm";
    %put NOTE: Library references created successfully;
    %put NOTE: RAW = &root_path./data/raw;
    %put NOTE: SDTM = &root_path./data/sdtm;
%mend set_libnames;

/******************************************************************************
 * Macro: create_iso_date
 * Purpose: Convert date components to ISO 8601 format (YYYY-MM-DD)
 * Parameters:
 *   - var_in: Input variable name
 *   - var_out: Output variable name
 ******************************************************************************/
%macro create_iso_date(var_in=, var_out=);
    &var_out = put(&var_in, yymmdd10.);
%mend create_iso_date;

/******************************************************************************
 * Macro: create_iso_datetime
 * Purpose: Convert datetime to ISO 8601 format (YYYY-MM-DDTHH:MM:SS)
 * Parameters:
 *   - dt_var: Input datetime variable
 *   - var_out: Output variable name
 ******************************************************************************/
%macro create_iso_datetime(dt_var=, var_out=);
    &var_out = put(&dt_var, e8601dt.);
%mend create_iso_datetime;

/******************************************************************************
 * Macro: assign_domain
 * Purpose: Assign standard domain variable
 * Parameters:
 *   - domain: Domain code (DM, AE, VS, etc.)
 ******************************************************************************/
%macro assign_domain(domain=);
    length DOMAIN $2;
    DOMAIN = "&domain";
%mend assign_domain;

/******************************************************************************
 * Macro: create_studyid
 * Purpose: Assign STUDYID variable
 * Parameters:
 *   - study: Study identifier
 ******************************************************************************/
%macro create_studyid(study=);
    length STUDYID $12;
    STUDYID = "&study";
%mend create_studyid;

/******************************************************************************
 * Macro: create_usubjid
 * Purpose: Create unique subject identifier
 * Parameters:
 *   - study: Study identifier
 *   - site: Site number variable
 *   - subj: Subject number variable
 ******************************************************************************/
%macro create_usubjid(study=, site=, subj=);
    length USUBJID $40;
    USUBJID = catx('-', "&study", put(&site, z3.), put(&subj, z4.));
%mend create_usubjid;

/******************************************************************************
 * Macro: check_dataset
 * Purpose: Check if dataset exists and print observation count
 * Parameters:
 *   - dsn: Dataset name (library.dataset)
 ******************************************************************************/
%macro check_dataset(dsn=);
    %if %sysfunc(exist(&dsn)) %then %do;
        %let dsid = %sysfunc(open(&dsn));
        %let nobs = %sysfunc(attrn(&dsid, nobs));
        %let rc = %sysfunc(close(&dsid));
        %put NOTE: Dataset &dsn exists with &nobs observations;
    %end;
    %else %do;
        %put WARNING: Dataset &dsn does not exist;
    %end;
%mend check_dataset;

/******************************************************************************
 * Macro: sort_sdtm
 * Purpose: Sort SDTM dataset by standard keys
 * Parameters:
 *   - inds: Input dataset
 *   - outds: Output dataset
 *   - sortkeys: Sort variables
 ******************************************************************************/
%macro sort_sdtm(inds=, outds=, sortkeys=);
    proc sort data=&inds out=&outds;
        by &sortkeys;
    run;
    %check_dataset(dsn=&outds);
%mend sort_sdtm;

/******************************************************************************
 * Macro: create_seq
 * Purpose: Create sequence number variable
 * Parameters:
 *   - prefix: Domain prefix (e.g., AE, VS)
 *   - by_vars: BY variables for sequencing
 ******************************************************************************/
%macro create_seq(prefix=, by_vars=);
    %if %length(&by_vars) > 0 %then %do;
        by &by_vars;
    %end;

    %if %length(&by_vars) > 0 %then %do;
        if first.%scan(&by_vars, -1, ' ') then &prefix.SEQ = 0;
    %end;
    %else %do;
        if _N_ = 1 then &prefix.SEQ = 0;
    %end;

    &prefix.SEQ + 1;
%mend create_seq;

/******************************************************************************
 * Macro: apply_var_attributes
 * Purpose: Apply variable attributes (label and length)
 * Parameters:
 *   - var: Variable name
 *   - label: Variable label
 *   - length: Variable length
 *   - type: Variable type (C for character, N for numeric)
 ******************************************************************************/
%macro apply_var_attributes(var=, label=, length=, type=C);
    %if &type = C %then %do;
        length &var $&length;
    %end;
    label &var = "&label";
%mend apply_var_attributes;

/******************************************************************************
 * Macro: export_to_csv
 * Purpose: Export SDTM dataset to CSV format
 * Parameters:
 *   - inds: Input dataset
 *   - outfile: Output CSV file path
 ******************************************************************************/
%macro export_to_csv(inds=, outfile=);
    proc export data=&inds
        outfile="&outfile"
        dbms=csv replace;
    run;
    %put NOTE: Exported &inds to &outfile;
%mend export_to_csv;

/******************************************************************************
 * Macro: generate_data_summary
 * Purpose: Generate summary statistics for a dataset
 * Parameters:
 *   - inds: Input dataset
 ******************************************************************************/
%macro generate_data_summary(inds=);
    title "Data Summary for &inds";
    proc contents data=&inds order=varnum;
    run;

    proc freq data=&inds;
        tables _character_ / missing;
    run;

    proc means data=&inds n nmiss min max mean median;
        var _numeric_;
    run;
    title;
%mend generate_data_summary;

/******************************************************************************
 * Macro: validate_required_vars
 * Purpose: Check if required variables exist in dataset
 * Parameters:
 *   - inds: Input dataset
 *   - req_vars: Space-separated list of required variables
 ******************************************************************************/
%macro validate_required_vars(inds=, req_vars=);
    %let dsid = %sysfunc(open(&inds));
    %let all_exist = 1;

    %let i = 1;
    %let var = %scan(&req_vars, &i, ' ');

    %do %while(&var ne );
        %let varnum = %sysfunc(varnum(&dsid, &var));
        %if &varnum = 0 %then %do;
            %put ERROR: Required variable &var not found in &inds;
            %let all_exist = 0;
        %end;
        %let i = %eval(&i + 1);
        %let var = %scan(&req_vars, &i, ' ');
    %end;

    %let rc = %sysfunc(close(&dsid));

    %if &all_exist = 1 %then %do;
        %put NOTE: All required variables exist in &inds;
    %end;
%mend validate_required_vars;

/******************************************************************************
 * Macro: create_age
 * Purpose: Calculate age from birth date and reference date
 * Parameters:
 *   - bdate: Birth date variable
 *   - refdate: Reference date variable
 *   - age_var: Output age variable name
 ******************************************************************************/
%macro create_age(bdate=, refdate=, age_var=AGE);
    &age_var = floor(yrdif(&bdate, &refdate, 'AGE'));
    if &age_var < 0 then &age_var = .;
%mend create_age;

/******************************************************************************
 * Macro: standardize_sex
 * Purpose: Standardize sex/gender coding to SDTM values
 * Parameters:
 *   - sex_in: Input sex variable
 *   - sex_out: Output sex variable (M/F/U)
 ******************************************************************************/
%macro standardize_sex(sex_in=, sex_out=SEX);
    length &sex_out $1;
    &sex_out = upcase(substr(&sex_in, 1, 1));
    if &sex_out not in ('M', 'F') then &sex_out = 'U';
%mend standardize_sex;

/******************************************************************************
 * Macro: log_process_start
 * Purpose: Log the start of a process
 * Parameters:
 *   - process_name: Name of the process
 ******************************************************************************/
%macro log_process_start(process_name=);
    %put ;
    %put ========================================================================;
    %put PROCESS START: &process_name;
    %put START TIME: %sysfunc(datetime(), datetime20.);
    %put ========================================================================;
    %put ;
%mend log_process_start;

/******************************************************************************
 * Macro: log_process_end
 * Purpose: Log the end of a process
 * Parameters:
 *   - process_name: Name of the process
 ******************************************************************************/
%macro log_process_end(process_name=);
    %put ;
    %put ========================================================================;
    %put PROCESS END: &process_name;
    %put END TIME: %sysfunc(datetime(), datetime20.);
    %put ========================================================================;
    %put ;
%mend log_process_end;

/******************************************************************************
 * End of macro_library.sas
 ******************************************************************************/
