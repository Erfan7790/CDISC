#!/usr/bin/env python3
"""
Generate Mock Clinical Trial Data
This script creates mock raw and SDTM data files in CSV format
"""

import pandas as pd
import numpy as np
from datetime import datetime, timedelta
import random
import os

# Set random seed for reproducibility
np.random.seed(12345)
random.seed(12345)

# Create output directories
os.makedirs('/home/user/SDTM/data/raw', exist_ok=True)
os.makedirs('/home/user/SDTM/data/sdtm', exist_ok=True)

print("="*80)
print("MOCK DATA GENERATION STARTING")
print("="*80)

# =============================================================================
# GENERATE RAW DEMOGRAPHICS DATA
# =============================================================================
print("\n[1/5] Generating Demographics data...")

demographics = []
for siteid in range(1, 6):  # 5 sites
    for subjid in range(1, 21):  # 20 subjects per site
        # Subject initials
        initials = ''.join(random.choices('ABCDEFGHIJKLMNOPQRSTUVWXYZ', k=3))

        # Sex
        sex = 'Female' if random.random() < 0.52 else 'Male'

        # Race
        race_rand = random.random()
        if race_rand < 0.75:
            race = 'White'
        elif race_rand < 0.90:
            race = 'Black or African American'
        elif race_rand < 0.95:
            race = 'Asian'
        else:
            race = 'Other'

        # Ethnicity
        ethnic = 'Hispanic or Latino' if random.random() < 0.15 else 'Not Hispanic or Latino'

        # Country
        country = 'USA'

        # Birth date - Age range 18-75
        birthdt = datetime(2025, 1, 1) - timedelta(days=365.25 * random.randint(18, 75) + random.randint(0, 365))

        # Treatment arm
        arm_rand = random.random()
        if arm_rand < 0.33:
            arm = 'Placebo'
            armcd = 'PLACEBO'
        elif arm_rand < 0.66:
            arm = 'Treatment A - Low Dose'
            armcd = 'TRT_A_L'
        else:
            arm = 'Treatment A - High Dose'
            armcd = 'TRT_A_H'

        # Study dates
        rfstdtc = datetime(2024, 6, 1) + timedelta(days=random.randint(0, 150))
        rfendtc = rfstdtc + timedelta(days=84 + random.randint(0, 30))
        rficdtc = rfstdtc - timedelta(days=random.randint(0, 7))

        demographics.append({
            'SITEID': siteid,
            'SUBJID': subjid,
            'INITIALS': initials,
            'SEX': sex,
            'RACE': race,
            'ETHNIC': ethnic,
            'COUNTRY': country,
            'ARM': arm,
            'ARMCD': armcd,
            'BIRTHDT': birthdt.strftime('%Y-%m-%d'),
            'RFSTDTC': rfstdtc.strftime('%Y-%m-%d'),
            'RFENDTC': rfendtc.strftime('%Y-%m-%d'),
            'RFICDTC': rficdtc.strftime('%Y-%m-%d')
        })

df_demographics = pd.DataFrame(demographics)
df_demographics.to_csv('/home/user/SDTM/data/raw/demographics.csv', index=False)
print(f"   Created: demographics.csv ({len(df_demographics)} records)")

# =============================================================================
# GENERATE RAW ADVERSE EVENTS DATA
# =============================================================================
print("\n[2/5] Generating Adverse Events data...")

ae_terms = [
    'Headache', 'Nausea', 'Fatigue', 'Dizziness', 'Diarrhea',
    'Upper Respiratory Infection', 'Back Pain', 'Insomnia', 'Anxiety',
    'Rash', 'Vomiting', 'Muscle Pain', 'Cough', 'Fever', 'Constipation'
]

