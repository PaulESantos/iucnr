#' @title Exact Genus Match for IUCN Data
#' @description
#' `r lifecycle::badge("experimental")`
#'
#' Matches the genus names from a given tibble to a reference IUCN
#'  genus dataset and returns a tibble with the matching status.
#'
#' @param df A tibble, result of internal function `format_df`.
#' @return A tibble with the following columns:
#' \describe{
#' \item{submitted_name}{Original submitted name from the input tibble.}
#'   \item{or_genus_name}{Original genus name from the input tibble.}
#'   \item{matched_genus}{Matched genus name from the IUCN reference dataset, or `NA` if no match was found.}
#'   \item{direct_match_genus}{Logical column indicating whether the genus was successfully matched (`TRUE`) or not (`FALSE`).}
#' }
#' @details
#' The function:
#' - Matches the genus names in `or_genus_name` to the IUCN genus dataset
#' (`iucnr::iucn_genus`).
#' - Combines matched and unmatched rows, adding a boolean indicator
#' column (`direct_match_genus`) to show match status.
#'
#' The reference dataset `iucnr::iucn_genus` is an internal dataset included
#' in the `iucrn` package.
#' @examplesIf requireNamespace("iucnrdata", quietly = TRUE)
#' df <- iucnr:::format_df(c("Panthera uncia", "Cedrela odorata"))
#' genus_exact_match(df)
#' @export
genus_exact_match <- function(df) {
  iucn_genus_dt <- data.table::as.data.table(iucnr::iucn_genus)

  assertthat::assert_that(all(c('or_genus_name') %in% colnames(df)))

  if (!'matched_genus' %in% colnames(df)) {
    df$matched_genus <- as.character(NA)
  }

  df_dt <- data.table::as.data.table(df)

  matched_names <- unique(iucn_genus_dt[genus_name %in% df_dt$or_genus_name]$genus_name)

  matched <- df_dt[or_genus_name %in% matched_names]
  if (nrow(matched) > 0) {
    matched[, matched_genus := or_genus_name]
    matched[, direct_match_genus := TRUE]
  } else {
    matched <- df_dt[0]
  }

  unmatched <- df_dt[!or_genus_name %in% matched_names]
  if (nrow(unmatched) > 0) {
    unmatched[, direct_match_genus := FALSE]
  } else {
    unmatched <- df_dt[0]
  }

  combined <- data.table::rbindlist(list(matched, unmatched), use.names = TRUE, fill = TRUE)
  if ("id" %in% names(combined)) {
    data.table::setorder(combined, id)
  }

  res <- tibble::as_tibble(combined) |>
    dplyr::relocate(c('or_genus_name', 'matched_genus'))

  return(res)
}



