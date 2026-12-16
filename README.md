
<!-- README.md is generated from README.Rmd. Please edit that file -->

# iucnr

<!-- badges: start -->

[![Lifecycle:
stable](https://img.shields.io/badge/lifecycle-stable-brightgreen.svg)](https://lifecycle.r-lib.org/articles/stages.html#stable)
[![R-CMD-check](https://github.com/PaulESantos/iucnr/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/PaulESantos/iucnr/actions/workflows/R-CMD-check.yaml)
[![Codecov test
coverage](https://codecov.io/gh/PaulESantos/iucnr/branch/main/graph/badge.svg)](https://app.codecov.io/gh/PaulESantos/iucnr)
[![](https://cranlogs.r-pkg.org/badges/grand-total/iucnr?color=green)](https://cran.r-project.org/package=iucnr)
[![](https://cranlogs.r-pkg.org/badges/last-week/iucnr?color=green)](https://cran.r-project.org/package=iucnr)
<!-- badges: end -->

Welcome to `iucnr`, an R package designed for researchers, ecologists,
and conservationists to query and integrate data from the **IUCN Red
List of Threatened Species** efficiently and offline.

By pairing with the local data provider `iucnrdata`, `iucnr` allows
users to perform exact and fuzzy taxonomic matching for species lists,
retrieve IUCN Red List conservation statuses, and fetch preferred
vernacular (common) names without needing an API key or an active
internet connection.

### VersiÃ³n en EspaÃ±ol

Bienvenido a `iucnr`, un paquete de R diseÃ±ado para investigadores,
ecÃ³logos y conservacionistas que buscan consultar e integrar datos de
la **Lista Roja de Especies Amenazadas de la UICN** de forma eficiente y
sin necesidad de conexiÃ³n a internet.

Al combinarse con el paquete de datos local `iucnrdata`, `iucnr` permite
realizar emparejamientos taxonÃ³micos exactos y aproximados (fuzzy
matching) para listas de especies de **flora y fauna**, obtener
categorÃ­as de conservaciÃ³n de la Lista Roja de la UICN y recuperar
nombres comunes o vernÃ¡culos preferidos sin requerir claves de API.

------------------------------------------------------------------------

## Data source / Fuente de datos

By default, queries use the [GBIF
snapshot](https://doi.org/10.15468/0qnb58) installed through
`iucnrdata`. Check the installed edition with `iucn_data_version(TRUE)`.
MIT covers the code. The GBIF data are licensed under [CC BY
4.0](https://creativecommons.org/licenses/by/4.0/).

La fuente predeterminada es iucnrdata. Para utilizar una descarga
personal 2026-2 con la estructura validada, extrae los CSV y selecciona
la carpeta.

``` r
iucn_use_local("D:/IUCN/2026-2", version = "2026-2")
iucn_data_version(TRUE)
get_iucn_status("Panthera uncia")
get_iucn_by_category("EN")
get_iucn_by_taxonomy(genus = "Panthera")
get_iucn_common_name("Panthera uncia")
iucn_reset_data()
```

Se requieren simple_summary.csv y taxonomy.csv. common_names.csv permite
consultar nombres comunes. Se usan evaluaciones globales de especies.
Los sinónimos y registros infraespecíficos y las subpoblaciones quedan
fuera de esta importación. La coincidencia aproximada usa únicamente los
nombres de la descarga, por lo que debe revisarse, especialmente si es
parcial. La versión es declarada por el usuario. La selección dura la
sesión de R. iucn_reset_data() restaura iucnrdata.

## Provider compatibility

The genus index is derived from the active taxonomy. Older versions of
iucnrdata remain usable when they provide the supported taxonomic
tables. If the provider has no snapshot metadata, iucn_data_version()
returns NA. For personal CSVs, it returns the release supplied to
iucn_use_local(). The detailed is_fresh field is NA because this query
runs offline.

## Installation / InstalaciÃ³n

For the default GBIF provider, install `iucnrdata` from R-Universe:

``` r
install.packages(
  "iucnrdata",
  repos = c("https://paulesantos.r-universe.dev", "https://cloud.r-project.org")
)
```

You can install the development version of `iucnr` from GitHub:

``` r
# install.packages("pak")
pak::pak("PaulESantos/iucnr")
```

------------------------------------------------------------------------

## Examples / Ejemplos de Uso

### 1. Fauna Species / Especies de Fauna

Retrieve the IUCN conservation status and common names for iconic wild
fauna species (mammals, birds, amphibians, reptiles):

``` r
library(iucnr)

fauna <- c(
  "Panthera onca",        # Jaguar
  "Tremarctos ornatus",   # Andean Bear / Oso de anteojos
  "Vultur gryphus",       # Andean Condor
  "Spheniscus humboldti", # Humboldt Penguin
  "Ambystoma mexicanum"  # Axolotl
)

# Retrieve conservation status as a tibble
get_iucn_status(splist = fauna, format = "tbl")
#> # A tibble: 5 × 4
#>      id submitted_name       matched_species      redlist_category     
#>   <int> <chr>                <chr>                <chr>                
#> 1     1 Panthera onca        Panthera onca        Near Threatened      
#> 2     2 Tremarctos ornatus   Tremarctos ornatus   Vulnerable           
#> 3     3 Vultur gryphus       Vultur gryphus       Vulnerable           
#> 4     4 Spheniscus humboldti Spheniscus humboldti Vulnerable           
#> 5     5 Ambystoma mexicanum  Ambystoma mexicanum  Critically Endangered
```

Retrieve common names for the same fauna species:

``` r
get_iucn_common_name(splist = fauna, format = "tbl")
#> # A tibble: 5 × 4
#>      id submitted_name       matched_species      common_name     
#>   <int> <chr>                <chr>                <chr>           
#> 1     1 Panthera onca        Panthera onca        Jaguar          
#> 2     2 Tremarctos ornatus   Tremarctos ornatus   Andean Bear     
#> 3     3 Vultur gryphus       Vultur gryphus       Andean Condor   
#> 4     4 Spheniscus humboldti Spheniscus humboldti Humboldt Penguin
#> 5     5 Ambystoma mexicanum  Ambystoma mexicanum  Axolotl
```

------------------------------------------------------------------------

### 2. Flora Species / Especies de Flora

Retrieve IUCN data for threatened, vulnerable, or key plant species
(trees, palms, high-altitude Andean flora):

``` r
flora <- c(
  "Ceroxylon mequense",     # QuindÃ­o Wax Palm / Palma de cera
  "Swietenia macrophylla",  # Big-leaf Mahogany / Caoba
  "Puya raimondii",        # Queen of the Andes / Titanca
  "Cedrela odorata",       # Spanish Cedar / Cedro amargo
  "Polylepis racemosa"     # Quenoa / QueÃ±ua tree
)

get_iucn_status(splist = flora, format = "tbl")
#> # A tibble: 5 × 4
#>      id submitted_name        matched_species       redlist_category
#>   <int> <chr>                 <chr>                 <chr>           
#> 1     1 Ceroxylon mequense    ---                   ---             
#> 2     2 Swietenia macrophylla Swietenia macrophylla Endangered      
#> 3     3 Puya raimondii        Puya raimondii        Endangered      
#> 4     4 Cedrela odorata       Cedrela odorata       Vulnerable      
#> 5     5 Polylepis racemosa    Polylepis racemosa    Data Deficient
```

------------------------------------------------------------------------

### 3. Handling Typos with Fuzzy Matching / Coincidencia con Errores TipogrÃ¡ficos

`iucnr` automatically resolves typographical errors in species names
using string distance algorithm (`max_dist = 1`):

``` r
splist_typos <- c(
  "Pantera onca",          # Typo in genus: Panthera -> Pantera
  "Puya raimondi",         # Typo in epithet: raimondii -> raimondi
  "Escallonia ressinosa"   # Typo in epithet: resinosa -> ressinosa
)

get_iucn_status(splist = splist_typos, format = "tbl")
#> # A tibble: 3 × 4
#>      id submitted_name       matched_species     redlist_category
#>   <int> <chr>                <chr>               <chr>           
#> 1     1 Pantera onca         Panthera onca       Near Threatened 
#> 2     2 Puya raimondi        Puya raimondii      Endangered      
#> 3     3 Escallonia ressinosa Escallonia resinosa Near Threatened
```

------------------------------------------------------------------------

### 4. Integration with `tidyverse` & `dplyr` workflows

Integrate conservation statuses and common names directly into your data
frame of species occurrences or ecological surveys:

``` r
library(dplyr)
library(tibble)

biodiversity_survey <- tibble(
  species_name = c(
    "Panthera onca",
    "Swietenia macrophylla",
    "Vultur gryphus",
    "Puya raimondii",
    "Tremarctos ornatus"
  ),
  group = c("Fauna", "Flora", "Fauna", "Flora", "Fauna")
)

survey_with_iucn <- biodiversity_survey %>%
  mutate(
    iucn_status = get_iucn_status(species_name, format = "vect"),
    common_name = get_iucn_common_name(species_name, format = "vect")
  )

survey_with_iucn
#> # A tibble: 5 × 4
#>   species_name          group iucn_status     common_name       
#>   <chr>                 <chr> <chr>           <chr>             
#> 1 Panthera onca         Fauna Near Threatened Jaguar            
#> 2 Swietenia macrophylla Flora Endangered      Big Leaf Mahogany 
#> 3 Vultur gryphus        Fauna Vulnerable      Andean Condor     
#> 4 Puya raimondii        Flora Endangered      Queen of the Andes
#> 5 Tremarctos ornatus    Fauna Vulnerable      Andean Bear
```

------------------------------------------------------------------------

## Citation / CitaciÃ³n

Use `citation("iucnr")` for the software and `iucn_data_version(TRUE)`
to identify the source. For the bundled GBIF edition, use
`citation("iucnrdata")` with iucnrdata 0.2.0 or later. Older providers
without release metadata return `NA` for the data version.
