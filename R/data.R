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
