# Build empirical data objects for debiasRdata.
#
# This script is intentionally not run during R CMD check. It locates or
# downloads source data, normalizes to the debiasRdata schemas, validates the
# results, writes package data objects, installs normalized CSV.gz files under
# inst/extdata, and records metadata.

repo_root <- normalizePath(file.path(getwd()), mustWork = TRUE)
if (!file.exists(file.path(repo_root, "DESCRIPTION"))) {
  stop("Run this script from the debiasRdata repository root.")
}

dir.create(file.path(repo_root, "data"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(repo_root, "inst", "extdata"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(repo_root, "inst", "metadata"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(repo_root, "data-raw", "source"), recursive = TRUE, showWarnings = FALSE)

zenodo_record_url <- "https://zenodo.org/records/13327082"
zenodo_doi <- "10.5281/zenodo.13327082"
zenodo_download_url <- paste0(
  "https://zenodo.org/records/13327082/files/",
  "msoa_OD_travel2work.csv.gz?download=1"
)

nomis_source_url <- "https://www.nomisweb.co.uk/sources/census_2021_od"
nomis_download_url <- "https://www.nomisweb.co.uk/output/census/2021/odwp01ew.zip"

find_first_existing <- function(paths) {
  paths <- normalizePath(paths, mustWork = FALSE)
  existing <- paths[file.exists(paths)]
  if (length(existing) == 0L) {
    return(NULL)
  }
  existing[[1]]
}

mpd_source_path <- find_first_existing(c(
  file.path(repo_root, "data-raw", "source", "msoa_OD_travel2work.csv.gz"),
  file.path(repo_root, "..", "..", "data", "13327082", "msoa_OD_travel2work.csv.gz")
))

if (is.null(mpd_source_path)) {
  mpd_source_path <- file.path(repo_root, "data-raw", "source", "msoa_OD_travel2work.csv.gz")
  utils::download.file(zenodo_download_url, mpd_source_path, mode = "wb", quiet = FALSE)
}

census_zip_path <- find_first_existing(c(
  file.path(repo_root, "data-raw", "source", "odwp01ew.zip")
))

if (is.null(census_zip_path)) {
  census_zip_path <- file.path(repo_root, "data-raw", "source", "odwp01ew.zip")
  utils::download.file(nomis_download_url, census_zip_path, mode = "wb", quiet = FALSE)
}

normalize_od <- function(df, origin_col, destination_col, flow_col) {
  out <- data.frame(
    origin = as.character(df[[origin_col]]),
    destination = as.character(df[[destination_col]]),
    flow = suppressWarnings(as.numeric(df[[flow_col]])),
    stringsAsFactors = FALSE
  )

  out <- out[!is.na(out$origin) & !is.na(out$destination), , drop = FALSE]
  out <- out[is.finite(out$flow) & out$flow >= 0, , drop = FALSE]
  out <- out[grepl("^[EW][0-9]{8}$", out$origin) &
    grepl("^[EW][0-9]{8}$", out$destination), , drop = FALSE]

  out <- stats::aggregate(flow ~ origin + destination, out, sum)
  out <- out[out$flow > 0, , drop = FALSE]
  out <- out[order(out$origin, out$destination), , drop = FALSE]
  row.names(out) <- NULL
  out
}

validate_od <- function(df, name) {
  required <- c("origin", "destination", "flow")
  if (!identical(names(df), required)) {
    stop(name, " must have columns: ", paste(required, collapse = ", "))
  }
  if (!is.character(df$origin)) {
    stop(name, "$origin must be character.")
  }
  if (!is.character(df$destination)) {
    stop(name, "$destination must be character.")
  }
  if (!is.numeric(df$flow)) {
    stop(name, "$flow must be numeric.")
  }
  if (anyNA(df$origin) || anyNA(df$destination)) {
    stop(name, " must not contain missing OD identifiers.")
  }
  if (any(!is.finite(df$flow) | df$flow < 0)) {
    stop(name, " must contain finite non-negative flows.")
  }
  if (anyDuplicated(df[c("origin", "destination")]) > 0L) {
    stop(name, " must not contain duplicate OD pairs.")
  }
  invisible(TRUE)
}

write_csv_gz <- function(df, path) {
  connection <- gzfile(path, open = "wt")
  on.exit(close(connection), add = TRUE)
  utils::write.csv(df, connection, row.names = FALSE, quote = TRUE)
}

file_sha256 <- function(path) {
  if (!requireNamespace("openssl", quietly = TRUE)) {
    stop("The openssl package is required to compute SHA-256 checksums.")
  }
  connection <- file(path, open = "rb")
  on.exit(close(connection), add = TRUE)
  unclass(as.character(openssl::sha256(connection)))
}

file_size <- function(path) {
  unname(file.info(path)$size)
}

column_types <- function(df) {
  vapply(df, function(x) class(x)[[1]], character(1))
}

mpd_raw <- utils::read.csv(
  mpd_source_path,
  check.names = FALSE,
  stringsAsFactors = FALSE
)
msoa_OD_travel2work <- normalize_od(
  mpd_raw,
  origin_col = "MSOA21CD_home",
  destination_col = "MSOA21CD_work",
  flow_col = "count"
)
validate_od(msoa_OD_travel2work, "msoa_OD_travel2work")

census_raw <- utils::read.csv(
  unz(census_zip_path, "ODWP01EW_MSOA.csv"),
  check.names = FALSE,
  stringsAsFactors = FALSE,
  colClasses = c(
    "character",
    "NULL",
    "character",
    "NULL",
    "integer",
    "NULL",
    "numeric"
  )
)
census_raw <- census_raw[
  census_raw[["Place of work indicator (4 categories) code"]] == 3L &
    !is.na(census_raw[["Place of work indicator (4 categories) code"]]),
  ,
  drop = FALSE
]
census_msoa_OD_travel2work <- normalize_od(
  census_raw,
  origin_col = "Middle layer Super Output Areas code",
  destination_col = "MSOA of workplace code",
  flow_col = "Count"
)
validate_od(census_msoa_OD_travel2work, "census_msoa_OD_travel2work")

save(
  msoa_OD_travel2work,
  file = file.path(repo_root, "data", "msoa_OD_travel2work.rda"),
  compress = "xz"
)
save(
  census_msoa_OD_travel2work,
  file = file.path(repo_root, "data", "census_msoa_OD_travel2work.rda"),
  compress = "xz"
)

mpd_extdata_path <- file.path(repo_root, "inst", "extdata", "msoa_OD_travel2work.csv.gz")
census_extdata_path <- file.path(repo_root, "inst", "extdata", "census_msoa_OD_travel2work.csv.gz")
write_csv_gz(msoa_OD_travel2work, mpd_extdata_path)
write_csv_gz(census_msoa_OD_travel2work, census_extdata_path)

metadata <- list(
  package = "debiasRdata",
  build_date = as.character(Sys.Date()),
  built_with = R.version.string,
  datasets = list(
    msoa_OD_travel2work = list(
      title = "Mobile-phone-derived MSOA travel-to-work OD flows",
      object_name = "msoa_OD_travel2work",
      source_record_url = zenodo_record_url,
      source_download_url = zenodo_download_url,
      source_doi = zenodo_doi,
      source_file_name = "msoa_OD_travel2work.csv.gz",
      source_file_size_bytes = file_size(mpd_source_path),
      source_sha256 = file_sha256(mpd_source_path),
      source_license = "CC BY 4.0",
      source_license_url = "https://creativecommons.org/licenses/by/4.0/",
      packaged_csv_file = "inst/extdata/msoa_OD_travel2work.csv.gz",
      packaged_csv_size_bytes = file_size(mpd_extdata_path),
      packaged_csv_sha256 = file_sha256(mpd_extdata_path),
      packaged_rda_file = "data/msoa_OD_travel2work.rda",
      packaged_rda_size_bytes = file_size(file.path(repo_root, "data", "msoa_OD_travel2work.rda")),
      packaged_rda_sha256 = file_sha256(file.path(repo_root, "data", "msoa_OD_travel2work.rda")),
      row_count = nrow(msoa_OD_travel2work),
      columns = as.list(column_types(msoa_OD_travel2work)),
      transformations = c(
        "Renamed MSOA21CD_home to origin.",
        "Renamed MSOA21CD_work to destination.",
        "Renamed count to flow and coerced to numeric.",
        "Removed county columns.",
        "Kept only valid England/Wales MSOA origin and destination codes.",
        "Removed missing OD identifiers and non-finite or negative flows.",
        "Aggregated duplicate origin-destination pairs by summed flow."
      )
    ),
    census_msoa_OD_travel2work = list(
      title = "Census 2021 benchmark MSOA travel-to-work OD flows",
      object_name = "census_msoa_OD_travel2work",
      source_institution = "Office for National Statistics via Nomis",
      source_table = "ODWP01EW",
      source_record_url = nomis_source_url,
      source_download_url = nomis_download_url,
      source_file_name = "ODWP01EW_MSOA.csv inside odwp01ew.zip",
      source_zip_size_bytes = file_size(census_zip_path),
      source_zip_sha256 = file_sha256(census_zip_path),
      source_license = "Open Government Licence v3.0",
      source_license_url = "https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/",
      packaged_csv_file = "inst/extdata/census_msoa_OD_travel2work.csv.gz",
      packaged_csv_size_bytes = file_size(census_extdata_path),
      packaged_csv_sha256 = file_sha256(census_extdata_path),
      packaged_rda_file = "data/census_msoa_OD_travel2work.rda",
      packaged_rda_size_bytes = file_size(file.path(repo_root, "data", "census_msoa_OD_travel2work.rda")),
      packaged_rda_sha256 = file_sha256(file.path(repo_root, "data", "census_msoa_OD_travel2work.rda")),
      row_count = nrow(census_msoa_OD_travel2work),
      columns = as.list(column_types(census_msoa_OD_travel2work)),
      transformations = c(
        "Read ODWP01EW_MSOA.csv from the official Nomis ODWP01EW zip.",
        "Filtered to Place of work indicator (4 categories) code == 3.",
        "Renamed Middle layer Super Output Areas code to origin.",
        "Renamed MSOA of workplace code to destination.",
        "Renamed Count to flow and coerced to numeric.",
        "Kept only valid England/Wales MSOA origin and destination codes.",
        "Removed missing OD identifiers and non-finite or negative flows.",
        "Aggregated duplicate origin-destination pairs by summed flow."
      )
    )
  ),
  planned_assets = list(
    msoa_OD_distance = list(
      status = "planned",
      included = FALSE,
      reason = "No real MSOA OD distance table was found locally; no synthetic table was created.",
      required_schema = list(
        origin = "character",
        destination = "character",
        distance_km = "numeric, non-negative"
      )
    )
  )
)

if (!requireNamespace("jsonlite", quietly = TRUE)) {
  stop("The jsonlite package is required to write metadata.")
}

jsonlite::write_json(
  metadata,
  file.path(repo_root, "inst", "metadata", "source-metadata.json"),
  pretty = TRUE,
  auto_unbox = TRUE
)

message("Built debiasRdata data objects and metadata.")
