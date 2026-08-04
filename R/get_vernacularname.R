#' Retrieve Vernacular (Common) Names for Species
#'
#' @description
#' `r lifecycle::badge("experimental")`
#'
#' This function retrieves vernacular (common) names for species using IUCN data.
#' It filters vernacular names based on the `taxonID` and merges them
#' with species metadata. The output can be customized as either a vector of common names
#' or a tibble containing detailed information.
#'
#' @param splist A character vector containing the scientific names of species
#'   for which vernacular names are to be retrieved.
#' @param format A character string specifying the output format. Options are:
#'   - `"vect"`: Returns a vector of common names.
#'   - `"tbl"`: Returns a tibble with species details and their vernacular names. Default is `"tbl"`.
#' @param verbose Logical value indicating whether to print informative messages.
#' Defaults to `getOption("iucnr.verbose", FALSE)`.
#'
#' @return Depending on the `format` argument:
#'   - If `"vect"`, a character vector of common names.
#'   - If `"tbl"`, a tibble with the following columns:
#'     \describe{
#'       \item{submitted_name}{The scientific name of the species as submitted.}
#'       \item{matched_species}{The matched species name from IUCN data.}
#'       \item{common_name}{The vernacular (common) name. If no common name is found, it returns `"---"`.}
#'     }
#'
#' @examplesIf requireNamespace("iucnrdata", quietly = TRUE)
#' species <- c("Panthera uncia", "Cedrela odorata")
#' result <- get_iucn_common_name(splist = species, format = "tbl")
#' print(result)
#'
#' common_names <- get_iucn_common_name(splist = species, format = "vect")
#' print(common_names)
#'
#' @export
get_iucn_common_name <- function(splist, format = "vect", verbose = getOption("iucnr.verbose", FALSE)) {
  valid_formats <- c("vect", "tbl")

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

  result <- iucn_match(splist = clean_splist, verbose = verbose)

  if (.is_verbose(verbose)) {
    cli::cli_h1("Verifying IUCN data for common names.")
  }

  vernacular_dt <- .get_cached_vernacular_dt()
  target_ids <- unique(result$internal_taxon_id[!is.na(result$internal_taxon_id)])

  filtered_vernacular <- vernacular_dt[taxonID %in% target_ids & isPreferredName == TRUE, .(taxonID, common_name = vernacularName, language)]
  filtered_vernacular <- unique(filtered_vernacular, by = "taxonID")

  result_dt <- data.table::as.data.table(result)
  merged_dt <- merge(result_dt, filtered_vernacular, by.x = "internal_taxon_id", by.y = "taxonID", all.x = TRUE)

  data.table::setorder(merged_dt, id)

  final_result <- tibble::as_tibble(merged_dt) |>
    dplyr::mutate(common_name = dplyr::if_else(is.na(common_name), "---", common_name)) |>
    dplyr::select(id, submitted_name, matched_species, common_name)

  if (format == "vect") {
    return(final_result$common_name)
  } else if (format == "tbl") {
    return(final_result)
  }
}
