/******************************************************************************
* Program: l_14_1_01_demographics.sas
* Purpose: Listing 14-1.01 - Subject Demographics Listing
* Input:   ADSL (Subject-Level Analysis Dataset)
* Output:  RTF listing in tlf/outputs/
* Standard: CDISC ADaM v1.3
* Note:    Complete listing of subject demographics
******************************************************************************/

options nonumber nodate nocenter;
ods escapechar='^';

/* Load datasets if not already loaded */
%macro check_adam;
    %if not %sysfunc(exist(adsl)) %then %do;
        %include "codes/adam_macros.sas";
        %include "data/create_sdtm_dm.sas";
        %include "data/create_sdtm_ex.sas";
        %include "codes/adsl.sas";
    %end;
%mend;
%check_adam;

/* Define output path */
%let outpath = tlf/outputs;

/*--------------------------------------------------------------------------*/
/* Step 1: Prepare listing dataset                                          */
/*--------------------------------------------------------------------------*/

data demo_listing;
    set adsl;
    where saffl = 'Y';

    /* Format dates */
    length rfstdtc_fmt rfendtc_fmt $10;
    if rfstdtc ne '' then rfstdtc_fmt = substr(rfstdtc, 1, 10);
    if rfendtc ne '' then rfendtc_fmt = substr(rfendtc, 1, 10);

    /* Format sex */
    length sex_fmt $6;
    if sex = 'M' then sex_fmt = 'Male';
    else if sex = 'F' then sex_fmt = 'Female';

    /* Format race */
    length race_fmt $40;
    if race = 'WHITE' then race_fmt = 'White';
    else if race = 'BLACK OR AFRICAN AMERICAN' then race_fmt = 'Black/African American';
    else if race = 'ASIAN' then race_fmt = 'Asian';
    else if race = 'AMERICAN INDIAN OR ALASKA NATIVE' then race_fmt = 'Am Indian/Alaska Native';
    else race_fmt = race;

    /* Format ethnicity */
    length ethnic_fmt $25;
    if ethnic = 'HISPANIC OR LATINO' then ethnic_fmt = 'Hispanic or Latino';
    else if ethnic = 'NOT HISPANIC OR LATINO' then ethnic_fmt = 'Not Hispanic or Latino';
    else ethnic_fmt = ethnic;

    /* Format values */
    length age_fmt weight_fmt height_fmt bmi_fmt $10;
    if age ne . then age_fmt = put(age, 3.0);
    if weightbl ne . then weight_fmt = put(weightbl, 5.1);
    if heightbl ne . then height_fmt = put(heightbl, 5.1);
    if bmi ne . then bmi_fmt = put(bmi, 5.1);

    keep usubjid siteid trt01a arm age_fmt sex_fmt race_fmt ethnic_fmt
         weight_fmt height_fmt bmi_fmt rfstdtc_fmt rfendtc_fmt
         dthfl ittfl saffl;
run;

proc sort data=demo_listing;
    by siteid usubjid;
run;

/*--------------------------------------------------------------------------*/
/* Step 2: Generate RTF output                                              */
/*--------------------------------------------------------------------------*/

ods rtf file="&outpath/l_14_1_01_demographics.rtf" style=journal
        bodytitle startpage=never;

options orientation=landscape;

title1 'Listing 14-1.01';
title2 'Subject Demographics and Baseline Characteristics';
title3 'Safety Population';
title4 ' ';

proc report data=demo_listing nowd split='|'
    style(report)=[cellpadding=2 frame=hsides rules=groups fontsize=8pt]
    style(header)=[background=white font_weight=bold fontsize=8pt]
    style(column)=[background=white fontsize=8pt];

    columns siteid usubjid trt01a age_fmt sex_fmt race_fmt ethnic_fmt
            weight_fmt height_fmt bmi_fmt rfstdtc_fmt rfendtc_fmt
            saffl ittfl;

    define siteid / display 'Site|ID' style(column)=[cellwidth=0.5in];
    define usubjid / display 'Subject|ID' style(column)=[cellwidth=0.9in];
    define trt01a / display 'Planned|Treatment' style(column)=[cellwidth=1.0in];
    define age_fmt / display 'Age|(years)' style(column)=[cellwidth=0.5in just=right];
    define sex_fmt / display 'Sex' style(column)=[cellwidth=0.5in];
    define race_fmt / display 'Race' style(column)=[cellwidth=1.3in];
    define ethnic_fmt / display 'Ethnicity' style(column)=[cellwidth=1.0in];
    define weight_fmt / display 'Weight|(kg)' style(column)=[cellwidth=0.6in just=right];
    define height_fmt / display 'Height|(cm)' style(column)=[cellwidth=0.6in just=right];
    define bmi_fmt / display 'BMI|(kg/m2)' style(column)=[cellwidth=0.6in just=right];
    define rfstdtc_fmt / display 'First|Study Date' style(column)=[cellwidth=0.8in];
    define rfendtc_fmt / display 'Last|Study Date' style(column)=[cellwidth=0.8in];
    define saffl / display 'Safety|Flag' style(column)=[cellwidth=0.5in];
    define ittfl / display 'ITT|Flag' style(column)=[cellwidth=0.4in];

    compute before siteid;
        line ' ';
    endcomp;
run;

footnote1 'Note: Subjects are sorted by site and subject ID.';
footnote2 'BMI = Body Mass Index; ITT = Intent-to-Treat';
footnote3 'Program: l_14_1_01_demographics.sas | Date: ' "%sysfunc(date(), date9.)";

ods rtf close;

options orientation=portrait;

title;
footnote;

%put NOTE: Listing 14-1.01 Demographics created successfully;
%put NOTE: Output file: &outpath/l_14_1_01_demographics.rtf;
