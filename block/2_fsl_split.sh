#!/usr/bin/env bash
set -euo pipefail

if (( $# == 0 )); then
    echo "Usage: $0 subject_dir [subject_dir ...]" >&2
    exit 1
fi

for sub in "$@"; do
    out="$sub/split"
    mkdir -p "$out"

    # Whole blocks: 165, 82 and 165 transients.
    mrs_tools split --file "$sub/preproc/metab.nii.gz" --dim DIM_DYN --index 164 --output "$out"
    mv "$out/metab_low.nii.gz" "$out/metab_rest1.nii.gz"
    mv "$out/metab_high.nii.gz" "$out/metab_before2ndsplit.nii.gz"

    mrs_tools split --file "$out/metab_before2ndsplit.nii.gz" --dim DIM_DYN --index 81 --output "$out"
    mv "$out/metab_before2ndsplit_low.nii.gz" "$out/metab_stim.nii.gz"
    mv "$out/metab_before2ndsplit_high.nii.gz" "$out/metab_rest2.nii.gz"

    # Rest sub-blocks: 83 and 82 transients.
    for tag in rest1 rest2; do
        mrs_tools split --file "$out/metab_${tag}.nii.gz" --dim DIM_DYN --index 82 --output "$out"
        mv "$out/metab_${tag}_low.nii.gz" "$out/metab_${tag}A.nii.gz"
        mv "$out/metab_${tag}_high.nii.gz" "$out/metab_${tag}B.nii.gz"
    done
done
