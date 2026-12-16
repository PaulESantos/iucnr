#' Use a personal IUCN species CSV export
#'
#' Validated against the 2026-2 export. Reads global species assessments only.
#' Regional-only, infraspecific and subpopulation records are excluded.
#' Classification comes from taxonomy.csv. Category codes are converted to
#' category names used by the query functions. Synonyms are not imported.
#' The selected source remains active for the current R session.
#' iucn_reset_data() clears cached lookups and restores the GBIF provider.
#' @param directory Extracted export folder with simple_summary.csv, taxonomy.csv and
#'   optionally, common_names.csv from the same release.
#' @param version User-declared release, for example "2026-2".
#' @return Invisibly the declared version, or NULL when resetting.
#' @export
iucn_use_local <- function(directory, version) {
  if (length(version) != 1L || is.na(version) ||
      !grepl("^[0-9]{4}-[1-9][0-9]*$", version)) stop("Expected release YYYY-N.")
  if (length(directory) != 1L || is.na(directory) || !dir.exists(directory))
    stop("Select an extracted CSV directory.")
  read_csv <- function(file, columns) {
    x <- data.table::fread(file = file.path(directory, file),
      colClasses = "character", encoding = "UTF-8", data.table = FALSE)
    if (!all(columns %in% names(x))) stop("Unexpected columns in ", file)
    x
  }
  ranks <- c("kingdom", "phylum", "class", "order", "family", "genus")
  x <- read_csv("simple_summary.csv", c("assessmentId", "internalTaxonId",
    "scientificName", paste0(ranks, "Name"), "speciesName", "infraName",
    "redlistCategory", "scopes"))
  x <- x[grepl("(^|[,;&]) *Global *($|[,;&])", x$scopes) &
    (is.na(x$infraName) | x$infraName == ""), , drop = FALSE]
  taxonomy <- read_csv("taxonomy.csv", c("internalTaxonId", "scientificName",
    paste0(ranks, "Name"), "speciesName", "subpopulationName"))
  taxonomy <- taxonomy[is.na(taxonomy$subpopulationName) |
    taxonomy$subpopulationName == "", , drop=FALSE]
  taxonomy <- unique(taxonomy[c("internalTaxonId", "scientificName", paste0(ranks, "Name"))])
  if (anyDuplicated(taxonomy$internalTaxonId)) stop("Duplicate taxonomy IDs.")
  x <- x[x$internalTaxonId %in% taxonomy$internalTaxonId, , drop=FALSE]
  tax <- taxonomy[match(x$internalTaxonId, taxonomy$internalTaxonId), ]
  if (!identical(x$scientificName, tax$scientificName)) stop("Inconsistent taxonomy.")
  x[paste0(ranks, "Name")] <- tax[paste0(ranks, "Name")]
  required <- x[c("assessmentId", "internalTaxonId", "scientificName",
                  "genusName", "speciesName", "redlistCategory")]
  if (!nrow(x) || anyNA(required) || any(trimws(as.matrix(required)) == "") ||
      anyDuplicated(x$internalTaxonId) || anyDuplicated(x$scientificName))
    stop("Expected complete global species records with unique IDs and names.")
  categories <- c(EX="Extinct", EW="Extinct in the Wild",
    CR="Critically Endangered", EN="Endangered", VU="Vulnerable",
    NT="Near Threatened", LC="Least Concern", DD="Data Deficient",
    NE="Not Evaluated", "LR/nt"="Lower Risk/near threatened",
    "LR/lc"="Lower Risk/least concern", "LR/cd"="Lower Risk/conservation dependent")
  category <- x$redlistCategory
  coded <- category %in% names(categories)
  category[coded] <- categories[category[coded]]
  if (!all(category %in% categories)) stop("Unknown Red List category.")
  tx <- x[c("internalTaxonId", "scientificName", paste0(ranks, "Name"), "speciesName")]
  names(tx) <- c("taxonID", "scientificName", ranks, "specificEpithet")
  status <- data.frame(taxonID=tx$taxonID, threatStatus=category,
    occurrenceStatus=NA_character_, assessmentId=x$assessmentId)
  vn <- NULL
  if (file.exists(file.path(directory, "common_names.csv"))) {
    y <- read_csv("common_names.csv", c("internalTaxonId", "name", "language", "main"))
    if (any(!tolower(y$main) %in% c("true", "false")))
      stop("Invalid preferred-name flag in common_names.csv.")
    y <- y[y$internalTaxonId %in% tx$taxonID, , drop = FALSE]
    vn <- data.frame(taxonID=y$internalTaxonId, vernacularName=y$name,
      language=y$language, isPreferredName=as.logical(y$main))
  }
  iucn_reset_data()
  .pkgenv$local <- list(version=version, iucn_taxon=tx,
    iucn_threatstatus=status, iucn_vernacularname=vn)
  invisible(version)
}

#' @rdname iucn_use_local
#' @export
iucn_reset_data <- function() {
  rm(list=ls(.pkgenv, pattern="^(local$|cached_)"), envir=.pkgenv)
  invisible(NULL)
}

.active_table <- function(key) {
  .iucnr_available()
  if (!is.null(.pkgenv$local)) {
    result <- .pkgenv$local[[key]]
    if (is.null(result)) stop("This query requires common_names.csv.")
    return(result)
  }
  getExportedValue("iucnrdata", key)
}
