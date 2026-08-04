#' Filter and Match Genera from a Species List
#'
#' @description
#' `r lifecycle::badge("experimental")`
#'
#' This function processes a list of species names to match their genera
#' with a database. It first attempts to match genera exactly and then
#' applies fuzzy matching for unmatched cases. The function provides
#' detailed messages about the matching process, including the number of
#' exact matches, fuzzy matches, and unmatched inputs.
#'
#' @param splist A character vector containing the species names to be processed.
#' Each name should include the genus and species (e.g., "Panthera uncia").
#'
#' @param verbose Logical value indicating whether to print informative messages.
#' Defaults to `getOption("iucnr.verbose", FALSE)`.
#'
#' @return A tibble with the following columns:
#' - `submitted_name`: The original species name submitted.
#' - `or_genus_name`: The genus extracted from the submitted name.
#' - `matched_genus`: The genus name that was matched (either exactly or via fuzzy matching).
#' - `direct_match_genus`: A logical value indicating whether the genus was matched exactly.
#' - `fuzzy_match_genus`: A logical value indicating whether the genus was matched using fuzzy matching.
#'
#' If any genera remain unmatched, they will have `NA` in the `matched_genus` column, and both `direct_match_genus` and `fuzzy_match_genus` will be `FALSE` or `NA`.
#'
#' @details
#' The function follows these steps:
#' 1. Preprocess the species list using the helper function `format_df()`.
#' 2. Perform exact genus matching using `genus_exact_match()`.
#' 3. If there are unmatched genera, apply fuzzy matching using `genus_fuzzy_match()`.
#' 4. Combine results from both exact and fuzzy matching into a single tibble.
#' 5. Identify unmatched genera and provide a summary of matching statistics via informative messages.
#' @examplesIf requireNamespace("iucnrdata", quietly = TRUE)
#' filter_iucn_genus(c("Panthera uncia", "Cedrela odorata"))
#' @export
filter_iucn_genus <- function(splist, verbose = getOption("iucnr.verbose", FALSE)) {
  if (.is_verbose(verbose)) {
    cli::cli_h1("Matching names to IUCN genus list")
  }
  # Preprocess the species list
  df <- format_df(splist)

  # Exact genus match
  node_1_processed <- genus_exact_match(df)

  # Process unmatched genera if necessary
  if (sum(node_1_processed$direct_match_genus, na.rm = TRUE) != nrow(df)) {
    node_1_FALSE <- node_1_processed |>
      dplyr::filter(direct_match_genus == FALSE)

    node_2_processed <- genus_fuzzy_match(node_1_FALSE) |>
      dplyr::select(dplyr::all_of(c(
        "id",
        "submitted_name",
        "or_genus_name",
        "matched_genus",
        "fuzzy_match_genus"
      )))
  } else {
    node_2_processed <- tibble::tibble() # Empty tibble if all matched directly
  }

  # Separate successful exact matches
  node_1_TRUE <- node_1_processed |>
    dplyr::filter(direct_match_genus == TRUE)


  # Separate successful fuzzy matches

  if (nrow(node_2_processed) > 0) {
    node_2_TRUE <- node_2_processed |>
      dplyr::filter(fuzzy_match_genus == TRUE)
  } else {
    node_2_TRUE <- tibble::tibble() # Empty tibble if no fuzzy matches
  }

  # Combine results (direct matches, fuzzy matches, and unmatched)
  result <- dplyr::bind_rows(node_1_TRUE, node_2_processed) |>
    dplyr::select(
      id,
      submitted_name,
      or_genus_name,
      matched_genus,
      direct_match_genus,
      dplyr::everything()
    )

  ## solve issue of empty input tibble, and needed to ensure compatilbility
  if (!"fuzzy_match_genus" %in% colnames(result)) {
    result <- tibble::add_column(result, fuzzy_match_genus = NA)
  }

  # Identify unmatched genera
  unmatched <- result |>
    dplyr::filter(is.na(matched_genus) | (direct_match_genus == FALSE &
      fuzzy_match_genus == FALSE))
  # Calculate match statistics
  total_species <- nrow(df)
  exact_matches <- sum(result$direct_match_genus, na.rm = TRUE)
  fuzzy_matches <- sum(result$fuzzy_match_genus, na.rm = TRUE)
  unmatched_count <- nrow(unmatched)

  # Generate informative messages
  if (.is_verbose(verbose)) {
    if (unmatched_count == 0) {
      cli::cli_inform(c(
        "v" = "All input genera were matched successfully ({exact_matches} exact, {fuzzy_matches} fuzzy)."
      ))
    } else {
      unmatched_splist <- unmatched$submitted_name |> unique()
      cli::cli_inform(c(
        "i" = "{exact_matches} genera matched exactly, {fuzzy_matches} matched using fuzzy matching.",
        "!" = "Unmatched input: {.val {unmatched_splist}}"
      ))
    }
  }


  return(result)
}
