#' Retrieve Conservation Status of Species
#'
#' @description
#' `r lifecycle::badge("experimental")`
#'
#' This function retrieves the conservation status of species from the `iucn_data` dataset.
#' It supports multiple species names and uses `data.table` for efficient performance.
#' The output format can be customized to either a vector of conservation statuses or a tibble.
#'
#' @param splist A character vector containing species names to search for in the `iucn_data` dataset.
#' @param format A character string specifying the output format. Options are:
#'   - `"vect"`: Returns a vector of conservation statuses.
#'   - `"tbl"`: Returns a tibble with species names and conservation statuses. Default is `"vect"`.
#' @param verbose Logical value indicating whether to print informative messages.
#' Defaults to `getOption("iucnr.verbose", FALSE)`.
#' @return A vector or tibble, depending on the specified format, with species names and their corresponding conservation statuses.
#'   If no match is found for a species, it will return `"no match found"`.
#' @export
#' @examplesIf requireNamespace("iucnrdata", quietly = TRUE)
#' species <- c("Panthera uncia", "Cedrela odorata")
#' result <- get_iucn_status(splist = species, format = "tbl")
#' print(result)

get_iucn_status <- function(splist, format = "vect", verbose = getOption("iucnr.verbose", FALSE)) {
  valid_formats <- c("tbl", "vect")

  # Ensure iucn data is available
  .iucnr_available()

  # Validate `splist` input
  if (missing(splist) || !is.character(splist) || length(splist) == 0) {
    cli::cli_abort("{.arg splist} must be a non-empty character vector of species names.")
  }

  # Validate `format` input
  if (!format %in% valid_formats) {
    cli::cli_abort(c(
      "{.arg format} must be one of {.val {valid_formats}}.",
      "x" = "You supplied {.val {format}}."
    ))
  }


  # Normalize species names: trim, remove excess spaces, and standardize case
  clean_splist <- stringr::str_squish(splist) |>
    stringr::str_trim() |>
    stringr::str_to_sentence()

  # Match species names in the IUCN dataset
  result <- iucn_match(splist = clean_splist, verbose = verbose)

  # Return based on the specified format
  if (format == "vect") {
    return(result$redlist_category)
  } else if (format == "tbl") {
    return(result |>
             dplyr::select(-internal_taxon_id))
  }
}
