# tests/testthat/test-get_iucn_by_category.R

test_that("get_iucn_by_category valida argumentos requeridos", {
  expect_error(
    get_iucn_by_category(category = NULL),
    regexp = "category.*must be a non-empty character vector"
  )

  expect_error(
    get_iucn_by_category(category = character(0)),
    regexp = "category.*must be a non-empty character vector"
  )
})

test_that("get_iucn_by_category valida el argumento format", {
  local_mocked_bindings(
    .iucnr_available = function() TRUE,
    .iucnr_fresh = function() TRUE,
    .package = "iucnr"
  )

  expect_error(
    get_iucn_by_category(category = "CR", format = "invalid_format"),
    regexp = "format.*must be one of"
  )
})

test_that("get_iucn_by_category funciona con codigos cortos y formato tbl/vect", {
  skip_if_not_installed("iucnrdata")

  res_tbl <- get_iucn_by_category(category = c("CR", "EN"), format = "tbl")
  expect_s3_class(res_tbl, "tbl_df")
  expect_true("scientificName" %in% names(res_tbl))
  expect_true("redlist_category" %in% names(res_tbl))
  expect_true(all(res_tbl$redlist_category %in% c("Critically Endangered", "Endangered")))

  res_vect <- get_iucn_by_category(category = "CR", format = "vect")
  expect_type(res_vect, "character")
  expect_gt(length(res_vect), 0)
})

test_that("get_iucn_by_category funciona con nombres completos de categoria", {
  skip_if_not_installed("iucnrdata")

  res_full <- get_iucn_by_category(category = "Critically Endangered", format = "tbl")
  expect_s3_class(res_full, "tbl_df")
  expect_true(all(res_full$redlist_category == "Critically Endangered"))
})