adverse_events = []
for _, subject in df_demographics.iterrows():
    num_aes = np.random.binomial(4, 0.6)  # 0-4 AEs per subject

    for aeseq in range(1, num_aes + 1):
        aeterm = random.choice(ae_terms)

        # Severity
        sev_rand = random.random()
        if sev_rand < 0.6:
            aesev = 'MILD'
        elif sev_rand < 0.9:
            aesev = 'MODERATE'
        else:
            aesev = 'SEVERE'

        # Relationship
        rel_rand = random.random()
        if rel_rand < 0.3:
            aerel = 'NOT RELATED'
        elif rel_rand < 0.6:
            aerel = 'POSSIBLY RELATED'
        elif rel_rand < 0.85:
            aerel = 'PROBABLY RELATED'
        else:
            aerel = 'RELATED'

        # Start date
        rfstdtc = datetime.strptime(subject['RFSTDTC'], '%Y-%m-%d')
        rfendtc = datetime.strptime(subject['RFENDTC'], '%Y-%m-%d')
        aestdt = rfstdtc + timedelta(days=random.randint(0, (rfendtc - rfstdtc).days))

        # Duration
        duration = random.randint(1, 30)
        aeendt = aestdt + timedelta(days=duration)
        if aeendt > rfendtc:
            aeendt = rfendtc

        # Outcome
        out_rand = random.random()
        if out_rand < 0.7:
            aeout = 'RECOVERED'
        elif out_rand < 0.85:
            aeout = 'RECOVERING'
        elif out_rand < 0.95:
            aeout = 'NOT RECOVERED'
        else:
            aeout = 'UNKNOWN'

        # Action taken
        if aesev == 'SEVERE':
            aeacn = 'DRUG WITHDRAWN' if random.random() < 0.5 else 'DOSE REDUCED'
        elif aesev == 'MODERATE':
            if random.random() < 0.3:
                aeacn = 'DOSE REDUCED'
            elif random.random() < 0.5:
                aeacn = 'DOSE NOT CHANGED'
            else:
                aeacn = 'NONE'
        else:
            aeacn = 'NONE'

        adverse_events.append({
            'SITEID': subject['SITEID'],
            'SUBJID': subject['SUBJID'],
            'AESEQ': aeseq,
            'AETERM': aeterm,
            'AESEV': aesev,
            'AEREL': aerel,
            'AESTDT': aestdt.strftime('%Y-%m-%d'),
            'AEENDT': aeendt.strftime('%Y-%m-%d'),
            'AEOUT': aeout,
            'AEACN': aeacn
        })

df_adverse_events = pd.DataFrame(adverse_events)
df_adverse_events.to_csv('/home/user/SDTM/data/raw/adverse_events.csv', index=False)
print(f"   Created: adverse_events.csv ({len(df_adverse_events)} records)")

# =============================================================================
# GENERATE RAW VITAL SIGNS DATA
# =============================================================================
print("\n[3/5] Generating Vital Signs data...")

visit_names = ['Screening', 'Baseline', 'Week 4', 'Week 8', 'Week 12', 'Follow-up']
visit_days = [-7, 1, 28, 56, 84, 98]

