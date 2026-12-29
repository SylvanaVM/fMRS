#!/usr/bin/env python3
"""Generate a design matrix for unaveraged dynamic fMRS fitting."""

import argparse
import json
from pathlib import Path

import nibabel as nib
import numpy as np
import pandas as pd
from nilearn.glm.first_level import make_first_level_design_matrix


def read_mrs(path: Path) -> tuple[int, dict]:
    """Read the number of DIM_DYN acquisitions and NIfTI-MRS JSON metadata."""
    image = nib.load(str(path))
    if len(image.shape) < 5 or any(n != 1 for n in image.shape[5:]):
        raise ValueError(f"Expected one dynamic dimension in {path}; got {image.shape}")

    for extension in image.header.extensions:
        try:
            content = extension.get_content()
            if isinstance(content, dict):
                metadata = content
            else:
                metadata = json.loads(content.rstrip(b"\x00") if isinstance(content, bytes)
                                      else content.rstrip("\x00"))
            if metadata.get("dim_5") == "DIM_DYN":
                return image.shape[4], metadata
        except (ValueError, TypeError, UnicodeDecodeError, NotImplementedError):
            continue
    raise ValueError(f"DIM_DYN metadata not found in {path}")


def main() -> None:
    """Save the stimulus, drift and constant regressors as a TSV."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--data", type=Path, required=True)
    parser.add_argument("--stim_on", type=float, required=True)
    parser.add_argument("--stim_off", type=float, required=True)
    parser.add_argument("--tr", type=float, required=True)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()

    n_scans, _ = read_mrs(args.data)
    if n_scans != 412:
        raise ValueError(f"Expected 412 transients, found {n_scans}")

    frame_times = np.arange(n_scans) * args.tr
    events = pd.DataFrame({
        "trial_type": ["STIM"],
        "onset": [args.stim_on],
        "duration": [args.stim_off - args.stim_on],
    })
    design_matrix = make_first_level_design_matrix(
        frame_times,
        events,
        drift_model="polynomial",
        drift_order=1,
        hrf_model="glover",
    )
    cols = design_matrix.columns[:3]
    X = design_matrix[cols].to_numpy()

    np.savetxt(args.out, X, fmt="%.10f", delimiter="\t")
    with open(str(args.out) + ".cols.txt", "w") as f:
        for col in cols:
            f.write(col + "\n")


if __name__ == "__main__":
    main()
