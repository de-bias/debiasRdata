#' Mobile-phone-derived MSOA travel-to-work OD flows
#'
#' Observed mobile-phone-derived travel-to-work origin-destination flows between
#' Middle Layer Super Output Areas (MSOAs).
#'
#' @format A data frame with 323,614 rows and 3 variables:
#' \describe{
#'   \item{origin}{Character. Origin MSOA code.}
#'   \item{destination}{Character. Destination MSOA code.}
#'   \item{flow}{Numeric. Non-negative observed flow count.}
#' }
#'
#' @source Zenodo record
#'   \doi{10.5281/zenodo.13327082}, file `msoa_OD_travel2work.csv.gz`.
#'   The source record is licensed under CC BY 4.0.
#'
#' @details The packaged table renames `MSOA21CD_home` to `origin`,
#'   `MSOA21CD_work` to `destination`, renames `count` to `flow`, removes county
#'   columns, coerces identifiers to character and flow to numeric, validates
#'   non-missing MSOA identifiers and non-negative flows, and aggregates any
#'   duplicate OD pairs.
#'
#' @seealso [census_msoa_OD_travel2work]
"msoa_OD_travel2work"

#' Census 2021 benchmark MSOA travel-to-work OD flows
#'
#' Census 2021 workplace-flow benchmark origin-destination flows between Middle
#' Layer Super Output Areas (MSOAs).
#'
#' @format A data frame with 1,821,636 rows and 3 variables:
#' \describe{
#'   \item{origin}{Character. Origin MSOA code.}
#'   \item{destination}{Character. Destination MSOA code.}
#'   \item{flow}{Numeric. Non-negative Census benchmark flow count.}
#' }
#'
#' @source Office for National Statistics Census 2021 origin-destination table
#'   `ODWP01EW`, accessed via Nomis. The source table is available under the
#'   Open Government Licence v3.0.
#'
#' @details The packaged table uses `ODWP01EW_MSOA.csv`, filters to
#'   `Place of work indicator (4 categories) code == 3` (working in the UK but
#'   not working at or from home), keeps rows where both origin and workplace are
#'   MSOA codes, renames the identifiers to `origin` and `destination`, renames
#'   `Count` to `flow`, validates non-missing identifiers and non-negative flows,
#'   and aggregates any duplicate OD pairs.
#'
#' @seealso [msoa_OD_travel2work]
"census_msoa_OD_travel2work"

#' Mobile-phone-derived LAD travel-to-work OD flows
#'
#' Observed mobile-phone-derived travel-to-work origin-destination flows between
#' Local Authority Districts (LADs).
#'
#' @format A data frame with 42,455 rows and 3 variables:
#' \describe{
#'   \item{origin}{Character. Origin LAD22CD code.}
#'   \item{destination}{Character. Destination LAD22CD code.}
#'   \item{flow}{Numeric. Non-negative observed flow count.}
#' }
#'
#' @source Zenodo record \doi{10.5281/zenodo.13327082}, file
#'   `msoa_OD_travel2work.csv.gz`, aggregated from MSOA to LAD using the Office
#'   for National Statistics `OA_to_LSOA_to_MSOA_to_LAD_Dec_2021_EW_V3.csv`
#'   lookup.
#'
#' @details The packaged table maps `MSOA21CD_home` and `MSOA21CD_work` to
#'   `LAD22CD`, then aggregates `count` to `flow` by LAD origin-destination
#'   pair. Rows with missing LAD mappings, missing identifiers, or negative
#'   flows are not allowed.
#'
#' @seealso [census_lad_OD_travel2work]
"lad_OD_travel2work"

#' Census 2021 benchmark LAD travel-to-work OD flows
#'
#' Census 2021 workplace-flow benchmark origin-destination flows between Lower
#' Tier Local Authorities (LTLAs). These codes are comparable LAD-style
#' authority codes but are sourced directly from the Census OD LTLA table rather
#' than produced with the LAD22 lookup used for [lad_OD_travel2work].
#'
#' @format A data frame with 69,983 rows and 3 variables:
#' \describe{
#'   \item{origin}{Character. Origin LTLA code.}
#'   \item{destination}{Character. Destination LTLA workplace code.}
#'   \item{flow}{Numeric. Non-negative Census benchmark flow count.}
#' }
#'
#' @source Office for National Statistics Census 2021 origin-destination table
#'   `ODWP01EW`, `ODWP01EW_LTLA.csv`, accessed via Nomis. The source table is
#'   available under the Open Government Licence v3.0.
#'
#' @details The packaged table filters to `Place of work indicator
#'   (4 categories) code == 3` (working in the UK but not working at or from
#'   home), keeps rows where both origin and workplace are local authority codes,
#'   renames the identifiers to `origin` and `destination`, renames `Count` to
#'   `flow`, validates non-missing identifiers and non-negative flows, and
#'   aggregates any duplicate OD pairs.
#'
#' @seealso [lad_OD_travel2work]
"census_lad_OD_travel2work"

