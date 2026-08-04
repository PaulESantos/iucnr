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
  "matched_species", "redlist_criteria",
  "taxonID", "scientificName", "genus", "threatStatus",
  "isPreferredName", "vernacularName", "occurrenceStatus", "establishmentMeans",
  "binomial", "specificEpithet", "species_match_name"
))

# ---------------------------------------------------------------
.pkgenv <- new.env(parent = emptyenv())

is_loading_for_tests <- function() {
  !interactive() && identical(Sys.getenv("DEVTOOLS_LOAD"), "iucnr")
}

iucnr_attach_message <- function() {
  ver <- utils::packageDescription("iucnr", fields = "Version")
  header <- cli::rule(
    left = cli::style_bold("Attaching iucnr"),
    right = paste0("v", ver)
  )

  msg <- c(
    header,
    paste0(cli::col_green(cli::symbol$tick), " Compatible with IUCN Red List version ", cli::style_bold("2026-1")),
    paste0(cli::col_cyan(cli::symbol$info), " Source: GBIF dataset (https://www.gbif.org/dataset/19491596-35ae-4a91-9a98-85cf505f1bd3)")
  )

  paste(msg, collapse = "\n")
}

.onAttach <- function(lib, pkg) {
  if (is_loading_for_tests()) {
    return(invisible())
  }

  packageStartupMessage(iucnr_attach_message())

  if (!.pkgenv$iucnrdata_available) {
    packageStartupMessage(unavailable_msg())
  }
}

# -------------------------------------------------------------------------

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
  iucnrdata_available <- requireNamespace("iucnrdata", quietly = TRUE)

  .pkgenv[["iucnrdata_available"]] <- iucnrdata_available
}

# ---------------------------------------------------------------
#' @keywords internal
.iucnr_available <- function() {
  iucnr_available <- requireNamespace("iucnrdata", quietly = TRUE)

  if (!iucnr_available) {
    cli::cli_abort(c(
      "The package {.code iucnrdata} is not installed.",
      "i" = "Install it from R-Universe using:",
      "*" = "{.code install.packages('iucnrdata', repos = c('https://paulesantos.r-universe.dev', 'https://cloud.r-project.org'))}"
    ))
  }
}


#' @keywords internal
.iucnr_fresh <- function() {
  # Attempt to check the version of the package silently
  iucnr_fresh <- iucnrdata::iucn_check_version()
  if (isFALSE(iucnr_fresh)) {
    cli::cli_warn(
      "You are not using the latest version of IUCN data."
    )
  }
}



#' @keywords internal
unavailable_msg <- function() {
  cmd <- "install.packages('iucnrdata', repos = c('https://paulesantos.r-universe.dev', 'https://cloud.r-project.org'))"
  paste("The package `iucnrdata` is not installed.",
        "To install it, run:",
        paste0("\t", cli::symbol$bullet, " ", cmd),
        sep = "\n"
  )
}
