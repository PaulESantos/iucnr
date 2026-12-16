#' Identify the active IUCN data source offline
#'
#' Returns the installed GBIF snapshot version when the provider exposes release
#' metadata. With older versions of iucnrdata, the data version is NA and
#' queries remain available. For a personal CSV source, the version is the
#' value supplied to iucn_use_local(). Freshness is reported as NA because
#' this function does not perform an online comparison.
#' @seealso [iucn_use_local()]
#' @param details Return a metadata tibble instead of a version string.
#' @return A character string or a tibble.
#' @export
iucn_data_version <- function(details = FALSE) {
  if (!is.logical(details) || length(details) != 1 || is.na(details)) {
    cli::cli_abort("{.arg details} must be a single logical value (`TRUE` or `FALSE`).")
  }

  .iucnr_available()
  if (!is.null(.pkgenv$local)) {
    version <- paste("Version", .pkgenv$local$version)
    if (!details) return(version)
    return(tibble::tibble(data_version=version, package_version=NA_character_,
      is_fresh=NA, source="IUCN personal CSV (user-declared release)"))
  }
  version <- NA_character_
  if ("iucn_snapshot" %in% getNamespaceExports("iucnrdata")) {
    version <- paste("Version", getExportedValue("iucnrdata", "iucn_snapshot")()$Version)
  }
  if (!details) return(version)
  source <- "GBIF https://doi.org/10.15468/0qnb58"
  pkg <- as.character(utils::packageVersion("iucnrdata"))
  tibble::tibble(data_version = version, package_version = pkg,
                 is_fresh = NA, source = source)
}
