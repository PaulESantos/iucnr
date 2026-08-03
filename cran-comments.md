## Test environments
* local Windows 11 x64, R 4.6.1
* win-builder (R-devel)

## R CMD check results

0 errors | 0 warnings | 1 note

* NOTE: 'Suggests or Enhances not in mainstream repositories: iucnrdata'.
  `iucnrdata` is hosted on R-Universe (https://paulesantos.r-universe.dev) and correctly specified in `Additional_repositories`. All functions and tests properly guard its usage with `requireNamespace()` and `skip_if_not_installed()`.

* NOTE: 'Found the following (possibly) invalid URLs: https://paulesantos.github.io/iucnr/'.
  This URL is the package documentation site deployed via GitHub Pages from the `docs/` folder on release.

## Method References

There are no published method references describing the algorithms in this package.
The package implements matching tools for taxonomic data provided by `iucnrdata`.