vital_signs = []
for _, subject in df_demographics.iterrows():
    rfstdtc = datetime.strptime(subject['RFSTDTC'], '%Y-%m-%d')
    rfendtc = datetime.strptime(subject['RFENDTC'], '%Y-%m-%d')

    # Store baseline weight for consistent variation
    base_weight = np.random.normal(65, 15)

    for visit_num, (visit, day_offset) in enumerate(zip(visit_names, visit_days), 1):
        vsdt = rfstdtc + timedelta(days=day_offset)

        if vsdt <= rfendtc:
            # Systolic BP
            vital_signs.append({
                'SITEID': subject['SITEID'],
                'SUBJID': subject['SUBJID'],
                'VISIT': visit,
                'VISITNUM': visit_num,
                'VSDT': vsdt.strftime('%Y-%m-%d'),
                'VSTEST': 'Systolic Blood Pressure',
                'VSTESTCD': 'SYSBP',
                'VSORRES': round(np.random.normal(110, 10), 1),
                'VSORRESU': 'mmHg'
            })

            # Diastolic BP
            vital_signs.append({
                'SITEID': subject['SITEID'],
                'SUBJID': subject['SUBJID'],
                'VISIT': visit,
                'VISITNUM': visit_num,
                'VSDT': vsdt.strftime('%Y-%m-%d'),
                'VSTEST': 'Diastolic Blood Pressure',
                'VSTESTCD': 'DIABP',
                'VSORRES': round(np.random.normal(70, 5), 1),
                'VSORRESU': 'mmHg'
            })

            # Heart Rate
            vital_signs.append({
                'SITEID': subject['SITEID'],
                'SUBJID': subject['SUBJID'],
                'VISIT': visit,
                'VISITNUM': visit_num,
                'VSDT': vsdt.strftime('%Y-%m-%d'),
                'VSTEST': 'Heart Rate',
                'VSTESTCD': 'HR',
                'VSORRES': round(np.random.normal(72, 8), 1),
                'VSORRESU': 'beats/min'
            })

            # Temperature
            vital_signs.append({
                'SITEID': subject['SITEID'],
                'SUBJID': subject['SUBJID'],
                'VISIT': visit,
                'VISITNUM': visit_num,
                'VSDT': vsdt.strftime('%Y-%m-%d'),
                'VSTEST': 'Temperature',
                'VSTESTCD': 'TEMP',
                'VSORRES': round(np.random.normal(36.5, 0.5), 1),
                'VSORRESU': 'C'
            })

            # Weight
            vital_signs.append({
                'SITEID': subject['SITEID'],
                'SUBJID': subject['SUBJID'],
                'VISIT': visit,
                'VISITNUM': visit_num,
                'VSDT': vsdt.strftime('%Y-%m-%d'),
                'VSTEST': 'Weight',
                'VSTESTCD': 'WEIGHT',
                'VSORRES': round(base_weight + np.random.normal(0, 2), 1),
                'VSORRESU': 'kg'
            })

            # Height (only at first visit)
            if visit_num == 1:
                vital_signs.append({
                    'SITEID': subject['SITEID'],
                    'SUBJID': subject['SUBJID'],
                    'VISIT': visit,
                    'VISITNUM': visit_num,
                    'VSDT': vsdt.strftime('%Y-%m-%d'),
                    'VSTEST': 'Height',
                    'VSTESTCD': 'HEIGHT',
                    'VSORRES': round(np.random.normal(170, 10), 1),
                    'VSORRESU': 'cm'
                })

df_vital_signs = pd.DataFrame(vital_signs)
df_vital_signs.to_csv('/home/user/SDTM/data/raw/vital_signs.csv', index=False)
print(f"   Created: vital_signs.csv ({len(df_vital_signs)} records)")

# =============================================================================
# GENERATE RAW LABORATORY DATA
# =============================================================================
print("\n[4/5] Generating Laboratory data...")

