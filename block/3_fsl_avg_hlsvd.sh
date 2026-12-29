#!/usr/bin/env bash
set -euo pipefail

if (( $# == 0 )); then
    echo "Usage: $0 subject_dir [subject_dir ...]" >&2
    exit 1
fi

for sub in "$@"; do
    out="$sub/avg_hlsvd"
    mkdir -p "$out"

    for tag in rest1 rest1A rest1B stim rest2 rest2A rest2B; do
        # Average spectra and remove residual water.
        fsl_mrs_proc average \
            --file "$sub/split/metab_${tag}.nii.gz" \
            --dim DIM_DYN --output "$out" \
            -r --filename "metab_${tag}_avg"

        fsl_mrs_proc remove \
            --file "$out/metab_${tag}_avg.nii.gz" \
            --output "$out" --filename "metab_${tag}_avg_hlsvd"
    done
done
