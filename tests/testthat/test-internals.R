# tests/testthat/test-internals.R

test_that("check_missing_values aborta con mensaje claro si splist es NULL", {
  expect_error(
    check_missing_values(NULL),
    regexp = "splist.*is.*NULL"
  )
})

test_that("check_missing_values aborta si splist no es un vector atomico o vector valido", {
  expect_error(
    check_missing_values(new.env()),
    regexp = "not a valid vector"
  )
})

test_that("check_missing_values emite advertencia y retorna FALSE cuando hay NA", {
  expect_warning(
    res <- check_missing_values(c("Panthera uncia", NA)),
    regexp = "contains 1 missing value"
  )
  expect_false(res)
})

test_that("check_missing_values pasa silenciosamente si no hay NA", {
  expect_silent(check_missing_values(c("Panthera uncia", "Lynx lynx")))
})

test_that("format_df formatea correctamente nombres cientificos en un tibble", {
  res <- format_df(c("  panthera  uncia ", "LYNX LYNX"))

  expect_s3_class(res, "tbl_df")
  expect_named(res, c("id", "submitted_name", "or_genus_name"))
  expect_equal(res$id, c(1, 2))
  expect_equal(res$submitted_name, c("panthera uncia", "LYNX LYNX"))
  expect_equal(res$or_genus_name, c("Panthera", "Lynx"))
})

test_that("format_df falla con argumentos no permitidos", {
  expect_error(
    format_df(123),
    regexp = "must be a character vector"
  )
})
