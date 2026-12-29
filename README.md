# 7T fMRS: Block-Averaged and Dynamic Spectral Fitting

Scripts accompanying the manuscript *Dynamic vs Block-Averaged Spectral Fitting for Visual Cortex Glutamate Changes using 7T fMRS: Recommendations for Neuropsychiatric Research*.

## Software

- FSL-MRS 2.3.1 (block-averaged analysis)
- FSL-MRS 2.4.1 (dynamic analysis)
- Python (NumPy, pandas, NiBabel and Nilearn)
- Bash

## Input data

The scripts take participant directories as arguments. Each directory should contain:

```text
metab_raw_data/
    metab_raw.nii.gz
    wref_raw.nii.gz
T1_biascorr.nii.gz
segmentation.json
```

The input spectroscopy files are in NIfTI-MRS format. The tissue fractions and STEAM basis set are required for block-averaged fitting. The same basis set is used for dynamic fitting. Participant data are not included.

## Block-averaged fitting

Run the scripts in `block/` in numerical order. Step 1 is shared with dynamic fitting. Step 4 generates the fitting commands rather than running them.

## Dynamic fitting

Run the scripts in `dynamic/` in numerical order, following shared preprocessing (`block/1_fsl_preproc.sh`). The design matrix and the gamma and sigma configuration files are generated or read using the scripts in `dynamic/helpers/`. Step 3 generates the fitting commands rather than running them.

The preprocessing and fitting scripts take the participant directories as arguments. The fitting command generators also take a basis directory and output commands filename, in that order. Generated commands can be run with Bash or submitted to an FSL-compatible job scheduler.