laboratory = []
for _, subject in df_demographics.iterrows():
    rfstdtc = datetime.strptime(subject['RFSTDTC'], '%Y-%m-%d')
    rfendtc = datetime.strptime(subject['RFENDTC'], '%Y-%m-%d')

    for visit_num, (visit, day_offset) in enumerate(zip(visit_names, visit_days), 1):
        lbdt = rfstdtc + timedelta(days=day_offset)

        if lbdt <= rfendtc:
            # Hematology
            lab_tests = [
                ('HEMATOLOGY', 'Hemoglobin', 'HGB',
                 np.random.normal(14 if subject['SEX'] == 'Male' else 12.5, 1.5),
                 'g/dL', '12.0', '16.0'),
                ('HEMATOLOGY', 'White Blood Cell Count', 'WBC',
                 np.random.normal(7, 2), '10^9/L', '4.0', '11.0'),
                ('HEMATOLOGY', 'Platelet Count', 'PLAT',
                 np.random.normal(250, 50), '10^9/L', '150', '400'),
                # Chemistry
                ('CHEMISTRY', 'Glucose', 'GLUC',
                 np.random.normal(95, 10), 'mg/dL', '70', '100'),
                ('CHEMISTRY', 'Creatinine', 'CREAT',
                 np.random.normal(1.0, 0.2), 'mg/dL', '0.7', '1.3'),
                ('CHEMISTRY', 'Alanine Aminotransferase', 'ALT',
                 np.random.normal(25, 10), 'U/L', '7', '56'),
                ('CHEMISTRY', 'Aspartate Aminotransferase', 'AST',
                 np.random.normal(23, 8), 'U/L', '10', '40'),
                ('CHEMISTRY', 'Bilirubin', 'BILI',
                 np.random.normal(0.8, 0.3), 'mg/dL', '0.3', '1.2'),
            ]

            for lbcat, lbtest, lbtestcd, lborres, lborresu, lbornrlo, lbornrhi in lab_tests:
                laboratory.append({
                    'SITEID': subject['SITEID'],
                    'SUBJID': subject['SUBJID'],
                    'VISIT': visit,
                    'VISITNUM': visit_num,
                    'LBDT': lbdt.strftime('%Y-%m-%d'),
                    'LBCAT': lbcat,
                    'LBTEST': lbtest,
                    'LBTESTCD': lbtestcd,
                    'LBORRES': round(lborres, 2),
                    'LBORRESU': lborresu,
                    'LBORNRLO': lbornrlo,
                    'LBORNRHI': lbornrhi
                })

df_laboratory = pd.DataFrame(laboratory)
df_laboratory.to_csv('/home/user/SDTM/data/raw/laboratory.csv', index=False)
print(f"   Created: laboratory.csv ({len(df_laboratory)} records)")

# =============================================================================
# GENERATE RAW DRUG EXPOSURE DATA
# =============================================================================
print("\n[5/5] Generating Drug Exposure data...")

drug_exposure = []
for _, subject in df_demographics.iterrows():
    # Set treatment based on arm
    if subject['ARMCD'] == 'PLACEBO':
        extrt = 'Placebo'
        exdose = None
        exdosu = ''
    elif subject['ARMCD'] == 'TRT_A_L':
        extrt = 'Treatment A'
        exdose = 50
        exdosu = 'mg'
    else:  # TRT_A_H
        extrt = 'Treatment A'
        exdose = 100
        exdosu = 'mg'

    exdosfrq = 'QD'
    exroute = 'ORAL'
    exstdt = datetime.strptime(subject['RFSTDTC'], '%Y-%m-%d')

    # Most complete treatment, some discontinue early
    rfendtc = datetime.strptime(subject['RFENDTC'], '%Y-%m-%d')
    if random.random() < 0.85:
        exendt = rfendtc
    else:
        exendt = exstdt + timedelta(days=random.randint(0, (rfendtc - exstdt).days))

    drug_exposure.append({
        'SITEID': subject['SITEID'],
        'SUBJID': subject['SUBJID'],
        'EXTRT': extrt,
        'EXDOSE': exdose if exdose else '',
        'EXDOSU': exdosu,
        'EXDOSFRQ': exdosfrq,
        'EXROUTE': exroute,
        'EXSTDT': exstdt.strftime('%Y-%m-%d'),
        'EXENDT': exendt.strftime('%Y-%m-%d'),
        'EXONGO': 'N'
    })

df_drug_exposure = pd.DataFrame(drug_exposure)
df_drug_exposure.to_csv('/home/user/SDTM/data/raw/drug_exposure.csv', index=False)
print(f"   Created: drug_exposure.csv ({len(df_drug_exposure)} records)")

print("\n" + "="*80)
print("RAW DATA GENERATION COMPLETED")
print("="*80)

# =============================================================================
# GENERATE SDTM DATASETS
# =============================================================================
print("\n" + "="*80)
print("SDTM DATA GENERATION STARTING")
print("="*80)

# Helper function to calculate age
def calculate_age(birthdate, reference_date):
    birth = datetime.strptime(birthdate, '%Y-%m-%d')
    ref = datetime.strptime(reference_date, '%Y-%m-%d')
    age = ref.year - birth.year - ((ref.month, ref.day) < (birth.month, birth.day))
    return age

