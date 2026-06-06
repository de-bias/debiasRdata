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
census_topic_summary_url <- "https://www.ons.gov.uk/census/aboutcensus/censusproducts/topicsummaries"
local_census_root <- "/Volumes/DEBIAS/data/inputs/census/odwp01ew"
local_lookup_root <- "/Volumes/DEBIAS/data/inputs/geographies/lookup21ew"
local_boundary_root <- "/Volumes/DEBIAS/data/inputs/geographies/boundaries"
local_centroid_root <- "/Volumes/DEBIAS/data/inputs/geographies/centroids"
local_covariate_roots <- c(
  "/Volumes/rdm04/DEBIAS/data/inputs/census/census2021-ts",
  "/Volumes/DEBIAS/data/inputs/census/census2021-ts"
)
oa_msoa_lad_lookup_url <- paste0(
  "https://open-geography-portalx-ons.hub.arcgis.com/api/download/v1/items/",
  "b9ca90c10aaa4b8d9791e9859a38ca67/csv?layers=0"
)
oa_msoa_lad_lookup_record_url <- paste0(
  "https://www.data.gov.uk/dataset/",
  "output-area-2021-to-lsoa-to-msoa-to-lad-december-2021-exact-fit-lookup-in-ew-v3"
)
lad_boundary_record_url <- paste0(
  "https://www.data.gov.uk/dataset/",
  "local-authority-districts-december-2021-gb-bfc"
)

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

census_msoa_source_path <- find_first_existing(c(
  file.path(local_census_root, "ODWP01EW_MSOA.csv"),
  file.path(repo_root, "data-raw", "source", "ODWP01EW_MSOA.csv")
))

census_lad_source_path <- find_first_existing(c(
  file.path(local_census_root, "ODWP01EW_LTLA.csv"),
  file.path(repo_root, "data-raw", "source", "ODWP01EW_LTLA.csv")
))

census_zip_path <- NULL
if (is.null(census_msoa_source_path) || is.null(census_lad_source_path)) {
  census_zip_path <- find_first_existing(c(
    file.path(repo_root, "data-raw", "source", "odwp01ew.zip")
  ))

  if (is.null(census_zip_path)) {
    census_zip_path <- file.path(repo_root, "data-raw", "source", "odwp01ew.zip")
    utils::download.file(nomis_download_url, census_zip_path, mode = "wb", quiet = FALSE)
  }
}

lookup_path <- find_first_existing(c(
  file.path(local_lookup_root, "OA_to_LSOA_to_MSOA_to_LAD_Dec_2021_EW_V3.csv"),
  file.path(repo_root, "data-raw", "source", "OA_to_LSOA_to_MSOA_to_LAD_Dec_2021_EW_V3.csv")
))

if (is.null(lookup_path)) {
  lookup_path <- file.path(
    repo_root,
    "data-raw",
    "source",
    "OA_to_LSOA_to_MSOA_to_LAD_Dec_2021_EW_V3.csv"
  )
  utils::download.file(oa_msoa_lad_lookup_url, lookup_path, mode = "wb", quiet = FALSE)
}

lad_boundary_path <- find_first_existing(c(
  file.path(local_boundary_root, "LAD_Dec_2021_GB_BFC_2022.gpkg"),
  file.path(repo_root, "data-raw", "source", "LAD_Dec_2021_GB_BFC_2022.gpkg")
))

covariate_root <- find_first_existing(c(
  local_covariate_roots,
  file.path(repo_root, "data-raw", "source", "census2021-ts")
))
if (is.null(covariate_root)) {
  stop(
    "Covariate build requires dictionary.csv, combined-data-lad.csv, ",
    "and combined-data-msoa.csv under one of: ",
    paste(c(local_covariate_roots, file.path(repo_root, "data-raw", "source", "census2021-ts")),
      collapse = ", "
    )
  )
}
covariate_dictionary_path <- file.path(covariate_root, "dictionary.csv")
lad_covariate_source_path <- file.path(covariate_root, "combined-data-lad.csv")
msoa_covariate_source_path <- file.path(covariate_root, "combined-data-msoa.csv")
missing_covariate_sources <- c(
  covariate_dictionary_path,
  lad_covariate_source_path,
  msoa_covariate_source_path
)
missing_covariate_sources <- missing_covariate_sources[!file.exists(missing_covariate_sources)]
if (length(missing_covariate_sources) > 0L) {
  stop("Missing covariate source files: ", paste(missing_covariate_sources, collapse = ", "))
}

coverage_source_path <- find_first_existing(c(
  file.path(repo_root, "data-raw", "source", "lad-derived-population-counts.csv"),
  file.path(repo_root, "..", "bias-detection", "outputs", "manuscript-data", "lad-derived-population-counts.csv")
))
if (is.null(coverage_source_path)) {
  stop(
    "Coverage build requires lad-derived-population-counts.csv under ",
    "data-raw/source or the sibling bias-detection outputs/manuscript-data directory."
  )
}

msoa_coverage_source_path <- find_first_existing(c(
  file.path(repo_root, "data-raw", "source", "coverage_msoa.rda"),
  file.path(
    "/Volumes/DEBIAS",
    "data",
    "outputs",
    "mapp2",
    "census-month",
    "populations",
    "active-population-bias",
    "coverage_msoa.rda"
  )
))
if (is.null(msoa_coverage_source_path)) {
  stop(
    "MSOA coverage build requires coverage_msoa.rda under data-raw/source ",
    "or /Volumes/DEBIAS/data/outputs/mapp2/census-month/populations/",
    "active-population-bias."
  )
}

