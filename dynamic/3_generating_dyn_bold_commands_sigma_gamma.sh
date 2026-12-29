#!/usr/bin/env bash
set -euo pipefail

if (( $# < 3 )); then
    echo "Usage: $0 basis_dir commands_file subject_dir [subject_dir ...]" >&2
    exit 1
fi

basis=$(realpath -e "$1")
commands="$2"
shift 2
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

# Gamma and sigma use the same design matrix.
{
    for sub in "$@"; do
        d="$(realpath -e "$sub")/dynamicfit"
        data="$d/preproc/dynfit_raw_hlsvd.nii.gz"
        evs="$d/evs_bold_raw.tsv"
        [[ -f "$data" && -f "$evs" ]] || {
            echo "Missing dynamic input for $sub" >&2
            exit 1
        }
        for model in gamma sigma; do
            cfg="$script_dir/helpers/fmrs_glm_bold_${model}.py"
            [[ -f "$cfg" ]] || exit 1
            printf '%q ' fsl_dynmrs --data "$data" --basis "$basis" \
                --dyn_config "$cfg" --time_variables "$evs" \
                --ppmlim 0.2 4.2 --baseline spline,flexible --metab_groups Mac \
                --report --overwrite --output "$d/dyn_raw_bold_${model}"
            printf '\n'
        done
    done
} > "$commands"
