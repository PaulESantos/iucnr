#' Perform IUCN species matching at genus and species levels
#'
#' @description
#' `r lifecycle::badge("experimental")`
#'
#' This function matches a list of species against the IUCN database using genus filtering, exact species matching,
#' and fuzzy species matching. The output includes matched species along with their IUCN Red List category and criteria.
#'
#' @param splist A dataframe or character vector containing species names to be matched.
#' @return A dataframe with the following columns:
#'   - `id`: Row number identifier.
#'   - `submitted_name`: Original species names from the input.
#'   - `matched_species`: Matched species name from the IUCN database (or `---` if not matched).
#'   - `redlist_category`: Red List category of the matched species (or `---` if not available).
#'   - `redlist_criteria`: Red List criteria of the matched species (or `---` if not available).
#'   - `internal_taxon_id`: IUCN taxon identifier (or `NA`).
#' @examplesIf requireNamespace("iucnrdata", quietly = TRUE)
#' iucn_match(c("Panthera uncia", "Cedrela odorata"))
#' @export

iucn_match <- function(splist) {
  # Genus-level matching
  genus_node <- filter_iucn_genus(splist = splist)

  cli::cli_h1("Matching names to IUCN species list")
  # Species-level matching
  ## Exact match
  sp_node_1_processed <- genus_node |>
    species_direct_match()

  # Process unmatched species if necessary
  if (sum(sp_node_1_processed$direct_match_species, na.rm = TRUE) != nrow(genus_node)) {
    sp_node_1_false <- sp_node_1_processed |>
      dplyr::filter(direct_match_species == FALSE)

    sp_node_2_processed <- sp_node_1_false |>
      species_fuzzy_match() |>
      dplyr::select(
        id,
        submitted_name,
        matched_genus,
        matched_species,
        direct_match_species,
        fuzzy_match_species,
        dplyr::everything()
      )
  } else {
    sp_node_2_processed <- tibble::tibble() # Empty tibble if all matched directly
  }

  # Species with exact matches
  sp_node_1_true <- sp_node_1_processed |>
    dplyr::filter(direct_match_species == TRUE)

  # Combine exact matches and fuzzy matches
  output <- dplyr::bind_rows(
    sp_node_1_true,
    sp_node_2_processed
  )

  if (!"fuzzy_match_species" %in% colnames(output)) {
    output <- tibble::add_column(output, fuzzy_match_species = NA)
  }

  total_species <- nrow(output)
  exact_matches <- sum(output$direct_match_species, na.rm = TRUE)
  fuzzy_matches <- sum(output$fuzzy_match_species, na.rm = TRUE)
  unmatched_count <- total_species - exact_matches - fuzzy_matches

  # Generate message
  if (unmatched_count == 0) {
    cli::cli_inform(c(
      "v" = "All species were matched successfully ({exact_matches} exact, {fuzzy_matches} fuzzy)."
    ))
  } else {
    unmatched_splist <- output |>
      dplyr::filter(!direct_match_species & !fuzzy_match_species) |>
      dplyr::pull(submitted_name) |>
      unique()

    cli::cli_inform(c(
      "i" = "{exact_matches} species matched exactly, {fuzzy_matches} matched using fuzzy matching.",
      "!" = "{unmatched_count} species not matched: {.val {unmatched_splist}}"
    ))
  }

  # Join IUCN status and taxonomy info using data.table
  taxon_dt <- data.table::as.data.table(iucnrdata::iucn_taxon)
  taxon_dt[, binomial := dplyr::if_else(!is.na(genus) & !is.na(specificEpithet), paste(genus, specificEpithet), scientificName)]

  threat_dt <- data.table::as.data.table(iucnrdata::iucn_threatstatus)

  threat_summary <- threat_dt[!is.na(threatStatus) & threatStatus != "", .(redlist_category = threatStatus[1]), by = taxonID]

  taxon_sciname <- merge(taxon_dt[, .(species_key = scientificName, taxonID)], threat_summary, by = "taxonID", all.x = TRUE)
  taxon_binomial <- merge(taxon_dt[, .(species_key = binomial, taxonID)], threat_summary, by = "taxonID", all.x = TRUE)

  taxon_info <- unique(data.table::rbindlist(list(taxon_sciname, taxon_binomial)))
  taxon_info[, internal_taxon_id := taxonID]

  output_dt <- data.table::as.data.table(output[, c("id", "submitted_name", "matched_species")])
  res_dt <- merge(output_dt, taxon_info, by.x = "matched_species", by.y = "species_key", all.x = TRUE)
  res_dt <- unique(res_dt, by = c("id", "submitted_name"))

  data.table::setorder(res_dt, id)

  res <- tibble::as_tibble(res_dt) |>
    dplyr::mutate(
      redlist_category = dplyr::if_else(is.na(redlist_category), "---", redlist_category),
      redlist_criteria = "---",
      matched_species = dplyr::if_else(is.na(matched_species), "---", matched_species)
    ) |>
    dplyr::select(id, submitted_name, matched_species, redlist_category, redlist_criteria, internal_taxon_id)

  return(res)
}