msoa_centroids_source_path <- find_first_existing(c(
  file.path(repo_root, "data-raw", "source", "msoa_centroids.rds"),
  file.path(local_centroid_root, "msoa_centroids.rds")
))
if (is.null(msoa_centroids_source_path)) {
  stop(
    "MSOA centroid build requires msoa_centroids.rds under data-raw/source ",
    "or ",
    local_centroid_root,
    "."
  )
}

covariate_columns <- c(
  "per_ukborn",
  "per_age_20.29",
  "per_age_70plus",
  "per_level4",
  "per_hh_no_centralheat",
  "per_NS_SeC_L13_routine",
  "rural_pct"
)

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

validate_centroids <- function(df, name) {
  required <- c("area", "name", "easting", "northing", "longitude", "latitude")
  if (!identical(names(df), required)) {
    stop(name, " must have columns: ", paste(required, collapse = ", "))
  }
  if (!is.character(df$area) || !is.character(df$name)) {
    stop(name, "$area and $name must be character.")
  }
  numeric_cols <- c("easting", "northing", "longitude", "latitude")
  if (!all(vapply(df[numeric_cols], is.numeric, logical(1)))) {
    stop(name, " coordinate columns must be numeric.")
  }
  if (anyNA(df$area) || anyNA(df$name)) {
    stop(name, " must not contain missing area identifiers or names.")
  }
  if (any(!is.finite(as.matrix(df[numeric_cols])))) {
    stop(name, " coordinate columns must be finite.")
  }
  if (anyDuplicated(df$area) > 0L) {
    stop(name, " must not contain duplicate area codes.")
  }
  invisible(TRUE)
}

validate_covariates <- function(df, name, area_regex) {
  required <- c("area", "name", "year", covariate_columns)
  if (!identical(names(df), required)) {
    stop(name, " must have columns: ", paste(required, collapse = ", "))
  }
  if (!is.character(df$area) || !is.character(df$name)) {
    stop(name, "$area and $name must be character.")
  }
  if (!is.integer(df$year)) {
    stop(name, "$year must be integer.")
  }
  if (anyNA(df$area) || anyNA(df$name) || anyNA(df$year)) {
    stop(name, " must not contain missing area identifiers, names, or years.")
  }
  if (any(!grepl(area_regex, df$area))) {
    stop(name, "$area contains codes outside the expected geography format.")
  }
  if (anyDuplicated(df$area) > 0L) {
    stop(name, " must not contain duplicate area codes.")
  }
  for (column in covariate_columns) {
    if (!is.numeric(df[[column]])) {
      stop(name, "$", column, " must be numeric.")
    }
    if (any(!is.finite(df[[column]]) | df[[column]] < 0 | df[[column]] > 100)) {
      stop(name, "$", column, " must contain finite percentages between 0 and 100.")
    }
  }
  invisible(TRUE)
}

validate_coverage <- function(df, name) {
  required <- c("date", "name", "code", "population", "user_count")
  if (!identical(names(df), required)) {
    stop(name, " must have columns: ", paste(required, collapse = ", "))
  }
  if (!is.integer(df$date)) {
    stop(name, "$date must be integer.")
  }
  if (!is.character(df$name) || !is.character(df$code)) {
    stop(name, "$name and $code must be character.")
  }
  if (!is.integer(df$population)) {
    stop(name, "$population must be integer.")
  }
  if (!is.numeric(df$user_count)) {
    stop(name, "$user_count must be numeric.")
  }
  if (anyNA(df$date) || anyNA(df$name) || anyNA(df$code)) {
    stop(name, " must not contain missing dates, names, or area codes.")
  }
  if (any(!grepl("^[EW][0-9]{8}$", df$code))) {
    stop(name, "$code contains codes outside the expected LAD/LTLA format.")
  }
  if (anyDuplicated(df$code) > 0L) {
    stop(name, " must not contain duplicate area codes.")
  }
  if (any(!is.finite(df$population) | df$population < 0)) {
    stop(name, "$population must contain finite non-negative counts.")
  }
  if (any(!is.finite(df$user_count) | df$user_count < 0)) {
    stop(name, "$user_count must contain finite non-negative counts.")
  }
  invisible(TRUE)
}

build_lad_od_from_msoa <- function(df, lookup) {
  od <- data.frame(
    origin_msoa = as.character(df[["MSOA21CD_home"]]),
    destination_msoa = as.character(df[["MSOA21CD_work"]]),
    flow = suppressWarnings(as.numeric(df[["count"]])),
    stringsAsFactors = FALSE
  )
  od <- od[!is.na(od$origin_msoa) & !is.na(od$destination_msoa), , drop = FALSE]
  od <- od[is.finite(od$flow) & od$flow >= 0, , drop = FALSE]

  origin_lookup <- lookup
  names(origin_lookup) <- c("origin_msoa", "origin")
  destination_lookup <- lookup
  names(destination_lookup) <- c("destination_msoa", "destination")

  n_before <- nrow(od)
  od <- merge(od, origin_lookup, by = "origin_msoa", all.x = TRUE, sort = FALSE)
  od <- merge(od, destination_lookup, by = "destination_msoa", all.x = TRUE, sort = FALSE)
  if (nrow(od) != n_before || anyNA(od$origin) || anyNA(od$destination)) {
    stop("All MPD MSOA OD pairs must map to LAD22CD origin and destination codes.")
  }

  out <- stats::aggregate(flow ~ origin + destination, od, sum)
  out <- out[out$flow > 0, , drop = FALSE]
  out <- out[order(out$origin, out$destination), , drop = FALSE]
  row.names(out) <- NULL
  out
}

