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