#' LAD centroid coordinates
#'
#' Centroid coordinates for Local Authority Districts (LADs), used by
#' `debiasR` to compute selected-area empirical distance tables without
#' packaging a full origin-destination distance matrix.
#'
#' @format A data frame with 363 rows and 6 variables:
#' \describe{
#'   \item{area}{Character. LAD21CD area code. These code strings match the
#'     LAD/LTLA OD identifiers used by the packaged LAD flow assets.}
#'   \item{name}{Character. LAD name.}
#'   \item{easting}{Numeric. British National Grid easting.}
#'   \item{northing}{Numeric. British National Grid northing.}
#'   \item{longitude}{Numeric. Longitude in decimal degrees.}
#'   \item{latitude}{Numeric. Latitude in decimal degrees.}
#' }
#'
#' @source Office for National Statistics Local Authority Districts December
#'   2021 GB boundary file `LAD_Dec_2021_GB_BFC_2022.gpkg`, available under the
#'   Open Government Licence v3.0.
#'
#' @details The packaged table keeps the ONS published representative
#'   coordinate columns and renames them to a compact schema. Although the
#'   source column is named `LAD21CD`, the codes cover and match the LAD/LTLA
#'   identifiers used by `lad_OD_travel2work` and `census_lad_OD_travel2work`.
#'   It is not a full OD distance table; `debiasR` computes distances for the
#'   selected LAD areas at example-load time.
#'
#' @seealso [lad_OD_travel2work]
"lad_centroids"

#' MSOA centroid coordinates
#'
#' Centroid coordinates for Middle Layer Super Output Areas (MSOAs), used by
#' `debiasR` to compute selected-area empirical distance tables without
#' packaging a full origin-destination distance matrix.
#'
#' @format A data frame with 7,264 rows and 6 variables:
#' \describe{
#'   \item{area}{Character. MSOA21 area code.}
#'   \item{name}{Character. MSOA name.}
#'   \item{easting}{Numeric. British National Grid easting.}
#'   \item{northing}{Numeric. British National Grid northing.}
#'   \item{longitude}{Numeric. Longitude in decimal degrees.}
#'   \item{latitude}{Numeric. Latitude in decimal degrees.}
#' }
#'
#' @source Local DEBIAS geography centroid input `msoa_centroids.rds`,
#'   available under the Open Government Licence v3.0.
#'
#' @details The packaged table keeps the centroid schema used for
#'   [lad_centroids]. Area identifiers are valid England/Wales MSOA codes and
#'   cover the packaged MSOA travel-to-work OD assets. It is not a full OD
#'   distance table; `debiasR` can compute distances for selected MSOA areas at
#'   example-load time.
#'
#' @seealso [msoa_OD_travel2work], [census_msoa_OD_travel2work]
"msoa_centroids"

#' Census 2021 MSOA covariates
#'
#' Selected Census 2021 topic-summary covariates for Middle Layer Super Output
#' Areas (MSOAs), using the requested label-5 variable names from
#' `dictionary.csv`.
#'
#' @format A data frame with 7,264 rows and 10 variables:
#' \describe{
#'   \item{area}{Character. MSOA21 code.}
#'   \item{name}{Character. MSOA name.}
#'   \item{year}{Integer. Census year.}
#'   \item{per_ukborn}{Numeric. Percentage UK-born.}
#'   \item{per_age_20.29}{Numeric. Percentage aged 20-29.}
#'   \item{per_age_70plus}{Numeric. Percentage aged 70 or over.}
#'   \item{per_level4}{Numeric. Percentage with level 4 qualifications.}
#'   \item{per_hh_no_centralheat}{Numeric. Percentage of households without
#'     central heating.}
#'   \item{per_NS_SeC_L13_routine}{Numeric. Percentage in NS-SeC L13 routine
#'     occupations.}
#'   \item{rural_pct}{Numeric. Percentage rural.}
#' }
#'
#' @source Office for National Statistics Census 2021 topic-summary inputs,
#'   `combined-data-msoa.csv`, with variable names selected from
#'   `dictionary.csv`. Source data are available under the Open Government
#'   Licence v3.0.
#'
#' @details The packaged table renames `geography.code` to `area`,
#'   `geography` to `name`, and `date` to `year`. The source column
#'   `per_age_20-29` is renamed to the label-5/R-facing name
#'   `per_age_20.29`. All covariates are finite numeric percentages between
#'   0 and 100, and the areas cover the packaged MSOA OD flow assets.
#'
#' @seealso [msoa_OD_travel2work], [census_msoa_OD_travel2work]
"msoa_covariates"

