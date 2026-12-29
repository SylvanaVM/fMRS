#!/usr/bin/env bash
set -euo pipefail

if (( $# == 0 )); then
    echo "Usage: $0 subject_dir [subject_dir ...]" >&2
    exit 1
fi

# Remove residual water without averaging.
for sub in "$@"; do
    out="$sub/dynamicfit/preproc"
    mkdir -p "$out"
    fsl_mrs_proc remove --file "$sub/preproc/metab.nii.gz" \
        --output "$out" --filename dynfit_raw_hlsvd
done