#' Fuzzy Match Genus Name
#'
#' @description
#' `r lifecycle::badge("experimental")`
#'
#' Tries to fuzzy match the genus name from the input dataset to the
#' IUCN genus list (`iucnr::iucn_genus`).
#' Uses `fuzzyjoin::stringdist_left_join()` for approximate string matching,
#' allowing for minor differences in the genus names.
#'
#' @details
#' The function handles cases where the genus name in the input data differs
#' slightly (e.g., due to typos). It assigns the closest match based on string
#' distance (with a maximum distance of 1) and identifies unmatched entries.
#' For genera with multiple fuzzy matches, the function issues a warning,
#' saves the ambiguous matches to a CSV file, and proceeds by selecting the
#' first match. The user is advised to manually curate these ambiguous
#' cases and re-run the function if necessary.
#'
#' @param df A `tibble` resulting of apliying function `genus_exact_match`.
#'
#' @return
#' Returns a `tibble` with aditional columns with information aboout fuzzy matching:
#'
#' - `matched_genus`: Contains the matched genus name (if a match was found) or `NA` otherwise.
#' - `fuzzy_match_genus`: Logical column indicating whether the genus was successfully matched (`TRUE`) or not (`FALSE`).
#' - `fuzzy_genus_dist`: The string distance between the original and matched genus names (only for matched rows).
#'
#'
#' @examples
#' # Example input tibble
#'
#' df <- tibble::tibble(
#'   submitted_name = c("Panthera uncia", "Lynx lynx", "Ara militaris",
#'                      "Zonotrichia capencis", "Cyathula coriaceas", "Impatienss confussa"),
#'   or_genus_name = c("Panthera", "Lynx", "Ara", "Zonotrichia", "Cyathula", "Impatienss")
#' )
#'
#' # Exact match
#' node_1_processed <- genus_exact_match(df)
#'
#' # Fuzzy matching
#'
#' node_1_FALSE <- node_1_processed |>
#' dplyr::filter(direct_match_genus == FALSE)
#'
#' node_2_processed <- genus_fuzzy_match(node_1_FALSE)
#'
#' print(node_2_processed)
#'
#' @export
genus_fuzzy_match <- function(df) {
  assertthat::assert_that(all(c('or_genus_name') %in% colnames(df)))

  if ('fuzzy_genus_dist' %in% colnames(df)) {
    df <- df |>
      dplyr::mutate(fuzzy_genus_dist = NULL)
  }
  genera_list <- iucnr::iucn_genus

  unique_genera <- df |>
    dplyr::select(or_genus_name) |>
    dplyr::distinct()

  matched_temp_unique <- unique_genera |>
    fuzzyjoin::stringdist_left_join(genera_list,
                                    by = c('or_genus_name' = 'genus_name'),
                                    max_dist = 1,
                                    distance_col = 'fuzzy_genus_dist') |>
    dplyr::mutate(matched_genus = genus_name) |>
    dplyr::group_by(or_genus_name) |>
    dplyr::filter(fuzzy_genus_dist == min(fuzzy_genus_dist)) |>
    dplyr::ungroup()

  if (matched_temp_unique |> dplyr::group_by(or_genus_name) |> dplyr::filter(dplyr::n() > 1) |> nrow() > 0) {
    cli::cli_warn(c(
      "Multiple fuzzy genus matches detected.",
      "i" = "Proceeding with the first match per genus. Please review ambiguous entries."
    ))
  }

  matched_unique <- matched_temp_unique |>
    dplyr::group_by(or_genus_name) |>
    dplyr::slice_head(n = 1) |>
    dplyr::ungroup()

  df_dt <- data.table::as.data.table(df)
  if ("matched_genus" %in% names(df_dt)) df_dt[, matched_genus := NULL]
  matched_unique_dt <- data.table::as.data.table(matched_unique[!is.na(matched_unique$matched_genus), ])

  if (nrow(matched_unique_dt) > 0) {
    matched <- df_dt[or_genus_name %in% matched_unique_dt$or_genus_name]
    matched <- merge(matched, matched_unique_dt[, .(or_genus_name, matched_genus, fuzzy_genus_dist)], by = "or_genus_name", all.x = TRUE)
    matched[, fuzzy_match_genus := TRUE]
  } else {
    matched <- df_dt[0]
  }

  unmatched <- df_dt[!or_genus_name %in% matched_unique_dt$or_genus_name]
  if (nrow(unmatched) > 0) {
    if (!"matched_genus" %in% names(unmatched)) unmatched[, matched_genus := as.character(NA)]
    if (!"fuzzy_genus_dist" %in% names(unmatched)) unmatched[, fuzzy_genus_dist := as.numeric(NA)]
    unmatched[, fuzzy_match_genus := FALSE]
  }

  combined <- data.table::rbindlist(list(matched, unmatched), use.names = TRUE, fill = TRUE)
  if ("id" %in% names(combined)) {
    data.table::setorder(combined, id)
  }

  res <- tibble::as_tibble(combined) |>
    dplyr::arrange(or_genus_name) |>
    dplyr::relocate(c(submitted_name, matched_genus, or_genus_name))

  return(res)
}
