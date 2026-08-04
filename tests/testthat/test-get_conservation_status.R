# tests/testthat/test-get_conservation_status.R

test_that("get_iucn_status valida correctamente los argumentos de entrada", {
  expect_error(
    get_iucn_status(),
    regexp = "splist.*must be a non-empty character vector"
  )

  expect_error(
    get_iucn_status(splist = character(0)),
    regexp = "splist.*must be a non-empty character vector"
  )

  expect_error(
    get_iucn_status(splist = 123),
    regexp = "splist.*must be a non-empty character vector"
  )
})

test_that("get_iucn_status valida el argumento format", {
  # Omitir verificacion iucnr_available si no estuviera iucnrdata para probar argumentos
  local_mocked_bindings(
    .iucnr_available = function() TRUE,
    .iucnr_fresh = function() TRUE,
    .package = "iucnr"
  )

  expect_error(
    get_iucn_status(splist = "Panthera uncia", format = "invalid_format"),
    regexp = "format.*must be one of"
  )
})

test_that("get_iucn_status retorna vector o tibble cuando iucnrdata esta disponible", {
  skip_if_not_installed("iucnrdata")

  species <- c("Panthera uncia", "SpeciesInexistente999")

  res_vect <- get_iucn_status(splist = species, format = "vect")
  expect_type(res_vect, "character")
  expect_length(res_vect, 2)

  res_tbl <- get_iucn_status(splist = species, format = "tbl")
  expect_s3_class(res_tbl, "tbl_df")
  expect_true("submitted_name" %in% names(res_tbl))
  expect_true("redlist_category" %in% names(res_tbl))
})

test_that("get_iucn_status respeta verbose = FALSE y silenciamiento global", {
  skip_if_not_installed("iucnrdata")

  species <- c("Panthera uncia")

  expect_silent(get_iucn_status(splist = species, format = "vect", verbose = FALSE))

  withr::with_options(list(iucnr.verbose = FALSE), {
    expect_silent(get_iucn_status(splist = species, format = "vect"))
  })
})