# Helper function to calculate study day
def calculate_study_day(event_date, reference_date):
    event = datetime.strptime(event_date, '%Y-%m-%d')
    ref = datetime.strptime(reference_date, '%Y-%m-%d')
    diff = (event - ref).days
    if diff >= 0:
        return diff + 1
    return diff

# =============================================================================
# CREATE SDTM DM (DEMOGRAPHICS)
# =============================================================================
print("\n[1/5] Creating SDTM DM domain...")

sdtm_dm = []
for _, subject in df_demographics.iterrows():
    usubjid = f"STUDY001-{subject['SITEID']:03d}-{subject['SITEID']*10000 + subject['SUBJID']:08d}"
    subjid = f"{subject['SITEID']*10000 + subject['SUBJID']:08d}"

    age = calculate_age(subject['BIRTHDT'], subject['RFICDTC'])
    sex = 'M' if subject['SEX'] == 'Male' else 'F'

    # Get exposure dates
    exp = df_drug_exposure[(df_drug_exposure['SITEID'] == subject['SITEID']) &
                            (df_drug_exposure['SUBJID'] == subject['SUBJID'])]
    rfxstdtc = exp['EXSTDT'].values[0] if len(exp) > 0 else ''
    rfxendtc = exp['EXENDT'].values[0] if len(exp) > 0 else ''

    sdtm_dm.append({
        'STUDYID': 'STUDY001',
        'DOMAIN': 'DM',
        'USUBJID': usubjid,
        'SUBJID': subjid,
        'RFSTDTC': subject['RFSTDTC'],
        'RFENDTC': subject['RFENDTC'],
        'RFXSTDTC': rfxstdtc,
        'RFXENDTC': rfxendtc,
        'RFICDTC': subject['RFICDTC'],
        'RFPENDTC': subject['RFENDTC'],
        'SITEID': f"{subject['SITEID']:03d}",
        'BRTHDTC': subject['BIRTHDT'],
        'AGE': age,
        'AGEU': 'YEARS',
        'SEX': sex,
        'RACE': subject['RACE'].upper(),
        'ETHNIC': 'HISPANIC OR LATINO' if 'HISPANIC' in subject['ETHNIC'].upper() else 'NOT HISPANIC OR LATINO',
        'ARMCD': subject['ARMCD'],
        'ARM': subject['ARM'].upper(),
        'ACTARMCD': subject['ARMCD'],
        'ACTARM': subject['ARM'].upper(),
        'COUNTRY': subject['COUNTRY'],
        'DMDTC': subject['RFICDTC'],
        'DMDY': calculate_study_day(subject['RFICDTC'], subject['RFSTDTC']),
        'INITIALS': subject['INITIALS']
    })

df_sdtm_dm = pd.DataFrame(sdtm_dm)
df_sdtm_dm = df_sdtm_dm.sort_values('USUBJID')
df_sdtm_dm.to_csv('/home/user/SDTM/data/sdtm/dm.csv', index=False)
print(f"   Created: dm.csv ({len(df_sdtm_dm)} records)")

# =============================================================================
# CREATE SDTM AE (ADVERSE EVENTS)
# =============================================================================
print("\n[2/5] Creating SDTM AE domain...")

