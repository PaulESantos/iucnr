# Package index

## Core IUCN Query Functions

Primary user-facing functions to retrieve conservation statuses and
common names.

- [`get_iucn_status()`](https://paulesantos.github.io/iucnr/reference/get_iucn_status.md)
  **\[experimental\]** : Retrieve Conservation Status of Species
- [`get_iucn_common_name()`](https://paulesantos.github.io/iucnr/reference/get_iucn_common_name.md)
  **\[experimental\]** : Retrieve Vernacular (Common) Names for Species
- [`get_iucn_by_taxonomy()`](https://paulesantos.github.io/iucnr/reference/get_iucn_by_taxonomy.md)
  **\[experimental\]** : Retrieve IUCN Species Data by Taxonomic
  Hierarchy
- [`iucn_match()`](https://paulesantos.github.io/iucnr/reference/iucn_match.md)
  **\[experimental\]** : Perform IUCN species matching at genus and
  species levels

## Genus Filtering & Matching

Functions for exact and fuzzy matching at the genus level.

- [`filter_iucn_genus()`](https://paulesantos.github.io/iucnr/reference/filter_iucn_genus.md)
  **\[experimental\]** : Filter and Match Genera from a Species List
- [`genus_exact_match()`](https://paulesantos.github.io/iucnr/reference/genus_exact_match.md)
  **\[experimental\]** : Exact Genus Match for IUCN Data
- [`genus_fuzzy_match()`](https://paulesantos.github.io/iucnr/reference/genus_fuzzy_match.md)
  **\[experimental\]** : Fuzzy Match Genus Name

## Species Matching Engine

Low-level functions executing exact and fuzzy species matching against
IUCN data.

- [`species_direct_match()`](https://paulesantos.github.io/iucnr/reference/species_direct_match.md)
  : Perform direct species matching against IUCN data
- [`species_fuzzy_match()`](https://paulesantos.github.io/iucnr/reference/species_fuzzy_match.md)
  : Perform fuzzy species matching against IUCN data

## Internal Datasets & Helpers

Bundled genus reference data.

- [`iucn_genus`](https://paulesantos.github.io/iucnr/reference/iucn_genus.md)
  : IUCN Genus Database
