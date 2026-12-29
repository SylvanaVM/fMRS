#!/usr/bin/env bash
set -euo pipefail

if (( $# == 0 )); then
    echo "Usage: $0 subject_dir [subject_dir ...]" >&2
    exit 1
fi

for sub in "$@"; do
    d="$sub/dynamicfit"
    mkdir -p "$d/preproc"

    # Preprocess without averaging or transient rejection.
    fsl_mrs_preproc \
        --output "$d/initial_preproc" \
        --data "$sub/metab_raw_data/metab_raw.nii.gz" \
        --reference "$sub/metab_raw_data/wref_raw.nii.gz" \
        --leftshift 28 \
        --t1 "$sub/T1_biascorr.nii.gz" \
        --noremoval --noaverage --overwrite --report

    # Remove residual water from the individual transients.
    fsl_mrs_proc remove \
        --file "$d/initial_preproc/metab.nii.gz" \
        --output "$d/preproc" --filename dynfit_raw_hlsvd
done
