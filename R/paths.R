#' Locate installed debiasRdata files
#'
#' Returns the path to a known file shipped under `inst/extdata`.
#' This helper never downloads data; it only locates files already installed
#' with the package.
#'
#' @param name Character scalar naming a known packaged asset. Accepted values
#'   are `"msoa_OD_travel2work"`, `"census_msoa_OD_travel2work"`,
#'   `"lad_OD_travel2work"`, `"census_lad_OD_travel2work"`, and
#'   `"lad_centroids"`, `"msoa_centroids"`, `"msoa_covariates"`,
#'   `"lad_covariates"`, `"coverage_lad"`, and `"coverage_msoa"`.
#'
#' @return A character scalar containing the installed file path.
#' @export
#'
#' @examples
#' debiasRdata_path("msoa_OD_travel2work")
debiasRdata_path <- function(name) {
  known_assets <- c(
    msoa_OD_travel2work = "msoa_OD_travel2work.csv.gz",
    census_msoa_OD_travel2work = "census_msoa_OD_travel2work.csv.gz",
    lad_OD_travel2work = "lad_OD_travel2work.csv.gz",
    census_lad_OD_travel2work = "census_lad_OD_travel2work.csv.gz",
    lad_centroids = "lad_centroids.csv.gz",
    msoa_centroids = "msoa_centroids.csv.gz",
    msoa_covariates = "msoa_covariates.csv.gz",
    lad_covariates = "lad_covariates.csv.gz",
    coverage_lad = "coverage_lad.csv.gz",
    coverage_msoa = "coverage_msoa.csv.gz"
  )

  if (!is.character(name) || length(name) != 1L || is.na(name) || !nzchar(name)) {
    stop("`name` must be a single non-empty character string.", call. = FALSE)
  }

  if (!name %in% names(known_assets)) {
    stop(
      "`name` must be one of: ",
      paste(names(known_assets), collapse = ", "),
      ".",
      call. = FALSE
    )
  }

  system.file(
    "extdata",
    known_assets[[name]],
    package = "debiasRdata",
    mustWork = TRUE
  )
}
