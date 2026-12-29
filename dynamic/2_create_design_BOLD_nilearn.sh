#!/usr/bin/env bash
set -euo pipefail

if (( $# == 0 )); then
    echo "Usage: $0 subject_dir [subject_dir ...]" >&2
    exit 1
fi

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

for sub in "$@"; do
    d="$sub/dynamicfit"
    python "$script_dir/helpers/make_evs_nilearn.py" \
        --data "$d/preproc/dynfit_raw_hlsvd.nii.gz" \
        --stim_on 660.0 --stim_off 990.0 --tr 4 \
        --out "$d/evs_bold_raw.tsv"
done