# Body system mapping
body_system_map = {
    'HEADACHE': 'NERVOUS SYSTEM DISORDERS',
    'DIZZINESS': 'NERVOUS SYSTEM DISORDERS',
    'INSOMNIA': 'NERVOUS SYSTEM DISORDERS',
    'ANXIETY': 'NERVOUS SYSTEM DISORDERS',
    'NAUSEA': 'GASTROINTESTINAL DISORDERS',
    'VOMITING': 'GASTROINTESTINAL DISORDERS',
    'DIARRHEA': 'GASTROINTESTINAL DISORDERS',
    'CONSTIPATION': 'GASTROINTESTINAL DISORDERS',
    'FATIGUE': 'GENERAL DISORDERS AND ADMINISTRATION SITE CONDITIONS',
    'UPPER RESPIRATORY INFECTION': 'RESPIRATORY, THORACIC AND MEDIASTINAL DISORDERS',
    'COUGH': 'RESPIRATORY, THORACIC AND MEDIASTINAL DISORDERS',
    'BACK PAIN': 'MUSCULOSKELETAL AND CONNECTIVE TISSUE DISORDERS',
    'MUSCLE PAIN': 'MUSCULOSKELETAL AND CONNECTIVE TISSUE DISORDERS',
    'RASH': 'SKIN AND SUBCUTANEOUS TISSUE DISORDERS',
    'FEVER': 'INFECTIONS AND INFESTATIONS'
}

sdtm_ae = []
for _, ae in df_adverse_events.iterrows():
    usubjid = f"STUDY001-{ae['SITEID']:03d}-{ae['SITEID']*10000 + ae['SUBJID']:08d}"

    # Get subject's RFSTDTC
    subject = df_demographics[(df_demographics['SITEID'] == ae['SITEID']) &
                               (df_demographics['SUBJID'] == ae['SUBJID'])].iloc[0]

    aedecod = ae['AETERM'].upper()
    aebodsys = body_system_map.get(aedecod, 'GENERAL DISORDERS AND ADMINISTRATION SITE CONDITIONS')

    # Toxicity grade
    if ae['AESEV'] == 'MILD':
        aetoxgr = '1'
    elif ae['AESEV'] == 'MODERATE':
        aetoxgr = '2'
    else:
        aetoxgr = '3'

    # Serious event
    aeser = 'Y' if ae['AESEV'] == 'SEVERE' and random.random() < 0.3 else 'N'

    sdtm_ae.append({
        'STUDYID': 'STUDY001',
        'DOMAIN': 'AE',
        'USUBJID': usubjid,
        'AESEQ': ae['AESEQ'],
        'AETERM': ae['AETERM'].title(),
        'AEDECOD': aedecod,
        'AEBODSYS': aebodsys,
        'AESEV': ae['AESEV'],
        'AESER': aeser,
        'AEREL': ae['AEREL'],
        'AEACN': ae['AEACN'],
        'AEOUT': ae['AEOUT'],
        'AESTDTC': ae['AESTDT'],
        'AEENDTC': ae['AEENDT'],
        'AESTDY': calculate_study_day(ae['AESTDT'], subject['RFSTDTC']),
        'AEENDY': calculate_study_day(ae['AEENDT'], subject['RFSTDTC']),
        'AETOXGR': aetoxgr
    })

df_sdtm_ae = pd.DataFrame(sdtm_ae)
df_sdtm_ae = df_sdtm_ae.sort_values(['USUBJID', 'AESEQ'])
df_sdtm_ae.to_csv('/home/user/SDTM/data/sdtm/ae.csv', index=False)
print(f"   Created: ae.csv ({len(df_sdtm_ae)} records)")

# =============================================================================
# CREATE SDTM VS (VITAL SIGNS)
# =============================================================================
print("\n[3/5] Creating SDTM VS domain...")

