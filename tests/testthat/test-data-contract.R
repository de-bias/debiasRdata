Sys.unsetenv("LC_ALL")

metadata_path <- system.file("metadata", "source-metadata.json", package = "debiasRdata")
metadata <- jsonlite::fromJSON(metadata_path, simplifyVector = FALSE)

file_sha256 <- function(path) {
  connection <- file(path, open = "rb")
  on.exit(close(connection), add = TRUE)
  unclass(as.character(openssl::sha256(connection)))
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

check_od_contract <- function(df, meta) {
  expect_s3_class(df, "data.frame")
  expect_named(df, c("origin", "destination", "flow"))
  expect_type(df$origin, "character")
  expect_type(df$destination, "character")
  expect_type(df$flow, "double")
  expect_false(anyNA(df$origin))
  expect_false(anyNA(df$destination))
  expect_true(all(is.finite(df$flow)))
  expect_true(all(df$flow >= 0))
  expect_equal(nrow(df), meta$row_count)
  expect_false(any(duplicated(df[c("origin", "destination")])))
}

check_centroid_contract <- function(df, meta) {
  expect_s3_class(df, "data.frame")
  expect_named(df, c("area", "name", "easting", "northing", "longitude", "latitude"))
  expect_type(df$area, "character")
  expect_type(df$name, "character")
  expect_type(df$easting, "double")
  expect_type(df$northing, "double")
  expect_type(df$longitude, "double")
  expect_type(df$latitude, "double")
  expect_false(anyNA(df$area))
  expect_false(anyNA(df$name))
  expect_true(all(is.finite(df$easting)))
  expect_true(all(is.finite(df$northing)))
  expect_true(all(is.finite(df$longitude)))
  expect_true(all(is.finite(df$latitude)))
  expect_equal(nrow(df), meta$row_count)
  expect_false(any(duplicated(df$area)))
}

check_covariate_contract <- function(df, meta, area_regex) {
  expect_s3_class(df, "data.frame")
  expect_named(df, c("area", "name", "year", covariate_columns))
  expect_type(df$area, "character")
  expect_type(df$name, "character")
  expect_type(df$year, "integer")
  expect_false(anyNA(df$area))
  expect_false(anyNA(df$name))
  expect_false(anyNA(df$year))
  expect_true(all(grepl(area_regex, df$area)))
  expect_false(any(duplicated(df$area)))
  for (column in covariate_columns) {
    expect_type(df[[column]], "double")
    expect_false(anyNA(df[[column]]))
    expect_true(all(is.finite(df[[column]])))
    expect_true(all(df[[column]] >= 0 & df[[column]] <= 100))
  }
  expect_equal(nrow(df), meta$row_count)
}

check_coverage_contract <- function(df, meta) {
  expect_s3_class(df, "data.frame")
  expect_named(df, c("date", "name", "code", "population", "user_count"))
  expect_type(df$date, "integer")
  expect_type(df$name, "character")
  expect_type(df$code, "character")
  expect_type(df$population, "integer")
  expect_type(df$user_count, "double")
  expect_false(anyNA(df$name))
  expect_false(anyNA(df$code))
  expect_true(all(grepl("^[EW][0-9]{8}$", df$code)))
  expect_false(any(duplicated(df$code)))
  expect_true(all(is.finite(df$population)))
  expect_true(all(is.finite(df$user_count)))
  expect_true(all(df$population >= 0))
  expect_true(all(df$user_count >= 0))
  expect_equal(nrow(df), meta$row_count)
}

test_that("package data objects satisfy the debiasR contract", {
  check_od_contract(
    msoa_OD_travel2work,
    metadata$datasets$msoa_OD_travel2work
  )
  check_od_contract(
    census_msoa_OD_travel2work,
    metadata$datasets$census_msoa_OD_travel2work
  )
  check_od_contract(
    lad_OD_travel2work,
    metadata$datasets$lad_OD_travel2work
  )
  check_od_contract(
    census_lad_OD_travel2work,
    metadata$datasets$census_lad_OD_travel2work
  )
  check_centroid_contract(
    lad_centroids,
    metadata$datasets$lad_centroids
  )
  check_centroid_contract(
    msoa_centroids,
    metadata$datasets$msoa_centroids
  )
  check_covariate_contract(
    msoa_covariates,
    metadata$datasets$msoa_covariates,
    "^[EW][0-9]{8}$"
  )
  check_covariate_contract(
    lad_covariates,
    metadata$datasets$lad_covariates,
    "^[EW][0-9]{8}$"
  )
  check_coverage_contract(
    coverage_lad,
    metadata$datasets$coverage_lad
  )
  check_coverage_contract(
    coverage_msoa,
    metadata$datasets$coverage_msoa
  )
  expect_true(all(unique(c(
    lad_OD_travel2work$origin,
    lad_OD_travel2work$destination
  )) %in% lad_centroids$area))
  expect_true(all(unique(c(
    msoa_OD_travel2work$origin,
    msoa_OD_travel2work$destination,
    census_msoa_OD_travel2work$origin,
    census_msoa_OD_travel2work$destination
  )) %in% msoa_covariates$area))
  expect_true(all(unique(c(
    msoa_OD_travel2work$origin,
    msoa_OD_travel2work$destination,
    census_msoa_OD_travel2work$origin,
    census_msoa_OD_travel2work$destination
  )) %in% msoa_centroids$area))
  expect_true(all(unique(c(
    lad_OD_travel2work$origin,
    lad_OD_travel2work$destination,
    census_lad_OD_travel2work$origin,
    census_lad_OD_travel2work$destination
  )) %in% lad_covariates$area))
  expect_true(all(coverage_msoa$code %in% msoa_covariates$area))
})

test_that("installed normalized CSV assets match recorded metadata", {
  mpd_path <- debiasRdata_path("msoa_OD_travel2work")
  census_path <- debiasRdata_path("census_msoa_OD_travel2work")
  lad_mpd_path <- debiasRdata_path("lad_OD_travel2work")
  lad_census_path <- debiasRdata_path("census_lad_OD_travel2work")
  lad_centroids_path <- debiasRdata_path("lad_centroids")
  msoa_centroids_path <- debiasRdata_path("msoa_centroids")
  msoa_covariates_path <- debiasRdata_path("msoa_covariates")
  lad_covariates_path <- debiasRdata_path("lad_covariates")
  coverage_lad_path <- debiasRdata_path("coverage_lad")
  coverage_msoa_path <- debiasRdata_path("coverage_msoa")

  expect_true(file.exists(mpd_path))
  expect_true(file.exists(census_path))
  expect_true(file.exists(lad_mpd_path))
  expect_true(file.exists(lad_census_path))
  expect_true(file.exists(lad_centroids_path))
  expect_true(file.exists(msoa_centroids_path))
  expect_true(file.exists(msoa_covariates_path))
  expect_true(file.exists(lad_covariates_path))
  expect_true(file.exists(coverage_lad_path))
  expect_true(file.exists(coverage_msoa_path))
  expect_equal(
    file_sha256(mpd_path),
    metadata$datasets$msoa_OD_travel2work$packaged_csv_sha256
  )
  expect_equal(
    file_sha256(census_path),
    metadata$datasets$census_msoa_OD_travel2work$packaged_csv_sha256
  )
  expect_equal(
    file_sha256(lad_mpd_path),
    metadata$datasets$lad_OD_travel2work$packaged_csv_sha256
  )
  expect_equal(
    file_sha256(lad_census_path),
    metadata$datasets$census_lad_OD_travel2work$packaged_csv_sha256
  )
  expect_equal(
    file_sha256(lad_centroids_path),
    metadata$datasets$lad_centroids$packaged_csv_sha256
  )
  expect_equal(
    file_sha256(msoa_centroids_path),
    metadata$datasets$msoa_centroids$packaged_csv_sha256
  )
  expect_equal(
    file_sha256(msoa_covariates_path),
    metadata$datasets$msoa_covariates$packaged_csv_sha256
  )
  expect_equal(
    file_sha256(lad_covariates_path),
    metadata$datasets$lad_covariates$packaged_csv_sha256
  )
  expect_equal(
    file_sha256(coverage_lad_path),
    metadata$datasets$coverage_lad$packaged_csv_sha256
  )
  expect_equal(
    file_sha256(coverage_msoa_path),
    metadata$datasets$coverage_msoa$packaged_csv_sha256
  )
})

test_that("debiasRdata_path rejects unknown assets clearly", {
  expect_error(
    debiasRdata_path("msoa_OD_distance"),
    "`name` must be one of"
  )
  expect_error(
    debiasRdata_path(character()),
    "`name` must be a single non-empty character string"
  )
})
