# debiasR integration note

`debiasRdata` is designed as an optional companion package for `debiasR`.

Recommended `debiasR` contract:

- List `debiasRdata` in `Suggests`, not `Imports`.
- Use `requireNamespace("debiasRdata", quietly = TRUE)` before empirical
  examples, vignettes, and tests that require these data.
- Load package data objects by name:
  - `msoa_OD_travel2work`
  - `census_msoa_OD_travel2work`
  - `lad_OD_travel2work`
  - `census_lad_OD_travel2work`
- Expect the stable schema:
  - `origin`: character
  - `destination`: character
  - `flow`: numeric, finite, non-negative
- Continue to keep modelling, adjustment, validation, and example-data loading
  logic in `debiasR`.
- Continue to gate final empirical Bayesian rendering until a real
  `msoa_OD_distance` object or file is added to `debiasRdata`.

The current `debiasR::debiasR_example_data()` loader already works with the
installed data objects and falls back to installed `inst/extdata` CSV files if
needed.
