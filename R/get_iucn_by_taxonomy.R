#' Retrieve IUCN Species Data by Taxonomic Hierarchy
#'
#' @description
#' `r lifecycle::badge("experimental")`
#'
#' Filters IUCN species and conservation status data by higher taxonomic ranks
#' such as kingdom, phylum, class, order, family, or genus.
#'
#' @param kingdom Optional character string or vector specifying kingdom name(s) (e.g., `"PLANTAE"`, `"ANIMALIA"`).
#' @param phylum Optional character string or vector specifying phylum name(s).
#' @param class Optional character string or vector specifying class name(s) (e.g., `"MAMMALIA"`, `"AMPHIBIA"`).
#' @param order Optional character string or vector specifying order name(s) (e.g., `"PRIMATES"`, `"CARNIVORA"`).
#' @param family Optional character string or vector specifying family name(s) (e.g., `"FELIDAE"`, `"ORCHIDACEAE"`).
#' @param genus Optional character string or vector specifying genus name(s) (e.g., `"Panthera"`, `"Puya"`).
#' @param status Optional character vector to filter by Red List conservation status category.
#'   Accepts short codes (e.g., `"CR"`, `"EN"`, `"VU"`, `"NT"`, `"LC"`, `"DD"`, `"EX"`, `"EW"`) or full names (e.g., `"Critically Endangered"`).
#' @param format A character string specifying the output format:
#'   - `"tbl"`: Returns a tibble with taxonomic hierarchy and Red List status (default).
#'   - `"vect"`: Returns a character vector of scientific names.
#'
#' @return Depending on `format`: a tibble or a character vector of species scientific names.
#'
#' @examplesIf requireNamespace("iucnrdata", quietly = TRUE)
#' # Search Endangered or Critically Endangered species in Felidae family
#' felidae_threatened <- get_iucn_by_taxonomy(
#'   family = "Felidae",
#'   status = c("CR", "EN"),
#'   format = "tbl"
#' )
#' head(felidae_threatened)
#'
#' @export
get_iucn_by_taxonomy <- function(kingdom = NULL,
                                 phylum = NULL,
                                 class = NULL,
                                 order = NULL,
                                 family = NULL,
                                 genus = NULL,
                                 status = NULL,
                                 format = "tbl") {
  valid_formats <- c("tbl", "vect")

  # Ensure iucn data is available and fresh
  .iucnr_available()
  .iucnr_fresh()

  # Validate that at least one taxonomic rank argument is supplied
  if (is.null(kingdom) && is.null(phylum) && is.null(class) &&
      is.null(order) && is.null(family) && is.null(genus)) {
    cli::cli_abort(c(
      "At least one taxonomic rank filter must be provided.",
      "i" = "Supply one or more of: {.arg kingdom}, {.arg phylum}, {.arg class}, {.arg order}, {.arg family}, or {.arg genus}."
    ))
  }

  # Validate format argument
  if (!format %in% valid_formats) {
    cli::cli_abort(c(
      "{.arg format} must be one of {.val {valid_formats}}.",
      "x" = "You supplied {.val {format}}."
    ))
  }

  # Load datasets as data.tables
  taxon_dt <- data.table::as.data.table(iucnrdata::iucn_taxon)
  threat_dt <- data.table::as.data.table(iucnrdata::iucn_threatstatus)

  # Filter taxonomic hierarchy using distinct argument values
  filtered_taxon <- taxon_dt

  if (!is.null(kingdom)) {
    k_vals <- tolower(kingdom)
    filtered_taxon <- filtered_taxon[tolower(kingdom) %in% k_vals]
  }
  if (!is.null(phylum)) {
    p_vals <- tolower(phylum)
    filtered_taxon <- filtered_taxon[tolower(phylum) %in% p_vals]
  }
  if (!is.null(class)) {
    c_vals <- tolower(class)
    filtered_taxon <- filtered_taxon[tolower(class) %in% c_vals]
  }
  if (!is.null(order)) {
    o_vals <- tolower(order)
    filtered_taxon <- filtered_taxon[tolower(order) %in% o_vals]
  }
  if (!is.null(family)) {
    f_vals <- tolower(family)
    filtered_taxon <- filtered_taxon[tolower(family) %in% f_vals]
  }
  if (!is.null(genus)) {
    g_vals <- tolower(genus)
    filtered_taxon <- filtered_taxon[tolower(genus) %in% g_vals]
  }

  # Merge with threat status data
  merged_dt <- merge(
    filtered_taxon,
    threat_dt[, .(taxonID, redlist_category = threatStatus, occurrenceStatus)],
    by = "taxonID",
    all.x = TRUE
  )

  # Map short codes if status parameter is supplied
  if (!is.null(status)) {
    status_map <- c(
      "EX" = "Extinct",
      "EW" = "Extinct in the Wild",
      "CR" = "Critically Endangered",
      "EN" = "Endangered",
      "VU" = "Vulnerable",
      "NT" = "Near Threatened",
      "LC" = "Least Concern",
      "DD" = "Data Deficient",
      "NE" = "Not Evaluated"
    )

    # Expand any short code inputs to full category names
    target_statuses <- unname(sapply(status, function(s) {
      s_upper <- toupper(s)
      if (s_upper %in% names(status_map)) {
        status_map[[s_upper]]
      } else {
        s
      }
    }))

    merged_dt <- merged_dt[tolower(redlist_category) %in% tolower(target_statuses)]
  }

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
