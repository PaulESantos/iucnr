# tests/testthat/test-get_vernacularname.R

test_that("get_iucn_common_name valida correctamente splist", {
  expect_error(
    get_iucn_common_name(),
    regexp = "splist.*must be a non-empty character vector"
  )

  expect_error(
    get_iucn_common_name(splist = character(0)),
    regexp = "splist.*must be a non-empty character vector"
  )

  expect_error(
    get_iucn_common_name(splist = 456),
    regexp = "splist.*must be a non-empty character vector"
  )
})

test_that("get_iucn_common_name valida el formato solicitado", {
  expect_error(
    get_iucn_common_name(splist = "Panthera uncia", format = "formato_falso"),
    regexp = "format.*must be one of"
  )
})

test_that("get_iucn_common_name retorna nombres comunes correctamente con iucnrdata", {
  skip_if_not_installed("iucnrdata")

  species <- c("Panthera uncia", "SpeciesInexistente999")

  res_vect <- get_iucn_common_name(splist = species, format = "vect")
  expect_type(res_vect, "character")
  expect_length(res_vect, 2)

  res_tbl <- get_iucn_common_name(splist = species, format = "tbl")
  expect_s3_class(res_tbl, "tbl_df")
  expect_named(res_tbl, c("id", "submitted_name", "matched_species", "common_name"))
  expect_equal(res_tbl$common_name[2], "---")
})
