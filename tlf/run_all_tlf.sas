/******************************************************************************
* Program: run_all_tlf.sas
* Purpose: Master script to generate all TLFs (Tables, Listings, Figures)
* Input:   ADaM datasets (ADSL, ADAE, ADLB, ADVS, ADEX)
* Output:  All TLF outputs in tlf/outputs/
* Standard: CDISC ADaM v1.3
* Note:    Run this after creating ADaM datasets
******************************************************************************/

options nonumber nodate nocenter mprint;

/*--------------------------------------------------------------------------*/
/* Environment Setup                                                         */
/*--------------------------------------------------------------------------*/

%put NOTE: ========================================;
%put NOTE: Starting TLF Generation Pipeline;
%put NOTE: Date: %sysfunc(date(), date9.);
%put NOTE: Time: %sysfunc(time(), time8.);
%put NOTE: ========================================;

/* Set graphics options */
ods graphics on / reset=all imagefmt=png;

/* Create output directory if it doesn't exist */
%macro create_output_dir;
    %if %sysfunc(fileexist(tlf/outputs)) = 0 %then %do;
        %put NOTE: Creating tlf/outputs directory...;
        data _null_;
            rc = dcreate("outputs", "tlf");
            if rc = 0 then put "ERROR: Failed to create outputs directory";
            else put "NOTE: Created tlf/outputs directory successfully";
        run;
    %end;
    %else %do;
        %put NOTE: tlf/outputs directory already exists;
    %end;
%mend;
%create_output_dir;

/*--------------------------------------------------------------------------*/
/* Load ADaM Datasets (if not already loaded)                               */
/*--------------------------------------------------------------------------*/

%put NOTE: ========================================;
%put NOTE: Loading ADaM datasets...;
%put NOTE: ========================================;

%macro load_adam;
    /* Check if datasets exist, if not create them */
    %if not %sysfunc(exist(adsl)) %then %do;
        %put NOTE: ADSL not found, creating ADaM datasets...;
        %include "codes/adam_macros.sas";

        /* Create SDTM mock data */
        %put NOTE: Creating SDTM mock data...;
        %include "data/create_sdtm_dm.sas";
        %include "data/create_sdtm_ae.sas";
        %include "data/create_sdtm_lb.sas";
        %include "data/create_sdtm_vs.sas";
        %include "data/create_sdtm_ex.sas";
        %include "data/create_sdtm_ds.sas";

        /* Create ADaM datasets */
        %put NOTE: Creating ADaM datasets...;
        %include "codes/adsl.sas";
        %include "codes/adae.sas";
        %include "codes/adlb.sas";
        %include "codes/advs.sas";
        %include "codes/adex.sas";
    %end;
    %else %do;
        %put NOTE: ADaM datasets already loaded;
    %end;
%mend;
%load_adam;

/*--------------------------------------------------------------------------*/
/* Generate Tables                                                          */
/*--------------------------------------------------------------------------*/

%put NOTE: ========================================;
%put NOTE: Generating Tables...;
%put NOTE: ========================================;

%macro generate_tables;
    %put NOTE: Running Table 14-2.01 - Demographics...;
    %include "tlf/tables/t_14_2_01_demographics.sas";

    %put NOTE: Running Table 14-3.01 - AE Summary...;
    %include "tlf/tables/t_14_3_01_ae_summary.sas";

    %put NOTE: Running Table 14-3.05 - Lab Summary...;
    %include "tlf/tables/t_14_3_05_lab_summary.sas";

    %put NOTE: All tables generated successfully;
%mend;
%generate_tables;

/*--------------------------------------------------------------------------*/
/* Generate Listings                                                        */
/*--------------------------------------------------------------------------*/

%put NOTE: ========================================;
%put NOTE: Generating Listings...;
%put NOTE: ========================================;

%macro generate_listings;
    %put NOTE: Running Listing 14-1.01 - Demographics...;
    %include "tlf/listings/l_14_1_01_demographics.sas";

    %put NOTE: Running Listing 14-3.01 - AE Listing...;
    %include "tlf/listings/l_14_3_01_ae_listing.sas";

    %put NOTE: Running Listing 14-3.02 - Lab Listing...;
    %include "tlf/listings/l_14_3_02_lab_listing.sas";

    %put NOTE: All listings generated successfully;
%mend;
%generate_listings;

/*--------------------------------------------------------------------------*/
/* Generate Figures                                                         */
/*--------------------------------------------------------------------------*/

%put NOTE: ========================================;
%put NOTE: Generating Figures...;
%put NOTE: ========================================;

%macro generate_figures;
    %put NOTE: Running Figure 14-3.01 - AE Over Time...;
    %include "tlf/figures/f_14_3_01_ae_over_time.sas";

    %put NOTE: Running Figure 14-3.02 - Lab Trends...;
    %include "tlf/figures/f_14_3_02_lab_trends.sas";

    %put NOTE: Running Figure 14-3.03 - Vital Signs Trends...;
    %include "tlf/figures/f_14_3_03_vital_signs_trends.sas";

    %put NOTE: All figures generated successfully;
%mend;
%generate_figures;

/*--------------------------------------------------------------------------*/
/* Summary Report                                                           */
/*--------------------------------------------------------------------------*/

%put NOTE: ========================================;
%put NOTE: TLF Generation Summary;
%put NOTE: ========================================;

proc printto; run;

data _null_;
    put "NOTE: TLF GENERATION COMPLETE";
    put "NOTE: ";
    put "NOTE: Tables Generated:";
    put "NOTE:   - t_14_2_01_demographics.rtf";
    put "NOTE:   - t_14_3_01_ae_summary.rtf";
    put "NOTE:   - t_14_3_05_lab_summary.rtf";
    put "NOTE: ";
    put "NOTE: Listings Generated:";
    put "NOTE:   - l_14_1_01_demographics.rtf";
    put "NOTE:   - l_14_3_01_ae_listing.rtf";
    put "NOTE:   - l_14_3_02_lab_listing.rtf";
    put "NOTE: ";
    put "NOTE: Figures Generated:";
    put "NOTE:   - f_14_3_01_ae_over_time.rtf";
    put "NOTE:   - f_14_3_02_lab_trends.rtf";
    put "NOTE:   - f_14_3_03_vital_signs_trends.rtf";
    put "NOTE: ";
    put "NOTE: Output Location: tlf/outputs/";
    put "NOTE: ";
    put "NOTE: Total Processing Time: %sysfunc(time(), time8.)";
run;

%put NOTE: ========================================;
%put NOTE: All TLFs generated successfully!;
%put NOTE: Check tlf/outputs/ for results;
%put NOTE: ========================================;

ods graphics off;
