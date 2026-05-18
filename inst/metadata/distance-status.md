# msoa_OD_distance status

`msoa_OD_distance` is planned but is not currently included in `debiasRdata`.

During the package setup, no real MSOA origin-destination distance table was
found in the existing `debiasR` repository or local project data folders. No
synthetic or placeholder distance table has been created.

`debiasR` empirical Bayesian rendering should remain gated until a real table
with this schema is available:

- `origin`: character
- `destination`: character
- `distance_km`: numeric, non-negative
