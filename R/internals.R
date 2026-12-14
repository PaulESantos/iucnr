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

#' @keywords internal
.get_cached_taxon_dt <- function() {
  if (is.null(.pkgenv[["cached_taxon_dt"]])) {
    .iucnr_available()
    taxon_dt <- data.table::as.data.table(iucnrdata::iucn_taxon)
    taxon_dt[, binomial := dplyr::if_else(!is.na(genus) & !is.na(specificEpithet), paste(genus, specificEpithet), scientificName)]
    data.table::setkey(taxon_dt, genus, scientificName, binomial, taxonID)
    .pkgenv[["cached_taxon_dt"]] <- taxon_dt
  }
  return(.pkgenv[["cached_taxon_dt"]])
}

#' @keywords internal
.get_cached_threat_dt <- function() {
  if (is.null(.pkgenv[["cached_threat_dt"]])) {
    .iucnr_available()
    threat_dt <- data.table::as.data.table(iucnrdata::iucn_threatstatus)
    data.table::setkey(threat_dt, taxonID, threatStatus)
    .pkgenv[["cached_threat_dt"]] <- threat_dt
  }
  return(.pkgenv[["cached_threat_dt"]])
}

#' @keywords internal
.get_cached_threat_summary <- function() {
  if (is.null(.pkgenv[["cached_threat_summary"]])) {
    threat_dt <- .get_cached_threat_dt()
    threat_summary <- threat_dt[!is.na(threatStatus) & threatStatus != "", .(redlist_category = threatStatus[1]), by = taxonID]
    data.table::setkey(threat_summary, taxonID)
    .pkgenv[["cached_threat_summary"]] <- threat_summary
  }
  return(.pkgenv[["cached_threat_summary"]])
}

#' @keywords internal
.get_cached_taxon_info <- function() {
  if (is.null(.pkgenv[["cached_taxon_info"]])) {
    taxon_dt <- .get_cached_taxon_dt()
    threat_summary <- .get_cached_threat_summary()

    taxon_sciname <- merge(taxon_dt[, .(species_key = scientificName, taxonID)], threat_summary, by = "taxonID", all.x = TRUE)
    taxon_binomial <- merge(taxon_dt[, .(species_key = binomial, taxonID)], threat_summary, by = "taxonID", all.x = TRUE)

    taxon_info <- unique(data.table::rbindlist(list(taxon_sciname, taxon_binomial)))
    taxon_info[, internal_taxon_id := taxonID]
    data.table::setkey(taxon_info, species_key)

    .pkgenv[["cached_taxon_info"]] <- taxon_info
  }
  return(.pkgenv[["cached_taxon_info"]])
}

#' @keywords internal
.get_cached_genus_dt <- function() {
  if (is.null(.pkgenv[["cached_genus_dt"]])) {
    .iucnr_available()
    if ("iucn_snapshot" %in% getNamespaceExports("iucnrdata")) {
      genera <- iucnrdata::iucn_genus$genus_name
    } else {
      genera <- unique(.get_cached_taxon_dt()$genus)
    }
    genus_dt <- data.table::data.table(genus_name = genera[!is.na(genera) & nzchar(genera)])
    data.table::setkey(genus_dt, genus_name)
    .pkgenv[["cached_genus_dt"]] <- genus_dt
  }
  return(.pkgenv[["cached_genus_dt"]])
}

#' @keywords internal
.get_cached_vernacular_dt <- function() {
  if (is.null(.pkgenv[["cached_vernacular_dt"]])) {
    .iucnr_available()
    vernacular_dt <- data.table::as.data.table(iucnrdata::iucn_vernacularname)
    data.table::setkey(vernacular_dt, taxonID)
    .pkgenv[["cached_vernacular_dt"]] <- vernacular_dt
  }
  return(.pkgenv[["cached_vernacular_dt"]])
}

#' @keywords internal
.is_verbose <- function(verbose = NULL) {
  if (is.null(verbose)) {
    return(isTRUE(getOption("iucnr.verbose", FALSE)))
  }
  return(isTRUE(verbose))
}

# Silence R CMD check NOTES for data.table non-standard evaluations
utils::globalVariables(c(
  "id", "submitted_name", "matched_species", "redlist_category",
  "internal_taxon_id", "taxonID", "threatStatus", "species_key", "binomial",
  "genus", "scientificName", "isPreferredName", "vernacularName", "language",
  "or_genus_name", "matched_genus", "direct_match_genus", "fuzzy_match_genus",
  "direct_match_species", "fuzzy_match_species", "i.submitted_name",
  "kingdom", "phylum", "class", "order", "family"
))


