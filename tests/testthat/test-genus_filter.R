# tests/testthat/test-genus_filter.R

skip_if_not_installed("iucnrdata")

test_that("genus_exact_match identifica generos validos en iucn_genus", {
  df <- format_df(c("Panthera uncia", "GenusInexistente12345"))
  res <- genus_exact_match(df)

  expect_s3_class(res, "tbl_df")
  expect_true("direct_match_genus" %in% names(res))

  panthera_row <- dplyr::filter(res, or_genus_name == "Panthera")
  expect_true(panthera_row$direct_match_genus)
  expect_equal(panthera_row$matched_genus, "Panthera")

  invalid_row <- dplyr::filter(res, or_genus_name == "Genusinexistente12345")
  expect_false(invalid_row$direct_match_genus)
  expect_true(is.na(invalid_row$matched_genus))
})

test_that("genus_exact_match requiere la columna or_genus_name en el tibble", {
  df_invalid <- tibble::tibble(submitted_name = "Panthera uncia")

  expect_error(
    genus_exact_match(df_invalid)
  )
})

test_that("genus_fuzzy_match realiza emparejamiento aproximado con tolerancia a erratas", {
  df_input <- tibble::tibble(
    id = 1,
    submitted_name = "Pantheraa uncia",
    or_genus_name = "Pantheraa"
  )

  res <- genus_fuzzy_match(df_input)

  expect_s3_class(res, "tbl_df")
  expect_true("fuzzy_match_genus" %in% names(res))

  matched_row <- dplyr::filter(res, or_genus_name == "Pantheraa")
  expect_true(matched_row$fuzzy_match_genus)
  expect_equal(matched_row$matched_genus, "Panthera")
  expect_equal(matched_row$fuzzy_genus_dist, 1)
})

test_that("genus_fuzzy_match maneja generos sin coincidencia borrosa", {
  df_input <- tibble::tibble(
    id = 1,
    submitted_name = "Xyzunmatched123 species",
    or_genus_name = "Xyzunmatched123"
  )

  res <- genus_fuzzy_match(df_input)

  expect_s3_class(res, "tbl_df")
  expect_false(res$fuzzy_match_genus[1])
  expect_true(is.na(res$matched_genus[1]))
})
