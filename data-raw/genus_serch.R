## code to prepare `genus_serch` dataset goes here
# Check if the package is installed
if (!requireNamespace("iucnrdata", quietly = TRUE)) {
  message("The 'iucnrdata' package is not installed.
          Please install pak::pak('PaulESantos/iucnrdata').")
} else {
  # Load the package and execute the code
  require("iucnrdata")

  # Code to prepare the `genus_serch` dataset
  iucn_df <- iucnrdata::iucn_taxon

  print("The dataset 'iucn_df' has been successfully prepared.")
}

iucn_genus <- iucn_df |>
  dplyr::select(scientific_name = scientificName, genus_name = genus, internal_taxon_id = taxonID) |>
  dplyr::filter(!is.na(genus_name) & genus_name != "") |>
  dplyr::group_by(genus_name) |>
  dplyr::summarise(internal_ids = paste0(unique(internal_taxon_id), collapse = " - "), .groups = "drop")

iucn_genus |>
  usethis::use_data(overwrite = TRUE,
                    compress = "xz",
                    internal = FALSE)
