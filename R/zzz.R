#' @importFrom data.table as.data.table setorder rbindlist :=
utils::globalVariables(c(
  "iucn_data", "search_name",
  ".", ":=", "core_id", "submitted_name", "vernacular_name",
  "search_name_lower", "iucn_2024",
  "threat_status", "vernacular_names",
  "common_name", "internal_taxon_id", "main", "name",
  "redlist_category", "scientific_name",
  "direct_match_genus", "fuzzy_genus_dist", "fuzzy_match_genus",
  "genus_name", "matched_genus", "or_genus_name", "language",
  "direct_match_species", "fuzzy_match_species", "fuzzy_sp_dist", "id",
  "matched_species",
  "taxonID", "scientificName", "genus", "threatStatus",
  "isPreferredName", "vernacularName", "occurrenceStatus", "establishmentMeans",
  "binomial", "specificEpithet", "species_match_name"
))

# ---------------------------------------------------------------
.pkgenv <- new.env(parent = emptyenv())

.show_progress <- function() {
  isTRUE(getOption("iucnr.show_progress")) && # user disables progress bar
    interactive() # Not actively knitting a document
}


.onLoad <- function(libname, pkgname) {
  opt <- options()
  opt_iucnr <- list(
    iucnr.show_progress = TRUE,
    iucnr.verbose = FALSE
  )
  to_set <- !(names(opt_iucnr) %in% names(opt))
  if (any(to_set)) options(opt_iucnr[to_set])
  invisible()
}

.iucnr_available <- function() {
  if (is.null(.pkgenv$local) && !requireNamespace("iucnrdata", quietly = TRUE)) {
    cli::cli_abort(c(
      "Install {.pkg iucnrdata} or select a personal export with iucn_use_local().",
      "i" = "Install it from {.url https://paulesantos.r-universe.dev/iucnrdata}."
    ))
  }
}
