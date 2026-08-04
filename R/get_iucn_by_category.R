#' Retrieve IUCN Species Data by Red List Category
#'
#' @description
#' `r lifecycle::badge("experimental")`
#'
#' Filters IUCN species data from the packaged dataset by Red List conservation status
#' categories such as Critically Endangered (`"CR"`), Endangered (`"EN"`), Vulnerable (`"VU"`), etc.
#'
#' @param category Character vector specifying the Red List conservation status categories to filter by.
#'   Accepts short codes (e.g., `"CR"`, `"EN"`, `"VU"`, `"NT"`, `"LC"`, `"DD"`, `"EX"`, `"EW"`)
#'   or full category names (e.g., `"Critically Endangered"`, `"Vulnerable"`).
#'   Default is `c("CR", "EN", "VU")` (all threatened categories).
#' @param format A character string specifying the output format:
#'   - `"tbl"`: Returns a tibble with species, taxonomy, and Red List status (default).
#'   - `"vect"`: Returns a character vector of scientific names.
#'
#' @return Depending on `format`: a tibble or a character vector of species scientific names.
#'
#' @examplesIf requireNamespace("iucnrdata", quietly = TRUE)
#' # Get all Critically Endangered and Endangered species
#' cr_en_species <- get_iucn_by_category(category = c("CR", "EN"), format = "tbl")
#' head(cr_en_species)
#'
#' @export
get_iucn_by_category <- function(category = c("CR", "EN", "VU"),
                                 format = "tbl") {
  valid_formats <- c("tbl", "vect")

  # Ensure iucn data is available
  .iucnr_available()

  # Validate `category` argument
  if (missing(category) || is.null(category) || !is.character(category) || length(category) == 0) {
    cli::cli_abort("{.arg category} must be a non-empty character vector of Red List categories.")
  }

  # Validate `format` argument
  if (!format %in% valid_formats) {
    cli::cli_abort(c(
      "{.arg format} must be one of {.val {valid_formats}}.",
      "x" = "You supplied {.val {format}}."
    ))
  }

  # Map short codes if category parameter is supplied
  status_map <- c(
    "EX" = "Extinct",
    "EW" = "Extinct in the Wild",
    "CR" = "Critically Endangered",
    "EN" = "Endangered",
    "VU" = "Vulnerable",
    "NT" = "Near Threatened",
    "LC" = "Least Concern",
    "DD" = "Data Deficient",
    "CD" = "Conservation Dependent",
    "NE" = "Not Evaluated"
  )

  # Expand any short code inputs to full category names
  target_categories <- unname(sapply(category, function(cat) {
    cat_upper <- toupper(cat)
    if (cat_upper %in% names(status_map)) {
      status_map[[cat_upper]]
    } else {
      cat
    }
  }))

  # Load datasets as cached data.tables
  taxon_dt <- .get_cached_taxon_dt()
  threat_dt <- .get_cached_threat_dt()

  # Filter threat status table
  filtered_threat <- threat_dt[tolower(threatStatus) %in% tolower(target_categories)]

  # Merge with taxon table
  merged_dt <- merge(
    taxon_dt,
    filtered_threat[, .(taxonID, redlist_category = threatStatus, occurrenceStatus)],
    by = "taxonID",
    all.y = TRUE
  )

  res_tbl <- tibble::as_tibble(merged_dt) |>
    dplyr::select(
      taxonID,
      scientificName,
      kingdom,
      phylum,
      class,
      order,
      family,
      genus,
      redlist_category,
      dplyr::any_of("taxonomicStatus")
    )

  if (format == "vect") {
    return(res_tbl$scientificName)
  } else {
    return(res_tbl)
  }
}
