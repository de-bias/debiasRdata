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
  - `lad_centroids`
- Expect the stable schema:
  - `origin`: character
  - `destination`: character
  - `flow`: numeric, finite, non-negative
- For `lad_centroids`, expect:
  - `area`: character LAD code
  - `name`: character LAD name
  - `easting`, `northing`, `longitude`, `latitude`: finite numeric coordinates
- Continue to keep modelling, adjustment, validation, and example-data loading
  logic in `debiasR`.
- Use `lad_centroids` to compute selected-area LAD distances in `debiasR`
  rather than packaging a full LAD OD distance matrix.

The current `debiasR::debiasR_example_data()` loader already works with the
installed data objects and falls back to installed `inst/extdata` CSV files if
needed.
