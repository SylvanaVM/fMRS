#!/usr/bin/env bash
set -euo pipefail

if (( $# < 3 )); then
    echo "Usage: $0 basis_dir commands_file subject_dir [subject_dir ...]" >&2
    exit 1
fi

basis=$(realpath -e "$1")
commands="$2"
shift 2

# Write one fitting command per block.
{
    for sub in "$@"; do
        sub=$(realpath -e "$sub")
        mkdir -p "$sub/fitting"
        for tag in rest1 rest1A rest1B stim rest2 rest2A rest2B; do
            data="$sub/avg_hlsvd/metab_${tag}_avg_hlsvd.nii.gz"
            [[ -f "$data" && -f "$sub/preproc/wref.nii.gz" && -f "$sub/segmentation.json" ]] || {
                echo "Missing fitting input for $sub ($tag)" >&2
                exit 1
            }
            printf '%q ' fsl_mrs --data "$data" --basis "$basis" \
                --output "$sub/fitting/metab_${tag}" \
                --algo MH --mh_samples 100000 --metab_groups Mac \
                --combine NAA NAAG --combine PCh GPC \
                --baseline spline,flexible --h2o "$sub/preproc/wref.nii.gz" \
                --tissue_frac "$sub/segmentation.json" --overwrite --report
            printf '\n'
        done
    done
} > "$commands"