sdtm_vs = []
vsseq = {}
for _, vs in df_vital_signs.iterrows():
    usubjid = f"STUDY001-{vs['SITEID']:03d}-{vs['SITEID']*10000 + vs['SUBJID']:08d}"

    if usubjid not in vsseq:
        vsseq[usubjid] = 0
    vsseq[usubjid] += 1

    # Get subject's RFSTDTC
    subject = df_demographics[(df_demographics['SITEID'] == vs['SITEID']) &
                               (df_demographics['SUBJID'] == vs['SUBJID'])].iloc[0]

    # Position and location
    vspos = ''
    vsloc = ''
    if vs['VSTESTCD'] in ['SYSBP', 'DIABP', 'HR']:
        vspos = 'SITTING'
    if vs['VSTESTCD'] in ['SYSBP', 'DIABP']:
        vsloc = 'ARM'
    if vs['VSTESTCD'] == 'TEMP':
        vsloc = 'ORAL'
    if vs['VSTESTCD'] in ['HEIGHT', 'WEIGHT']:
        vspos = 'STANDING'

    sdtm_vs.append({
        'STUDYID': 'STUDY001',
        'DOMAIN': 'VS',
        'USUBJID': usubjid,
        'VSSEQ': vsseq[usubjid],
        'VSTESTCD': vs['VSTESTCD'],
        'VSTEST': vs['VSTEST'].title(),
        'VSCAT': 'VITAL SIGNS',
        'VSORRES': str(vs['VSORRES']),
        'VSORRESU': vs['VSORRESU'],
        'VSSTRESC': str(vs['VSORRES']),
        'VSSTRESN': vs['VSORRES'],
        'VSSTRESU': vs['VSORRESU'],
        'VSPOS': vspos,
        'VSLOC': vsloc,
        'VISIT': vs['VISIT'],
        'VISITNUM': vs['VISITNUM'],
        'VSDTC': vs['VSDT'],
        'VSDY': calculate_study_day(vs['VSDT'], subject['RFSTDTC']),
        'VSBLFL': 'Y' if vs['VISIT'] == 'Baseline' else ''
    })

df_sdtm_vs = pd.DataFrame(sdtm_vs)
df_sdtm_vs = df_sdtm_vs.sort_values(['USUBJID', 'VSTESTCD', 'VISITNUM', 'VSSEQ'])
df_sdtm_vs.to_csv('/home/user/SDTM/data/sdtm/vs.csv', index=False)
print(f"   Created: vs.csv ({len(df_sdtm_vs)} records)")

# =============================================================================
# CREATE SDTM LB (LABORATORY)
# =============================================================================
print("\n[4/5] Creating SDTM LB domain...")

sdtm_lb = []
lbseq = {}
for _, lb in df_laboratory.iterrows():
    usubjid = f"STUDY001-{lb['SITEID']:03d}-{lb['SITEID']*10000 + lb['SUBJID']:08d}"

    if usubjid not in lbseq:
        lbseq[usubjid] = 0
    lbseq[usubjid] += 1

    # Get subject's RFSTDTC
    subject = df_demographics[(df_demographics['SITEID'] == lb['SITEID']) &
                               (df_demographics['SUBJID'] == lb['SUBJID'])].iloc[0]

    # Reference range indicator
    lbstnrlo = float(lb['LBORNRLO'])
    lbstnrhi = float(lb['LBORNRHI'])
    lbstresn = lb['LBORRES']

    if lbstresn < lbstnrlo:
        lbnrind = 'LOW'
    elif lbstresn > lbstnrhi:
        lbnrind = 'HIGH'
    else:
        lbnrind = 'NORMAL'

    sdtm_lb.append({
        'STUDYID': 'STUDY001',
        'DOMAIN': 'LB',
        'USUBJID': usubjid,
        'LBSEQ': lbseq[usubjid],
        'LBTESTCD': lb['LBTESTCD'],
        'LBTEST': lb['LBTEST'].title(),
        'LBCAT': lb['LBCAT'],
        'LBSPEC': 'BLOOD',
        'LBORRES': str(lb['LBORRES']),
        'LBORRESU': lb['LBORRESU'],
        'LBSTRESC': str(lb['LBORRES']),
        'LBSTRESN': lbstresn,
        'LBSTRESU': lb['LBORRESU'],
        'LBORNRLO': lb['LBORNRLO'],
        'LBORNRHI': lb['LBORNRHI'],
        'LBSTNRLO': lbstnrlo,
        'LBSTNRHI': lbstnrhi,
        'LBNRIND': lbnrind,
        'VISIT': lb['VISIT'],
        'VISITNUM': lb['VISITNUM'],
        'LBDTC': lb['LBDT'],
        'LBDY': calculate_study_day(lb['LBDT'], subject['RFSTDTC']),
        'LBBLFL': 'Y' if lb['VISIT'] == 'Baseline' else ''
    })

