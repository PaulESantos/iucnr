# iucnr 0.0.2

* Updated package compatibility for `iucnrdata` schema (version 2026-1) based on GBIF dataset.
* Added fast in-memory matching and filtering using `data.table`.
* Added support for matching binomial species names (`genus` + `specificEpithet`) and full scientific names (`scientificName`).
* Updated `.onAttach()` startup message with `cli` rules and version/source information.
* Replaced full package imports with selective `@importFrom` to eliminate all namespace conflicts with `tidyverse`.
* Updated copyright year to 2026 across `LICENSE` and `LICENSE.md`.
