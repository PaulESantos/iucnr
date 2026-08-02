# tests/testthat/test-get_iucn_by_taxonomy.R

test_that("get_iucn_by_taxonomy valida argumentos requeridos", {
  expect_error(
    get_iucn_by_taxonomy(),
    regexp = "At least one taxonomic rank filter must be provided"
  )
})

test_that("get_iucn_by_taxonomy valida el argumento format", {
  local_mocked_bindings(
    .iucnr_available = function() TRUE,
    .iucnr_fresh = function() TRUE,
    .package = "iucnr"
  )

  expect_error(
    get_iucn_by_taxonomy(family = "Felidae", format = "invalid_format"),
    regexp = "format.*must be one of"
  )
})

test_that("get_iucn_by_taxonomy filtra por familia y formato correctamente con iucnrdata", {
  skip_if_not_installed("iucnrdata")

  res_tbl <- get_iucn_by_taxonomy(family = "Felidae", format = "tbl")
  expect_s3_class(res_tbl, "tbl_df")
  expect_true("scientificName" %in% names(res_tbl))
  expect_true("redlist_category" %in% names(res_tbl))
  expect_true(all(tolower(res_tbl$family) == "felidae"))

  res_vect <- get_iucn_by_taxonomy(family = "Felidae", format = "vect")
  expect_type(res_vect, "character")
  expect_gt(length(res_vect), 0)
})

test_that("get_iucn_by_taxonomy filtra por categorias de riesgo (status) usando codigos cortos", {
  skip_if_not_installed("iucnrdata")

  res_cr_en <- get_iucn_by_taxonomy(family = "Felidae", status = c("CR", "EN"), format = "tbl")
  expect_s3_class(res_cr_en, "tbl_df")
  expect_true(all(res_cr_en$redlist_category %in% c("Critically Endangered", "Endangered")))
})
