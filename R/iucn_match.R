#' Perform IUCN species matching at genus and species levels
#'
#' @description
#' `r lifecycle::badge("experimental")`
#'
#' This function matches a list of species against the IUCN database using genus filtering, exact species matching,
#' and fuzzy species matching. The output includes matched species along with their IUCN Red List category and criteria.
#'
#' @param splist A dataframe or character vector containing species names to be matched.
#' @param verbose Logical value indicating whether to print informative messages.
#' Defaults to `getOption("iucnr.verbose", FALSE)`.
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

iucn_match <- function(splist, verbose = getOption("iucnr.verbose", FALSE)) {
  # Normalize input vector for fast lookup
  if (is.data.frame(splist)) {
    raw_splist <- if ("submitted_name" %in% names(splist)) splist$submitted_name else splist[[1]]
  } else {
    raw_splist <- splist
  }

  clean_names <- stringr::str_squish(raw_splist) |>
    stringr::str_trim() |>
    stringr::str_to_sentence()

  taxon_info <- .get_cached_taxon_info()
  input_dt <- data.table::data.table(species_key = clean_names)
  fast_matches <- taxon_info[input_dt, on = .(species_key), mult = "first", nomatch = NULL]

  if (nrow(fast_matches) == length(clean_names)) {
    if (.is_verbose(verbose)) {
      exact_n <- length(clean_names)
      cli::cli_h1("Matching names to IUCN genus list")
      cli::cli_inform(c("v" = "All input genera were matched successfully ({exact_n} exact, 0 fuzzy)."))
      cli::cli_h1("Matching names to IUCN species list")
      cli::cli_inform(c("v" = "All species were matched successfully ({exact_n} exact, 0 fuzzy)."))
    }

    res_dt <- data.table::data.table(
      id = seq_along(clean_names),
      submitted_name = clean_names,
      matched_species = fast_matches$species_key,
      redlist_category = dplyr::if_else(is.na(fast_matches$redlist_category), "---", fast_matches$redlist_category),
      redlist_criteria = "---",
      internal_taxon_id = fast_matches$internal_taxon_id
    )

    return(tibble::as_tibble(res_dt))
  }

  # Genus-level matching fallback
  genus_node <- filter_iucn_genus(splist = splist, verbose = verbose)

  if (.is_verbose(verbose)) {
    cli::cli_h1("Matching names to IUCN species list")
  }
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
  if (.is_verbose(verbose)) {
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
  }

  # Join IUCN status and taxonomy info using data.table
  taxon_info <- .get_cached_taxon_info()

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
