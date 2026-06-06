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
  - `msoa_centroids`
  - `msoa_covariates`
  - `lad_covariates`
  - `coverage_lad`
  - `coverage_msoa`
- Expect the stable schema:
  - `origin`: character
  - `destination`: character
  - `flow`: numeric, finite, non-negative
- For `lad_centroids`, expect:
  - `area`: character LAD code
  - `name`: character LAD name
  - `easting`, `northing`, `longitude`, `latitude`: finite numeric coordinates
- For `msoa_centroids`, expect:
  - `area`: character MSOA code
  - `name`: character MSOA name
  - `easting`, `northing`, `longitude`, `latitude`: finite numeric coordinates
- For `msoa_covariates` and `lad_covariates`, expect:
  - `area`: character MSOA or LAD/LTLA code
  - `name`: character area name
  - `year`: integer Census year
  - `per_ukborn`, `per_age_20.29`, `per_age_70plus`, `per_level4`,
    `per_hh_no_centralheat`, `per_NS_SeC_L13_routine`, `rural_pct`: finite
    numeric percentages
- For `coverage_msoa` and `coverage_lad`, expect:
  - `date`: integer reference year
  - `name`: character area name
  - `code`: character MSOA or LAD/LTLA code
  - `population`: integer benchmark population count
  - `user_count`: numeric aggregate active-user count
- Continue to keep modelling, adjustment, validation, and example-data loading
  logic in `debiasR`.
- Use `lad_centroids` to compute selected-area LAD distances in `debiasR`
  rather than packaging a full LAD OD distance matrix.
- Use `msoa_centroids` to compute selected-area MSOA distances in `debiasR`
  rather than packaging a full MSOA OD distance matrix.

The current `debiasR::debiasR_example_data()` loader already works with the
installed data objects and falls back to installed `inst/extdata` CSV files if
needed.