build_lad_centroids <- function(path) {
  if (is.null(path)) {
    stop(
      "LAD centroid build requires LAD_Dec_2021_GB_BFC_2022.gpkg under ",
      local_boundary_root,
      " or data-raw/source."
    )
  }
  if (!requireNamespace("sf", quietly = TRUE)) {
    stop("The sf package is required to build lad_centroids.")
  }

  raw <- sf::st_read(path, layer = "LAD_DEC_2021_GB_BFC", quiet = TRUE)
  raw <- sf::st_drop_geometry(raw)

  out <- data.frame(
    area = as.character(raw[["LAD21CD"]]),
    name = as.character(raw[["LAD21NM"]]),
    easting = suppressWarnings(as.numeric(raw[["BNG_E"]])),
    northing = suppressWarnings(as.numeric(raw[["BNG_N"]])),
    longitude = suppressWarnings(as.numeric(raw[["LONG"]])),
    latitude = suppressWarnings(as.numeric(raw[["LAT"]])),
    stringsAsFactors = FALSE
  )
  out <- out[grepl("^[A-Z][0-9]{8}$", out$area), , drop = FALSE]
  out <- out[order(out$area), , drop = FALSE]
  row.names(out) <- NULL
  out
}

build_msoa_centroids <- function(path) {
  raw <- readRDS(path)
  required <- c("area", "name", "easting", "northing", "longitude", "latitude")
  missing_raw <- setdiff(required, names(raw))
  if (length(missing_raw) > 0L) {
    stop("Missing MSOA centroid source columns: ", paste(missing_raw, collapse = ", "))
  }

  out <- data.frame(
    area = as.character(raw$area),
    name = as.character(raw$name),
    easting = suppressWarnings(as.numeric(raw$easting)),
    northing = suppressWarnings(as.numeric(raw$northing)),
    longitude = suppressWarnings(as.numeric(raw$longitude)),
    latitude = suppressWarnings(as.numeric(raw$latitude)),
    stringsAsFactors = FALSE
  )
  out <- out[grepl("^[EW][0-9]{8}$", out$area), , drop = FALSE]
  out <- out[order(out$area), , drop = FALSE]
  row.names(out) <- NULL
  out
}

