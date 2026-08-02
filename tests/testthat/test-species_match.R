# tests/testthat/test-species_match.R

test_that("species_direct_match realiza coincidencia exacta de especies con iucnrdata", {
  skip_if_not_installed("iucnrdata")

  df_input <- tibble::tibble(
    id = 1,
    submitted_name = "Panthera uncia",
    matched_genus = "Panthera",
    direct_match_genus = TRUE
  )

  res <- species_direct_match(df_input)

  expect_s3_class(res, "tbl_df")
  expect_true("direct_match_species" %in% names(res))
  expect_equal(res$matched_species[1], "Panthera uncia")
  expect_true(res$direct_match_species[1])
})

test_that("species_fuzzy_match realiza emparejamiento borroso de especies con iucnrdata", {
  skip_if_not_installed("iucnrdata")

  df_input <- tibble::tibble(
    id = 1,
    submitted_name = "Panthera uncias",
    matched_genus = "Panthera",
    direct_match_genus = TRUE
  )

  res <- species_fuzzy_match(df_input)

  expect_s3_class(res, "tbl_df")
  expect_true("fuzzy_match_species" %in% names(res))
  expect_equal(res$matched_species[1], "Panthera uncia")
  expect_equal(res$fuzzy_sp_dist[1], 1)
  expect_true(res$fuzzy_match_species[1])
})
