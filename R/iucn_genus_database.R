#' IUCN Genus Database
#'
#' The `iucn_genus` dataset is part of the `iucnr` package and contains information on the genera
#' of various species listed in the **IUCN Red List of Threatened Species**. Each genus is associated
#' with one or more internal identifiers corresponding to its listings within the IUCN database.
#'
#' @format A tibble with 22,813 rows and 2 columns:
#' \describe{
#'   \item{genus_name}{Character. The name of the genus.}
#'   \item{internal_ids}{Character. A string of internal IUCN identifiers for each genus,
#'   separated by " - " when multiple identifiers are present.}
#' }
#'
#' @details
#' This dataset provides a comprehensive reference for genus-level classifications in the
#' IUCN database, facilitating taxonomic analyses and cross-referencing with other species
#' data. The `internal_ids` column can include multiple identifiers, representing various
#' listings for the same genus within the IUCN records.
#'
#' @source IUCN Red List of Threatened Species
"iucn_genus"
