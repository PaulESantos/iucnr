# tests/testthat/test-iucn_data_version.R

test_that("iucn_data_version valida el argumento details", {
  expect_error(
    iucn_data_version(details = "invalid"),
    regexp = "details.*must be a single logical value"
  )

  expect_error(
    iucn_data_version(details = NA),
    regexp = "details.*must be a single logical value"
  )
})

test_that("iucn_data_version retorna la version como cadena de texto (details = FALSE)", {
  skip_if_not_installed("iucnrdata")

  ver_str <- iucn_data_version(details = FALSE)
  expect_type(ver_str, "character")
  expect_gt(nchar(ver_str), 0)
})

test_that("iucn_data_version retorna metadatos detallados (details = TRUE)", {
  skip_if_not_installed("iucnrdata")

  ver_tbl <- iucn_data_version(details = TRUE)
  expect_s3_class(ver_tbl, "tbl_df")
  expect_true("data_version" %in% names(ver_tbl))
  expect_true("package_version" %in% names(ver_tbl))
  expect_true("is_fresh" %in% names(ver_tbl))
  expect_true("source" %in% names(ver_tbl))
})
