#' Perform fuzzy species matching against IUCN data
#'
#' This function matches a dataframe of species names (`submitted_name`) to the IUCN database using fuzzy string matching.
#' It returns a dataframe with matched and unmatched entries, including additional details on the matching process.
#'
#' @param df A dataframe containing species names in the column `submitted_name` and their matched genera in `matched_genus`.
#' @return A dataframe with the original input, matched species names, fuzzy string distances, and match status.
#' @examplesIf requireNamespace("iucnrdata", quietly = TRUE)
#' df <- filter_iucn_genus("Panthera uncia")
#' species_fuzzy_match(df)
#' @export
species_fuzzy_match <- function(df) {
  taxon_dt <- data.table::as.data.table(iucnrdata::iucn_taxon)
  valid_genera <- unique(df$matched_genus[!is.na(df$matched_genus)])

  splist_genus_dt <- taxon_dt[genus %in% valid_genera]
  splist_genus_dt[, binomial := dplyr::if_else(!is.na(genus) & !is.na(specificEpithet), paste(genus, specificEpithet), scientificName)]
  splist_genus_dt[, species_match_name := binomial]

  splist_genus <- tibble::as_tibble(splist_genus_dt[, .(genus, species_match_name)]) |> dplyr::distinct()

  unique_submitted <- df |>
    dplyr::select(submitted_name, matched_genus) |>
    dplyr::distinct()

  sp_matched_temp_unique <- unique_submitted |>
    fuzzyjoin::stringdist_left_join(
      splist_genus,
      by = c("submitted_name" = "species_match_name"),
      max_dist = 1,
      distance_col = "fuzzy_sp_dist"
    ) |>
    dplyr::select(submitted_name, matched_genus, species_match_name, fuzzy_sp_dist) |>
    dplyr::mutate(matched_species = species_match_name) |>
    dplyr::group_by(submitted_name) |>
    dplyr::filter(fuzzy_sp_dist == min(fuzzy_sp_dist)) |>
    dplyr::ungroup()

  if (sp_matched_temp_unique |> dplyr::group_by(submitted_name) |> dplyr::filter(dplyr::n() > 1) |> nrow() > 0) {
    cli::cli_warn(c(
      "Multiple fuzzy species matches detected.",
      "i" = "Proceeding with the first match per species. Please review ambiguous entries."
    ))
  }

  matched_unique <- sp_matched_temp_unique |>
    dplyr::group_by(submitted_name) |>
    dplyr::slice_head(n = 1) |>
    dplyr::ungroup()

  df_dt <- data.table::as.data.table(df)
  if ("matched_species" %in% names(df_dt)) df_dt[, matched_species := NULL]

  matched_unique_dt <- data.table::as.data.table(matched_unique[!is.na(matched_unique$matched_species), ])

  if (nrow(matched_unique_dt) > 0) {
    matched <- df_dt[submitted_name %in% matched_unique_dt$submitted_name]
    matched <- merge(matched, matched_unique_dt[, .(submitted_name, matched_species, fuzzy_sp_dist)], by = "submitted_name", all.x = TRUE)
    matched[, fuzzy_match_species := TRUE]
  } else {
    matched <- df_dt[0]
  }

  unmatched <- df_dt[!submitted_name %in% matched_unique_dt$submitted_name]
  if (nrow(unmatched) > 0) {
    if (!"matched_species" %in% names(unmatched)) unmatched[, matched_species := as.character(NA)]
    if (!"fuzzy_sp_dist" %in% names(unmatched)) unmatched[, fuzzy_sp_dist := as.numeric(NA)]
    unmatched[, fuzzy_match_species := FALSE]
  }

  combined <- data.table::rbindlist(list(matched, unmatched), use.names = TRUE, fill = TRUE)
  if ("id" %in% names(combined)) {
    data.table::setorder(combined, id)
  }

  res <- tibble::as_tibble(combined) |>
    dplyr::relocate(fuzzy_match_species, .after = dplyr::last_col())

  return(res)
}



#' Perform direct species matching against IUCN data
#'
#' This function matches species names (`submitted_name`) from the input dataframe directly to the IUCN species list.
#' It identifies matches and non-matches based on exact string comparison, and returns a dataframe with match status
#' and relevant columns.
#'
#' @param df A dataframe containing species names in the column `submitted_name` and their matched genera in `matched_genus`.
#' @return A dataframe that includes:
#'   - `submitted_name`: Original species names from the input.
#'   - `matched_genus`: The genus matched from the input.
#'   - `matched_species`: The species name matched directly in the IUCN dataset.
#'   - `direct_match_species`: Boolean indicating whether the species was directly matched (`TRUE`) or not (`FALSE`).
#' @examplesIf requireNamespace("iucnrdata", quietly = TRUE)
#' df <- filter_iucn_genus("Panthera uncia")
#' species_direct_match(df)
#' @export
species_direct_match <- function(df) {
  taxon_dt <- data.table::as.data.table(iucnrdata::iucn_taxon)
  valid_genera <- unique(df$matched_genus[!is.na(df$matched_genus)])
  splist_genus <- taxon_dt[genus %in% valid_genera]
  splist_genus[, binomial := dplyr::if_else(!is.na(genus) & !is.na(specificEpithet), paste(genus, specificEpithet), scientificName)]

  df_dt <- data.table::as.data.table(df)

  matched_scinames <- splist_genus[scientificName %in% df_dt$submitted_name, .(submitted_name = scientificName, matched_species = scientificName)]
  matched_binomials <- splist_genus[binomial %in% df_dt$submitted_name, .(submitted_name = binomial, matched_species = binomial)]

  all_matched_lookup <- unique(data.table::rbindlist(list(matched_scinames, matched_binomials)))

  matched_df <- df_dt[submitted_name %in% all_matched_lookup$submitted_name]
  if (nrow(matched_df) > 0) {
    matched_df <- merge(matched_df, all_matched_lookup, by = "submitted_name", all.x = TRUE)
    matched_df <- unique(matched_df, by = c("id", "submitted_name"))
    matched_df[, direct_match_species := TRUE]
  } else {
    matched_df <- df_dt[0]
  }

  unmatched_df <- df_dt[!submitted_name %in% all_matched_lookup$submitted_name]
  if (nrow(unmatched_df) > 0) {
    unmatched_df[, matched_species := as.character(NA)]
    unmatched_df[, direct_match_species := FALSE]
  } else {
    unmatched_df <- df_dt[0]
  }

  combined <- data.table::rbindlist(list(matched_df, unmatched_df), use.names = TRUE, fill = TRUE)
  if ("id" %in% names(combined)) {
    data.table::setorder(combined, id)
  }

  res <- tibble::as_tibble(combined) |>
    dplyr::select(
      id,
      submitted_name,
      matched_genus,
      matched_species,
      direct_match_species,
      direct_match_genus,
      dplyr::any_of("fuzzy_match_genus")
    )

  return(res)
}
