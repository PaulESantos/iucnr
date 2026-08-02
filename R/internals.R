#' @title Check for Missing Values in a Vector
#' @description Validates that a given vector is not `NULL`, is atomic, and does not contain missing values.
#' @param splist A vector to check for missing values.
#' @return A logical value: `FALSE` if missing values are found, otherwise nothing is returned (invisible).
#' @details This function stops execution if the input is `NULL` or not a vector. If missing values are found, it issues a warning and returns `FALSE`.
#' @note This function is intended for internal use within the `iucnr` package.
#' @keywords internal
check_missing_values <- function(splist) {
  if (is.null(splist)) {
    cli::cli_abort("The input {.arg splist} is {.val NULL}. Please provide a valid vector.")
  }
  if (!is.vector(splist) && !is.atomic(splist)) {
    cli::cli_abort("The input {.arg splist} is not a valid vector.")
  }
  missing_count <- sum(is.na(splist))
  if (missing_count > 0) {
    cli::cli_warn(c(
      "The input vector contains {missing_count} missing value{?s}.",
      "i" = "Handle missing values using {.fn na.omit} or fill them before matching."
    ))
    return(FALSE)
  }
}




#' @title Format a List of Scientific Names into a Tibble
#' @description Converts a vector of scientific names into a tibble containing the original names and their corresponding genera.
#' @param splist A character vector containing scientific names (e.g., "Panthera uncia").
#' @return A tibble with two columns:
#' \describe{
#'   \item{submitted_name}{The original scientific names, trimmed of extra spaces.}
#'   \item{or_genus_name}{The first word (genus) extracted from each scientific name.}
#' }
#' @details This function performs basic validation on the input, ensuring it is a character vector with no missing values.
#' @note This function is intended for internal use within the `iucnr` package.
#' @keywords internal
format_df <- function(splist) {
  assertthat::assert_that(is.character(splist),
                          msg = "The 'splist' argument must be a character vector.")
  check_missing_values(splist)
  df <- dplyr::tibble(
    submitted_name = stringr::str_squish(splist) |>
      stringr::str_trim(),
    or_genus_name = stringr::word(submitted_name, 1) |>
      stringr::str_to_sentence()
  ) |>
    dplyr::mutate(id = dplyr::row_number()) |>
    dplyr::relocate(id)
  return(df)
}
