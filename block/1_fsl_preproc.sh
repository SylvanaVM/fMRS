#!/usr/bin/env bash
set -euo pipefail

if (( $# == 0 )); then
    echo "Usage: $0 subject_dir [subject_dir ...]" >&2
    exit 1
fi

# Preprocessing shared by both fitting approaches.
for sub in "$@"; do
    fsl_mrs_preproc \
        --output "$sub/preproc" \
        --data "$sub/metab_raw_data/metab_raw.nii.gz" \
        --reference "$sub/metab_raw_data/wref_raw.nii.gz" \
        --leftshift 28 \
        --t1 "$sub/T1_biascorr.nii.gz" \
        --noremoval --noaverage --overwrite --report
done
