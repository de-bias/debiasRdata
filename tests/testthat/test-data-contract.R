Sys.unsetenv("LC_ALL")

metadata_path <- system.file("metadata", "source-metadata.json", package = "debiasRdata")
metadata <- jsonlite::fromJSON(metadata_path, simplifyVector = FALSE)

file_sha256 <- function(path) {
  connection <- file(path, open = "rb")
  on.exit(close(connection), add = TRUE)
  unclass(as.character(openssl::sha256(connection)))
}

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
})

test_that("installed normalized CSV assets match recorded metadata", {
  mpd_path <- debiasRdata_path("msoa_OD_travel2work")
  census_path <- debiasRdata_path("census_msoa_OD_travel2work")
  lad_mpd_path <- debiasRdata_path("lad_OD_travel2work")
  lad_census_path <- debiasRdata_path("census_lad_OD_travel2work")

  expect_true(file.exists(mpd_path))
  expect_true(file.exists(census_path))
  expect_true(file.exists(lad_mpd_path))
  expect_true(file.exists(lad_census_path))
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