#' Census 2021 LAD covariates
#'
#' Selected Census 2021 topic-summary covariates for Local Authority Districts
#' (LADs), using the requested label-5 variable names from `dictionary.csv`.
#'
#' @format A data frame with 331 rows and 10 variables:
#' \describe{
#'   \item{area}{Character. LAD/LTLA area code.}
#'   \item{name}{Character. LAD/LTLA name.}
#'   \item{year}{Integer. Census year.}
#'   \item{per_ukborn}{Numeric. Percentage UK-born.}
#'   \item{per_age_20.29}{Numeric. Percentage aged 20-29.}
#'   \item{per_age_70plus}{Numeric. Percentage aged 70 or over.}
#'   \item{per_level4}{Numeric. Percentage with level 4 qualifications.}
#'   \item{per_hh_no_centralheat}{Numeric. Percentage of households without
#'     central heating.}
#'   \item{per_NS_SeC_L13_routine}{Numeric. Percentage in NS-SeC L13 routine
#'     occupations.}
#'   \item{rural_pct}{Numeric. Percentage rural.}
#' }
#'
#' @source Office for National Statistics Census 2021 topic-summary inputs,
#'   `combined-data-lad.csv`, with variable names selected from
#'   `dictionary.csv`. Source data are available under the Open Government
#'   Licence v3.0.
#'
#' @details The packaged table renames `geography.code` to `area`,
#'   `geography` to `name`, and `date` to `year`. The source column
#'   `per_age_20-29` is renamed to the label-5/R-facing name
#'   `per_age_20.29`. All covariates are finite numeric percentages between
#'   0 and 100, and the areas cover the packaged LAD/LTLA OD flow assets.
#'
#' @seealso [lad_OD_travel2work], [census_lad_OD_travel2work]
"lad_covariates"

#' LAD mobile-phone coverage estimates
#'
#' Local Authority District (LAD) coverage estimates comparing aggregate
#' mobile-phone-derived active-user counts with benchmark population counts.
#'
#' @format A data frame with 331 rows and 5 variables:
#' \describe{
#'   \item{date}{Integer. Reference year.}
#'   \item{name}{Character. LAD/LTLA name.}
#'   \item{code}{Character. LAD/LTLA area code.}
#'   \item{population}{Integer. Benchmark population count.}
#'   \item{user_count}{Numeric. LAD/LTLA-level aggregate active-user count.}
#' }
#'
#' @source The active-user counts are derived from the same Zenodo
#'   mobile-phone-derived data release used for the packaged observed
#'   travel-to-work OD assets: <https://doi.org/10.5281/zenodo.13327082>,
#'   licensed under Creative Commons Attribution 4.0 International (CC BY 4.0).
#'   The packaged table keeps benchmark `population`, renames the LAD-level
#'   aggregate active-user count to `user_count`, sets `date` to 2021, and maps
#'   LAD/LTLA codes from [lad_covariates] by area name.
#'
#' @details This dataset is packaged as lazy data and can be loaded with
#'   `data("coverage_lad", package = "debiasRdata")`. Coverage scores and
#'   coverage bias can be calculated from `population` and `user_count` using
#'   `debiasR::measure_bias()`. The table contains LAD/LTLA-level aggregate
#'   counts only; it does not contain individual records, device identifiers,
#'   raw trajectories, or raw mobile-phone data.
#'
#' @seealso [lad_covariates]
"coverage_lad"

#' MSOA mobile-phone coverage estimates
#'
#' Middle Layer Super Output Area (MSOA) coverage estimates comparing aggregate
#' mobile-phone-derived active-user counts with benchmark population counts.
#'
#' @format A data frame with 7,264 rows and 5 variables:
#' \describe{
#'   \item{date}{Integer. Reference year.}
#'   \item{name}{Character. MSOA name.}
#'   \item{code}{Character. MSOA21 area code.}
#'   \item{population}{Integer. Benchmark population count.}
#'   \item{user_count}{Numeric. MSOA-level aggregate active-user count.}
#' }
#'
#' @source Local DEBIAS active-population-bias derived output
#'   `coverage_msoa.rda`. The active-user counts are derived from the same
#'   Zenodo mobile-phone-derived data release used for the packaged observed
#'   travel-to-work OD assets: <https://doi.org/10.5281/zenodo.13327082>,
#'   licensed under Creative Commons Attribution 4.0 International (CC BY 4.0).
#'   Benchmark population counts are ONS-derived under the Open Government
#'   Licence v3.0.
#'
#' @details This dataset is packaged as lazy data and can be loaded with
#'   `data("coverage_msoa", package = "debiasRdata")`. Coverage scores and
#'   coverage bias can be calculated from `population` and `user_count` using
#'   `debiasR::measure_bias()`. The table contains MSOA-level aggregate counts
#'   only; it does not contain individual records, device identifiers, raw
#'   trajectories, or raw mobile-phone data.
#'
#' @seealso [msoa_covariates], [coverage_lad]
"coverage_msoa"
