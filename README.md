# debiasRdata

`debiasRdata` is the optional empirical data companion package for
[`debiasR`](https://github.com/de-bias/debiasR). It keeps empirical MSOA
travel-to-work data out of the main methods package, so `debiasR` can stay
small, method-focused, and CRAN-friendly.

The package supplies documented data assets only. Bias adjustment, modelling,
validation, and example-data loading logic live in `debiasR`.

## Installation

Authorized users can install the package from GitHub:

```r
remotes::install_github("de-bias/debiasRdata")
```

## Included datasets

`msoa_OD_travel2work` contains observed mobile-phone-derived MSOA
travel-to-work OD flows from Zenodo record
<https://doi.org/10.5281/zenodo.13327082>.

`census_msoa_OD_travel2work` contains the matching Census 2021 `ODWP01EW` MSOA
workplace-flow benchmark from the Office for National Statistics via Nomis.

Both datasets use the same normalized schema:

| Column | Type | Meaning |
| --- | --- | --- |
| `origin` | character | Origin MSOA code |
| `destination` | character | Destination MSOA code |
| `flow` | numeric | Non-negative OD flow |

## Usage

```r
library(debiasRdata)

head(msoa_OD_travel2work)
head(census_msoa_OD_travel2work)
```

`debiasR` consumes these objects conditionally:

```r
library(debiasR)

ex <- debiasR_example_data(n_areas = 25)
names(ex)
```

Compressed normalized CSV files are also installed under `inst/extdata` and can
be located with:

```r
debiasRdata_path("msoa_OD_travel2work")
debiasRdata_path("census_msoa_OD_travel2work")
```

The helper only locates installed files. It does not download data during
package use.

## Sources and licenses

The mobile-phone-derived table is derived from:

- Title: Anonymised human location data for urban mobility research
- DOI: <https://doi.org/10.5281/zenodo.13327082>
- Source file: `msoa_OD_travel2work.csv.gz`
- License: Creative Commons Attribution 4.0 International (CC BY 4.0),
  <https://creativecommons.org/licenses/by/4.0/>
- Packaged modifications: columns were normalized to `origin`, `destination`,
  and `flow`; county columns were removed; OD pairs were validated and
  aggregated where needed.

The Census benchmark is derived from:

- Table: Census 2021 `ODWP01EW`, MSOA workplace-flow origin-destination table
- Source institution: Office for National Statistics, accessed via Nomis
- License: Open Government Licence v3.0,
  <https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/>
- Packaged modifications: rows were filtered to people working in the UK but
  not working at or from home; non-MSOA destination codes were removed; columns
  were normalized to `origin`, `destination`, and `flow`.

Build metadata, checksums, row counts, and transformation notes are recorded in
`inst/metadata/source-metadata.json`.

## Planned data

`msoa_OD_distance` is planned for future empirical Bayesian examples. No real
MSOA OD distance table was found during this setup, and no synthetic distance
table has been created. Empirical Bayesian rendering in `debiasR` remains gated
until a real distance input is available.