read_covariate_dictionary <- function(path) {
  dictionary <- utils::read.csv(
    path,
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
  dictionary[] <- lapply(dictionary, function(x) {
    if (is.character(x)) {
      trimws(x)
    } else {
      x
    }
  })
  dictionary
}

resolve_covariate_sources <- function(dictionary, raw_names) {
  source_columns <- character(length(covariate_columns))
  names(source_columns) <- covariate_columns

  for (column in covariate_columns) {
    row <- dictionary[trimws(dictionary[["var_label5"]]) == column, , drop = FALSE]
    if (nrow(row) != 1L) {
      stop("Expected one dictionary row with var_label5 == ", column, ".")
    }

    candidates <- unique(trimws(unlist(
      row[paste0("var_label", 0:5)],
      use.names = FALSE
    )))
    candidates <- candidates[nzchar(candidates)]
    match <- candidates[candidates %in% raw_names]
    if (length(match) == 0L) {
      stop("Could not resolve source column for covariate ", column, ".")
    }
    source_columns[[column]] <- match[[1]]
  }

  source_columns
}

build_covariates <- function(path, source_columns) {
  raw <- utils::read.csv(
    path,
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
  required_raw <- c("date", "geography", "geography.code", unname(source_columns))
  missing_raw <- setdiff(required_raw, names(raw))
  if (length(missing_raw) > 0L) {
    stop("Missing covariate source columns: ", paste(missing_raw, collapse = ", "))
  }

  out <- data.frame(
    area = as.character(raw[["geography.code"]]),
    name = as.character(raw[["geography"]]),
    year = as.integer(raw[["date"]]),
    stringsAsFactors = FALSE
  )
  for (column in covariate_columns) {
    out[[column]] <- suppressWarnings(as.numeric(raw[[source_columns[[column]]]]))
  }
  out <- out[order(out$area), , drop = FALSE]
  row.names(out) <- NULL
  out
}

build_coverage_lad <- function(path, lad_covariates) {
  raw <- utils::read.csv(
    path,
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
  required_raw <- c("name", "population", "multiapp2_population")
  missing_raw <- setdiff(required_raw, names(raw))
  if (length(missing_raw) > 0L) {
    stop("Missing coverage source columns: ", paste(missing_raw, collapse = ", "))
  }
  if (anyDuplicated(raw$name) > 0L) {
    stop("Coverage source must not contain duplicate LAD/LTLA names.")
  }
  if (anyDuplicated(lad_covariates$name) > 0L) {
    stop("lad_covariates names must be unique to map coverage_lad area codes.")
  }

  code <- lad_covariates$area[match(raw$name, lad_covariates$name)]
  if (anyNA(code)) {
    missing_names <- raw$name[is.na(code)]
    stop(
      "coverage_lad source names missing from lad_covariates: ",
      paste(missing_names, collapse = ", ")
    )
  }

  out <- data.frame(
    date = rep(2021L, nrow(raw)),
    name = as.character(raw$name),
    code = as.character(code),
    population = as.integer(raw$population),
    user_count = suppressWarnings(as.numeric(raw$multiapp2_population)),
    stringsAsFactors = FALSE
  )
  out <- out[order(out$code), , drop = FALSE]
  row.names(out) <- NULL
  out
}

build_coverage_msoa <- function(path) {
  env <- new.env(parent = emptyenv())
  load(path, envir = env)
  if (!exists("coverage_msoa", envir = env, inherits = FALSE)) {
    stop("MSOA coverage source must contain an object named coverage_msoa.")
  }

  raw <- get("coverage_msoa", envir = env, inherits = FALSE)
  required_raw <- c("date", "MSOA21CD", "name", "population", "user_count")
  missing_raw <- setdiff(required_raw, names(raw))
  if (length(missing_raw) > 0L) {
    stop("Missing MSOA coverage source columns: ", paste(missing_raw, collapse = ", "))
  }

  out <- data.frame(
    date = as.integer(raw$date),
    name = as.character(raw$name),
    code = as.character(raw$MSOA21CD),
    population = as.integer(raw$population),
    user_count = suppressWarnings(as.numeric(raw$user_count)),
    stringsAsFactors = FALSE
  )
  out <- out[!is.na(out$code) & grepl("^[EW][0-9]{8}$", out$code), , drop = FALSE]
  out <- out[order(out$code), , drop = FALSE]
  row.names(out) <- NULL
  out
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

read_csv_or_zip_member <- function(path, zip_path, member, col_classes) {
  connection <- if (!is.null(path)) {
    path
  } else {
    unz(zip_path, member)
  }
  utils::read.csv(
    connection,
    check.names = FALSE,
    stringsAsFactors = FALSE,
    colClasses = col_classes
  )
}

source_file_metadata <- function(path, zip_path, zip_member) {
  if (!is.null(path)) {
    return(list(
      source_file_name = basename(path),
      source_file_size_bytes = file_size(path),
      source_sha256 = file_sha256(path),
      source_access_note = paste(
        "Build used a local copy when present; official source is recorded in",
        "source_download_url."
      )
    ))
  }

  list(
    source_file_name = zip_member,
    source_zip_file_name = basename(zip_path),
    source_zip_size_bytes = file_size(zip_path),
    source_zip_sha256 = file_sha256(zip_path)
  )
}

packaged_metadata <- function(object_name, df, csv_path) {
  rda_path <- file.path(repo_root, "data", paste0(object_name, ".rda"))
  list(
    packaged_csv_file = file.path("inst", "extdata", basename(csv_path)),
    packaged_csv_size_bytes = file_size(csv_path),
    packaged_csv_sha256 = file_sha256(csv_path),
    packaged_rda_file = file.path("data", paste0(object_name, ".rda")),
    packaged_rda_size_bytes = file_size(rda_path),
    packaged_rda_sha256 = file_sha256(rda_path),
    row_count = nrow(df),
    columns = as.list(column_types(df))
  )
}

covariate_dictionary_metadata <- function(dictionary, source_columns) {
  out <- vector("list", length(covariate_columns))
  names(out) <- covariate_columns

  for (column in covariate_columns) {
    row <- dictionary[trimws(dictionary[["var_label5"]]) == column, , drop = FALSE]
    out[[column]] <- list(
      source_column = unname(source_columns[[column]]),
      dictionary_group = row[["group"]][[1]],
      dictionary_label2 = row[["var_label2"]][[1]],
      dictionary_label5 = column
    )
  }

  out
}

mpd_raw <- utils::read.csv(
  mpd_source_path,
  check.names = FALSE,
  stringsAsFactors = FALSE
)

lookup_raw <- utils::read.csv(
  lookup_path,
  check.names = FALSE,
  stringsAsFactors = FALSE,
  colClasses = c(
    "NULL",
    "NULL",
    "NULL",
    "NULL",
    "character",
    "NULL",
    "NULL",
    "character",
    "NULL",
    "NULL",
    "NULL"
  )
)
msoa_to_lad <- unique(lookup_raw[c("MSOA21CD", "LAD22CD")])
if (anyDuplicated(msoa_to_lad$MSOA21CD) > 0L) {
  stop("Expected one LAD22CD mapping for each MSOA21CD.")
}

msoa_OD_travel2work <- normalize_od(
  mpd_raw,
  origin_col = "MSOA21CD_home",
  destination_col = "MSOA21CD_work",
  flow_col = "count"
)
validate_od(msoa_OD_travel2work, "msoa_OD_travel2work")

lad_OD_travel2work <- build_lad_od_from_msoa(mpd_raw, msoa_to_lad)
validate_od(lad_OD_travel2work, "lad_OD_travel2work")

lad_centroids <- build_lad_centroids(lad_boundary_path)
validate_centroids(lad_centroids, "lad_centroids")
lad_area_codes <- unique(c(lad_OD_travel2work$origin, lad_OD_travel2work$destination))
missing_lad_centroids <- setdiff(lad_area_codes, lad_centroids$area)
if (length(missing_lad_centroids) > 0L) {
  stop(
    "lad_centroids is missing LAD codes used by lad_OD_travel2work: ",
    paste(missing_lad_centroids, collapse = ", ")
  )
}

msoa_centroids <- build_msoa_centroids(msoa_centroids_source_path)
validate_centroids(msoa_centroids, "msoa_centroids")

census_raw <- read_csv_or_zip_member(
  path = census_msoa_source_path,
  zip_path = census_zip_path,
  member = "ODWP01EW_MSOA.csv",
  col_classes = c(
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

census_lad_raw <- read_csv_or_zip_member(
  path = census_lad_source_path,
  zip_path = census_zip_path,
  member = "ODWP01EW_LTLA.csv",
  col_classes = c(
    "character",
    "NULL",
    "character",
    "NULL",
    "integer",
    "NULL",
    "numeric"
  )
)
census_lad_raw <- census_lad_raw[
  census_lad_raw[["Place of work indicator (4 categories) code"]] == 3L &
    !is.na(census_lad_raw[["Place of work indicator (4 categories) code"]]),
  ,
  drop = FALSE
]
census_lad_OD_travel2work <- normalize_od(
  census_lad_raw,
  origin_col = "Lower tier local authorities code",
  destination_col = "LTLA of workplace code",
  flow_col = "Count"
)
validate_od(census_lad_OD_travel2work, "census_lad_OD_travel2work")

covariate_dictionary <- read_covariate_dictionary(covariate_dictionary_path)
lad_covariate_header <- names(utils::read.csv(
  lad_covariate_source_path,
  check.names = FALSE,
  stringsAsFactors = FALSE,
  nrows = 0
))
covariate_source_columns <- resolve_covariate_sources(
  covariate_dictionary,
  lad_covariate_header
)
msoa_covariates <- build_covariates(
  msoa_covariate_source_path,
  covariate_source_columns
)
validate_covariates(msoa_covariates, "msoa_covariates", "^[EW][0-9]{8}$")
lad_covariates <- build_covariates(
  lad_covariate_source_path,
  covariate_source_columns
)
validate_covariates(lad_covariates, "lad_covariates", "^[EW][0-9]{8}$")

missing_msoa_covariates <- setdiff(
  unique(c(
    msoa_OD_travel2work$origin,
    msoa_OD_travel2work$destination,
    census_msoa_OD_travel2work$origin,
    census_msoa_OD_travel2work$destination
  )),
  msoa_covariates$area
)
if (length(missing_msoa_covariates) > 0L) {
  stop(
    "msoa_covariates is missing MSOA codes used by packaged OD assets: ",
    paste(missing_msoa_covariates, collapse = ", ")
  )
}

missing_lad_covariates <- setdiff(
  unique(c(
    lad_OD_travel2work$origin,
    lad_OD_travel2work$destination,
    census_lad_OD_travel2work$origin,
    census_lad_OD_travel2work$destination
  )),
  lad_covariates$area
)
if (length(missing_lad_covariates) > 0L) {
  stop(
    "lad_covariates is missing LAD/LTLA codes used by packaged OD assets: ",
    paste(missing_lad_covariates, collapse = ", ")
  )
}

coverage_lad <- build_coverage_lad(coverage_source_path, lad_covariates)
validate_coverage(coverage_lad, "coverage_lad")

coverage_msoa <- build_coverage_msoa(msoa_coverage_source_path)
validate_coverage(coverage_msoa, "coverage_msoa")

missing_msoa_centroids <- setdiff(
  unique(c(
    msoa_OD_travel2work$origin,
    msoa_OD_travel2work$destination,
    census_msoa_OD_travel2work$origin,
    census_msoa_OD_travel2work$destination
  )),
  msoa_centroids$area
)
if (length(missing_msoa_centroids) > 0L) {
  stop(
    "msoa_centroids is missing MSOA codes used by packaged OD assets: ",
    paste(missing_msoa_centroids, collapse = ", ")
  )
}

missing_msoa_coverage <- setdiff(msoa_covariates$area, coverage_msoa$code)
extra_msoa_coverage <- setdiff(coverage_msoa$code, msoa_covariates$area)
if (length(missing_msoa_coverage) > 0L || length(extra_msoa_coverage) > 0L) {
  stop(
    "coverage_msoa codes must match msoa_covariates areas. Missing: ",
    paste(missing_msoa_coverage, collapse = ", "),
    "; extra: ",
    paste(extra_msoa_coverage, collapse = ", ")
  )
}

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
save(
  lad_OD_travel2work,
  file = file.path(repo_root, "data", "lad_OD_travel2work.rda"),
  compress = "xz"
)
save(
  census_lad_OD_travel2work,
  file = file.path(repo_root, "data", "census_lad_OD_travel2work.rda"),
  compress = "xz"
)
save(
  lad_centroids,
  file = file.path(repo_root, "data", "lad_centroids.rda"),
  compress = "xz"
)
save(
  msoa_centroids,
  file = file.path(repo_root, "data", "msoa_centroids.rda"),
  compress = "xz"
)
save(
  msoa_covariates,
  file = file.path(repo_root, "data", "msoa_covariates.rda"),
  compress = "xz"
)
save(
  lad_covariates,
  file = file.path(repo_root, "data", "lad_covariates.rda"),
  compress = "xz"
)
save(
  coverage_lad,
  file = file.path(repo_root, "data", "coverage_lad.rda"),
  compress = "xz"
)
save(
  coverage_msoa,
  file = file.path(repo_root, "data", "coverage_msoa.rda"),
  compress = "xz"
)

mpd_extdata_path <- file.path(repo_root, "inst", "extdata", "msoa_OD_travel2work.csv.gz")
census_extdata_path <- file.path(repo_root, "inst", "extdata", "census_msoa_OD_travel2work.csv.gz")
lad_mpd_extdata_path <- file.path(repo_root, "inst", "extdata", "lad_OD_travel2work.csv.gz")
lad_census_extdata_path <- file.path(repo_root, "inst", "extdata", "census_lad_OD_travel2work.csv.gz")
lad_centroids_extdata_path <- file.path(repo_root, "inst", "extdata", "lad_centroids.csv.gz")
msoa_centroids_extdata_path <- file.path(repo_root, "inst", "extdata", "msoa_centroids.csv.gz")
msoa_covariates_extdata_path <- file.path(repo_root, "inst", "extdata", "msoa_covariates.csv.gz")
lad_covariates_extdata_path <- file.path(repo_root, "inst", "extdata", "lad_covariates.csv.gz")
coverage_lad_extdata_path <- file.path(repo_root, "inst", "extdata", "coverage_lad.csv.gz")
coverage_msoa_extdata_path <- file.path(repo_root, "inst", "extdata", "coverage_msoa.csv.gz")
write_csv_gz(msoa_OD_travel2work, mpd_extdata_path)
write_csv_gz(census_msoa_OD_travel2work, census_extdata_path)
write_csv_gz(lad_OD_travel2work, lad_mpd_extdata_path)
write_csv_gz(census_lad_OD_travel2work, lad_census_extdata_path)
write_csv_gz(lad_centroids, lad_centroids_extdata_path)
write_csv_gz(msoa_centroids, msoa_centroids_extdata_path)
write_csv_gz(msoa_covariates, msoa_covariates_extdata_path)
write_csv_gz(lad_covariates, lad_covariates_extdata_path)
write_csv_gz(coverage_lad, coverage_lad_extdata_path)
write_csv_gz(coverage_msoa, coverage_msoa_extdata_path)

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
      packaged_metadata("msoa_OD_travel2work", msoa_OD_travel2work, mpd_extdata_path),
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
      source_file_metadata(census_msoa_source_path, census_zip_path, "ODWP01EW_MSOA.csv"),
      source_license = "Open Government Licence v3.0",
      source_license_url = "https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/",
      packaged_metadata("census_msoa_OD_travel2work", census_msoa_OD_travel2work, census_extdata_path),
      transformations = c(
        "Read ODWP01EW_MSOA.csv from the local Census source if present, otherwise from the official Nomis ODWP01EW zip.",
        "Filtered to Place of work indicator (4 categories) code == 3.",
        "Renamed Middle layer Super Output Areas code to origin.",
        "Renamed MSOA of workplace code to destination.",
        "Renamed Count to flow and coerced to numeric.",
        "Kept only valid England/Wales MSOA origin and destination codes.",
        "Removed missing OD identifiers and non-finite or negative flows.",
        "Aggregated duplicate origin-destination pairs by summed flow."
      )
    ),
    lad_OD_travel2work = list(
      title = "Mobile-phone-derived LAD travel-to-work OD flows",
      object_name = "lad_OD_travel2work",
      source_record_url = zenodo_record_url,
      source_download_url = zenodo_download_url,
      source_doi = zenodo_doi,
      source_file_name = "msoa_OD_travel2work.csv.gz",
      source_file_size_bytes = file_size(mpd_source_path),
      source_sha256 = file_sha256(mpd_source_path),
      source_license = "CC BY 4.0",
      source_license_url = "https://creativecommons.org/licenses/by/4.0/",
      lookup_record_url = oa_msoa_lad_lookup_record_url,
      lookup_download_url = oa_msoa_lad_lookup_url,
      lookup_file_name = basename(lookup_path),
      lookup_file_size_bytes = file_size(lookup_path),
      lookup_sha256 = file_sha256(lookup_path),
      lookup_license = "Open Government Licence v3.0",
      lookup_license_url = "https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/",
      packaged_metadata("lad_OD_travel2work", lad_OD_travel2work, lad_mpd_extdata_path),
      transformations = c(
        "Mapped MSOA21CD_home to LAD22CD origin using the ONS OA-LSOA-MSOA-LAD exact-fit lookup.",
        "Mapped MSOA21CD_work to LAD22CD destination using the same lookup.",
        "Renamed count to flow and coerced to numeric.",
        "Removed missing OD identifiers and non-finite or negative flows.",
        "Aggregated origin-destination LAD pairs by summed flow."
      )
    ),
    census_lad_OD_travel2work = list(
      title = "Census 2021 benchmark LAD/LTLA travel-to-work OD flows",
      object_name = "census_lad_OD_travel2work",
      source_institution = "Office for National Statistics via Nomis",
      source_table = "ODWP01EW",
      source_record_url = nomis_source_url,
      source_download_url = nomis_download_url,
      source_file_metadata(census_lad_source_path, census_zip_path, "ODWP01EW_LTLA.csv"),
      source_license = "Open Government Licence v3.0",
      source_license_url = "https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/",
      packaged_metadata("census_lad_OD_travel2work", census_lad_OD_travel2work, lad_census_extdata_path),
      transformations = c(
        "Read ODWP01EW_LTLA.csv from the local Census source if present, otherwise from the official Nomis ODWP01EW zip.",
        "Filtered to Place of work indicator (4 categories) code == 3.",
        "Renamed Lower tier local authorities code to origin.",
        "Renamed LTLA of workplace code to destination.",
        "Renamed Count to flow and coerced to numeric.",
        "Kept only valid England/Wales local authority origin and destination codes.",
        "Removed missing OD identifiers and non-finite or negative flows.",
        "Aggregated duplicate origin-destination pairs by summed flow."
      )
    ),
    msoa_covariates = list(
      title = "Census 2021 MSOA covariates",
      object_name = "msoa_covariates",
      source_institution = "Office for National Statistics",
      source_collection = "Census 2021 topic summaries",
      source_record_url = census_topic_summary_url,
      source_file_name = "combined-data-msoa.csv",
      source_file_size_bytes = file_size(msoa_covariate_source_path),
      source_sha256 = file_sha256(msoa_covariate_source_path),
      dictionary_file_name = "dictionary.csv",
      dictionary_file_size_bytes = file_size(covariate_dictionary_path),
      dictionary_sha256 = file_sha256(covariate_dictionary_path),
      source_license = "Open Government Licence v3.0",
      source_license_url = "https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/",
      covariates = covariate_dictionary_metadata(covariate_dictionary, covariate_source_columns),
      packaged_metadata("msoa_covariates", msoa_covariates, msoa_covariates_extdata_path),
      transformations = c(
        "Read combined-data-msoa.csv from the local Census 2021 topic-summary covariate source.",
        "Selected the requested covariates using dictionary.csv var_label5 names.",
        "Renamed geography.code to area, geography to name, and date to year.",
        "Kept per_ukborn, per_age_20.29, per_age_70plus, per_level4, per_hh_no_centralheat, per_NS_SeC_L13_routine, and rural_pct.",
        "Renamed source column per_age_20-29 to label-5/R-facing name per_age_20.29.",
        "Coerced year to integer and covariates to numeric percentages.",
        "Validated unique MSOA area codes, non-missing identifiers, finite covariates, and coverage of packaged MSOA OD areas."
      )
    ),
    lad_covariates = list(
      title = "Census 2021 LAD covariates",
      object_name = "lad_covariates",
      source_institution = "Office for National Statistics",
      source_collection = "Census 2021 topic summaries",
      source_record_url = census_topic_summary_url,
      source_file_name = "combined-data-lad.csv",
      source_file_size_bytes = file_size(lad_covariate_source_path),
      source_sha256 = file_sha256(lad_covariate_source_path),
      dictionary_file_name = "dictionary.csv",
      dictionary_file_size_bytes = file_size(covariate_dictionary_path),
      dictionary_sha256 = file_sha256(covariate_dictionary_path),
      source_license = "Open Government Licence v3.0",
      source_license_url = "https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/",
      covariates = covariate_dictionary_metadata(covariate_dictionary, covariate_source_columns),
      packaged_metadata("lad_covariates", lad_covariates, lad_covariates_extdata_path),
      transformations = c(
        "Read combined-data-lad.csv from the local Census 2021 topic-summary covariate source.",
        "Selected the requested covariates using dictionary.csv var_label5 names.",
        "Renamed geography.code to area, geography to name, and date to year.",
        "Kept per_ukborn, per_age_20.29, per_age_70plus, per_level4, per_hh_no_centralheat, per_NS_SeC_L13_routine, and rural_pct.",
        "Renamed source column per_age_20-29 to label-5/R-facing name per_age_20.29.",
        "Coerced year to integer and covariates to numeric percentages.",
        "Validated unique LAD/LTLA area codes, non-missing identifiers, finite covariates, and coverage of packaged LAD/LTLA OD areas."
      )
    ),
    coverage_lad = list(
      title = "LAD mobile-phone coverage estimates",
      object_name = "coverage_lad",
      source_institution = "Zenodo mobile-phone-derived travel-to-work data release",
      source_record_url = "https://doi.org/10.5281/zenodo.13327082",
      source_file_name = "lad-derived-population-counts.csv",
      source_file_size_bytes = file_size(coverage_source_path),
      source_sha256 = file_sha256(coverage_source_path),
      source_access_note = paste(
        "Build uses a local derived CSV from data-raw/source when present,",
        "otherwise from the sibling bias-detection outputs/manuscript-data directory."
      ),
      source_license = "Creative Commons Attribution 4.0 International (CC BY 4.0)",
      source_license_url = "https://creativecommons.org/licenses/by/4.0/",
      source_license_note = paste(
        "Active-user counts are derived from the same CC BY 4.0 Zenodo",
        "mobile-phone-derived data release used for the packaged observed",
        "travel-to-work OD assets. Benchmark population counts are ONS-derived",
        "under the Open Government Licence v3.0."
      ),
      privacy_release_note = paste(
        "The packaged table contains LAD/LTLA-level aggregate counts only.",
        "It does not contain individual records, device identifiers, raw",
        "trajectories, or raw mobile-phone data."
      ),
      benchmark_population_column = "population",
      active_user_column = "multiapp2_population",
      code_lookup_dataset = "lad_covariates",
      packaged_metadata("coverage_lad", coverage_lad, coverage_lad_extdata_path),
      transformations = c(
        "Read LAD-level aggregate active-user coverage counts derived from the Zenodo mobile-phone-derived data release.",
        "Kept name, population, and multiapp2_population.",
        "Set date to 2021.",
        "Matched LAD/LTLA area codes from lad_covariates by LAD/LTLA name.",
        "Renamed multiapp2_population to user_count.",
        "Coerced population to integer and user_count to numeric.",
        "Validated unique LAD/LTLA codes, non-missing identifiers, and finite non-negative population and user counts."
      )
    ),
    coverage_msoa = list(
      title = "MSOA mobile-phone coverage estimates",
      object_name = "coverage_msoa",
      source_institution = "DEBIAS active-population-bias derived outputs",
      source_file_name = basename(msoa_coverage_source_path),
      source_file_size_bytes = file_size(msoa_coverage_source_path),
      source_sha256 = file_sha256(msoa_coverage_source_path),
      source_access_note = paste(
        "Build uses a local derived RDA from data-raw/source when present,",
        "otherwise from /Volumes/DEBIAS/data/outputs/mapp2/census-month/",
        "populations/active-population-bias."
      ),
      source_license = "Creative Commons Attribution 4.0 International (CC BY 4.0)",
      source_license_url = "https://creativecommons.org/licenses/by/4.0/",
      source_license_note = paste(
        "Active-user counts are derived from the same CC BY 4.0 Zenodo",
        "mobile-phone-derived data release used for the packaged observed",
        "travel-to-work OD assets. Benchmark population counts are ONS-derived",
        "under the Open Government Licence v3.0."
      ),
      privacy_release_note = paste(
        "The packaged table contains MSOA-level aggregate counts only.",
        "It does not contain individual records, device identifiers, raw",
        "trajectories, or raw mobile-phone data."
      ),
      benchmark_population_column = "population",
      active_user_column = "user_count",
      packaged_metadata("coverage_msoa", coverage_msoa, coverage_msoa_extdata_path),
      transformations = c(
        "Read MSOA-level aggregate active-user coverage counts from coverage_msoa.rda.",
        "Kept date, MSOA21CD, name, population, and user_count.",
        "Renamed MSOA21CD to code.",
        "Removed rows without valid England/Wales MSOA codes.",
        "Coerced date and population to integer and user_count to numeric.",
        "Validated unique MSOA codes, non-missing identifiers, finite non-negative population and user counts, and exact code coverage against msoa_covariates."
      )
    ),
    lad_centroids = list(
      title = "LAD centroid coordinates",
      object_name = "lad_centroids",
      source_institution = "Office for National Statistics",
      source_record_url = lad_boundary_record_url,
      source_file_name = "LAD_Dec_2021_GB_BFC_2022.gpkg",
      source_file_size_bytes = file_size(lad_boundary_path),
      source_sha256 = file_sha256(lad_boundary_path),
      source_license = "Open Government Licence v3.0",
      source_license_url = "https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/",
      packaged_metadata("lad_centroids", lad_centroids, lad_centroids_extdata_path),
      transformations = c(
        "Read LAD_DEC_2021_GB_BFC from the ONS LAD December 2021 GB boundary GeoPackage.",
        "Kept LAD21CD, LAD21NM, BNG_E, BNG_N, LONG, and LAT.",
        "Renamed LAD21CD to area and LAD21NM to name.",
        "Renamed BNG_E and BNG_N to easting and northing.",
        "Renamed LONG and LAT to longitude and latitude.",
        "Validated unique area identifiers and finite coordinate values."
      )
    ),
    msoa_centroids = list(
      title = "MSOA centroid coordinates",
      object_name = "msoa_centroids",
      source_institution = "DEBIAS geography centroid inputs",
      source_file_name = basename(msoa_centroids_source_path),
      source_file_size_bytes = file_size(msoa_centroids_source_path),
      source_sha256 = file_sha256(msoa_centroids_source_path),
      source_access_note = paste(
        "Build uses a local RDS from data-raw/source when present,",
        "otherwise from /Volumes/DEBIAS/data/inputs/geographies/centroids."
      ),
      source_license = "Open Government Licence v3.0",
      source_license_url = "https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/",
      packaged_metadata("msoa_centroids", msoa_centroids, msoa_centroids_extdata_path),
      transformations = c(
        "Read msoa_centroids.rds from the local DEBIAS geography centroid input.",
        "Kept area, name, easting, northing, longitude, and latitude.",
        "Kept only valid England/Wales MSOA codes.",
        "Coerced coordinate columns to numeric.",
        "Validated unique area identifiers, finite coordinate values, and coverage of packaged MSOA OD areas."
      )
    )
  ),
  planned_assets = list(
    lad_OD_distance = list(
      status = "not packaged",
      included = FALSE,
      reason = "A full LAD OD distance table is not packaged because debiasR can compute selected-area distances from lad_centroids.",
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

flatten_unnamed_lists <- function(x) {
  if (!is.list(x)) {
    return(x)
  }

  out <- list()
  names_x <- names(x)
  if (is.null(names_x)) {
    names_x <- rep("", length(x))
  }

  for (i in seq_along(x)) {
    value <- flatten_unnamed_lists(x[[i]])
    name <- names_x[[i]]

    if (!nzchar(name) && is.list(value)) {
      out <- c(out, value)
    } else {
      out[[name]] <- value
    }
  }

  out
}

metadata <- flatten_unnamed_lists(metadata)

jsonlite::write_json(
  metadata,
  file.path(repo_root, "inst", "metadata", "source-metadata.json"),
  pretty = TRUE,
  auto_unbox = TRUE
)

message("Built debiasRdata data objects and metadata.")
