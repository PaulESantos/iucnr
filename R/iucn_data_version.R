#' Identify Version of Packaged IUCN Data Snapshot
#'
#' @description
#' `r lifecycle::badge("experimental")`
#'
#' Returns information about the version of the IUCN Red List data snapshot
#' packaged and available in the offline environment (`iucnrdata`).
#'
#' @param details A logical value. If `FALSE` (default), returns a character string
#'   with the IUCN Red List data version (e.g., `"Version 2026-1"`). If `TRUE`, returns
#'   a tibble with detailed version metadata including data version, package version,
#'   freshness status, and data source URL.
#'
#' @return Depending on `details`: a character string or a tibble containing version metadata.
#'
#' @examplesIf requireNamespace("iucnrdata", quietly = TRUE)
#' # Get version string
#' iucn_data_version()
#'
#' # Get detailed version metadata
#' iucn_data_version(details = TRUE)
#'
#' @export
iucn_data_version <- function(details = FALSE) {
  # Ensure iucn data is available
  .iucnr_available()

  if (!is.logical(details) || length(details) != 1 || is.na(details)) {
    cli::cli_abort("{.arg details} must be a single logical value (`TRUE` or `FALSE`).")
  }

  data_ver <- iucnrdata::get_iucn_version()
  pkg_ver <- as.character(iucnrdata::iucnrdata_version())
  is_fresh <- iucnrdata::iucn_check_version()

  if (!details) {
    return(data_ver)
  } else {
    return(tibble::tibble(
      data_version = data_ver,
      package_version = pkg_ver,
      is_fresh = is_fresh,
      source = "GBIF dataset (https://www.gbif.org/dataset/19491596-35ae-4a91-9a98-85cf505f1bd3)"
    ))
  }
}