df_sdtm_lb = pd.DataFrame(sdtm_lb)
df_sdtm_lb = df_sdtm_lb.sort_values(['USUBJID', 'LBTESTCD', 'VISITNUM', 'LBSEQ'])
df_sdtm_lb.to_csv('/home/user/SDTM/data/sdtm/lb.csv', index=False)
print(f"   Created: lb.csv ({len(df_sdtm_lb)} records)")

# =============================================================================
# CREATE SDTM EX (EXPOSURE)
# =============================================================================
print("\n[5/5] Creating SDTM EX domain...")

sdtm_ex = []
for _, ex in df_drug_exposure.iterrows():
    usubjid = f"STUDY001-{ex['SITEID']:03d}-{ex['SITEID']*10000 + ex['SUBJID']:08d}"

    # Get subject's RFSTDTC
    subject = df_demographics[(df_demographics['SITEID'] == ex['SITEID']) &
                               (df_demographics['SUBJID'] == ex['SUBJID'])].iloc[0]

    # Calculate duration
    exstdt = datetime.strptime(ex['EXSTDT'], '%Y-%m-%d')
    exendt = datetime.strptime(ex['EXENDT'], '%Y-%m-%d')
    exdur = (exendt - exstdt).days + 1

    sdtm_ex.append({
        'STUDYID': 'STUDY001',
        'DOMAIN': 'EX',
        'USUBJID': usubjid,
        'EXSEQ': 1,
        'EXTRT': ex['EXTRT'].title(),
        'EXCAT': 'STUDY TREATMENT',
        'EXDOSE': ex['EXDOSE'] if ex['EXDOSE'] != '' else '',
        'EXDOSU': ex['EXDOSU'],
        'EXDOSFRM': 'TABLET',
        'EXDOSFRQ': ex['EXDOSFRQ'],
        'EXROUTE': ex['EXROUTE'],
        'EXSTDTC': ex['EXSTDT'],
        'EXENDTC': ex['EXENDT'],
        'EXSTDY': calculate_study_day(ex['EXSTDT'], subject['RFSTDTC']),
        'EXENDY': calculate_study_day(ex['EXENDT'], subject['RFSTDTC']),
        'EXDUR': exdur,
        'EPOCH': 'TREATMENT'
    })

df_sdtm_ex = pd.DataFrame(sdtm_ex)
df_sdtm_ex = df_sdtm_ex.sort_values(['USUBJID', 'EXSEQ'])
df_sdtm_ex.to_csv('/home/user/SDTM/data/sdtm/ex.csv', index=False)
print(f"   Created: ex.csv ({len(df_sdtm_ex)} records)")

print("\n" + "="*80)
print("SDTM DATA GENERATION COMPLETED")
print("="*80)

# =============================================================================
# SUMMARY STATISTICS
# =============================================================================
print("\n" + "="*80)
print("DATA GENERATION SUMMARY")
print("="*80)

print("\nRAW DATA:")
print(f"  - demographics.csv:      {len(df_demographics):>5} records")
print(f"  - adverse_events.csv:    {len(df_adverse_events):>5} records")
print(f"  - vital_signs.csv:       {len(df_vital_signs):>5} records")
print(f"  - laboratory.csv:        {len(df_laboratory):>5} records")
print(f"  - drug_exposure.csv:     {len(df_drug_exposure):>5} records")

print("\nSDTM DATA:")
print(f"  - dm.csv:                {len(df_sdtm_dm):>5} records")
print(f"  - ae.csv:                {len(df_sdtm_ae):>5} records")
print(f"  - vs.csv:                {len(df_sdtm_vs):>5} records")
print(f"  - lb.csv:                {len(df_sdtm_lb):>5} records")
print(f"  - ex.csv:                {len(df_sdtm_ex):>5} records")

print("\n" + "="*80)
print("ALL DATA FILES CREATED SUCCESSFULLY")
print("="*80)
print()
