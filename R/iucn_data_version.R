#' Identify the installed GBIF snapshot offline
#'
#' Older versions of iucnrdata without snapshot
#' metadata return NA. Freshness is unknown without an online comparison.
#' @param details Return a metadata tibble instead of a version string.
#' @return A character string or a tibble.
#' @export
iucn_data_version <- function(details = FALSE) {
  if (!is.logical(details) || length(details) != 1 || is.na(details)) {
    cli::cli_abort("{.arg details} must be a single logical value (`TRUE` or `FALSE`).")
  }

  .iucnr_available()
  version <- NA_character_
  if ("iucn_snapshot" %in% getNamespaceExports("iucnrdata")) {
    version <- paste("Version", iucnrdata::iucn_snapshot()$Version)
  }
  if (!details) return(version)
  source <- "GBIF https://doi.org/10.15468/0qnb58"
  pkg <- as.character(utils::packageVersion("iucnrdata"))
  tibble::tibble(data_version = version, package_version = pkg,
                 is_fresh = NA, source = source)
}
