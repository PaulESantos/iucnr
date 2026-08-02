
<!-- README.md is generated from README.Rmd. Please edit that file -->

# iucnr

<!-- badges: start -->

[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![CRAN
status](https://www.r-pkg.org/badges/version/iucnr)](https://CRAN.R-project.org/package=iucnr)
[![R-CMD-check](https://github.com/PaulESantos/iucnr/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/PaulESantos/iucnr/actions/workflows/R-CMD-check.yaml)
[![Codecov test
coverage](https://codecov.io/gh/PaulESantos/iucnr/graph/badge.svg)](https://app.codecov.io/gh/PaulESantos/iucnr)
[![](http://cranlogs.r-pkg.org/badges/grand-total/iucnr?color=green)](https://cran.r-project.org/package=iucnr)
[![](http://cranlogs.r-pkg.org/badges/last-week/iucnr?color=green)](https://cran.r-project.org/package=iucnr)
<!-- badges: end -->

Welcome to the `iucnr` package, a comprehensive tool designed for
researchers and conservationists to access and analyze data from the
**IUCN Red List of Threatened Species**. This package allows users to
retrieve and integrate taxonomic and vernacular name data, empowering
them to conduct thorough assessments of species status and threats. With
a strong emphasis on enhancing biodiversity research, `iucnr` offers a
user-friendly interface for navigating the extensive datasets available
through the International Union for Conservation of Nature’s Red List of
Threatened Species (IUCN).

The `iucnr` package enables access to Red List data on threatened
species without the need for an internet connection, making it a
valuable resource for evaluating the conservation status of various
species.

While there are other packages available for similar purposes, they
typically require an API key to access the IUCN API, which can be a
barrier for some users.

### Spanish Version

`iucnr`, una herramienta integral diseñada para investigadores y
conservacionistas que buscan acceder y analizar datos de la Lista Roja
de Especies Amenazadas de la IUCN. Este paquete permite a los usuarios
recuperar e integrar información sobre nombres taxonómicos y vernáculos,
facilitando evaluaciones detalladas sobre el estado y las amenazas de
las especies. Con un fuerte enfoque en potenciar la investigación en
biodiversidad, `iucnr` ofrece una interfaz amigable para navegar por los
amplios conjuntos de datos disponibles a través de la Lista Roja de
Especies Amenazadas de la Unión Internacional para la Conservación de la
Naturaleza (IUCN).

El paquete `iucnr` proporciona acceso a los datos de la Lista Roja sobre
especies amenazadas sin necesidad de conexión a internet, convirtiéndose
en un recurso valioso para evaluar el estado de conservación de diversas
especies.

Si bien existen otros paquetes disponibles para objetivos similares,
estos generalmente requieren una clave de API para acceder al API de la
IUCN, lo que puede ser un obstáculo para algunos usuarios.

## Installation

``` r
install.packages("iucnr")
# or
pak::pak("iucnr")
```

Also you can install the `iucnr` package from GitHub using the following
command:

``` r
pak::pak("PaulESantos/iucnr")
```

# Example

- Define a vector of species names

``` r
splist <- c("Panthera uncia",
            "Lynx lynx",
            " Poa annua", 
            "Ara militaris",
            "Zonotrichia capencis",
            "Cyathula coriaceas",
            "Impatiensas confussa" ,
            "Escallonia ressinosa")
splist
[1] "Panthera uncia"       "Lynx lynx"            " Poa annua"          
[4] "Ara militaris"        "Zonotrichia capencis" "Cyathula coriaceas"  
[7] "Impatiensas confussa" "Escallonia ressinosa"
```

- Example usage of the get_iucn_status function This retrieves the
  conservation status for the specified species

``` r

library(iucnr)
get_iucn_status(splist = splist)

── Matching names to IUCN genus list ────────────────────────────────────────────────────────
7 genera matched exactly, 0 genera matched using fuzzy matching. Unmatched input: Impatiensas confussa.

── Matching names to IUCN species list ──────────────────────────────────────────────────────
4 matched exactly, 3 matched using fuzzy matching, and 1 were not matched. Unmatched species: Impatiensas confussa.
[1] "Vulnerable"      "Least Concern"   "Least Concern"   "Vulnerable"      "Least Concern"  
[6] "Vulnerable"      "---"             "Near Threatened"

get_iucn_status(splist = splist, format = "tbl")

── Matching names to IUCN genus list ────────────────────────────────────────────────────────
7 genera matched exactly, 0 genera matched using fuzzy matching. Unmatched input: Impatiensas confussa.

── Matching names to IUCN species list ──────────────────────────────────────────────────────
4 matched exactly, 3 matched using fuzzy matching, and 1 were not matched. Unmatched species: Impatiensas confussa.
# A tibble: 8 × 5
     id submitted_name       matched_species      redlist_category redlist_criteria  
  <int> <chr>                <chr>                <chr>            <chr>             
1     1 Panthera uncia       Panthera uncia       Vulnerable       C1                
2     2 Lynx lynx            Lynx lynx            Least Concern    NA                
3     3 Poa annua            Poa annua            Least Concern    NA                
4     4 Ara militaris        Ara militaris        Vulnerable       A2cd+3cd+4cd      
5     5 Zonotrichia capencis Zonotrichia capensis Least Concern    NA                
6     6 Cyathula coriaceas   Cyathula coriacea    Vulnerable       B1ab(iii)+2ab(iii)
7     7 Impatiensas confussa ---                  ---              NA                
8     8 Escallonia ressinosa Escallonia resinosa  Near Threatened  A3cd   
```

- Example usage of the get_iucn_status function within a tibble This
  creates a tibble and adds a new column with the conservation status of
  each species

``` r
species <- c("Panthera uncia", "Cedrela odorata",
+              "Schinus molle", "Eucaliptus globulus",
+              "Libellula jesseana", "Dendrocygna automnalis", 
+              "Falco sparverius", "Ormosia amazonica", 
+              "Costus scaber", "Baccharis tricuneata")
> 
> species_data <- tibble::tibble(splist = species) |> 
+     dplyr::mutate(iucn_status = get_iucn_status(splist))

── Matching names to IUCN genus list ────────────────────────────────────────────────────────
All input genera were matched successfully. 9 genera matched exactly and 1 genera matched using fuzzy matching.

── Matching names to IUCN species list ──────────────────────────────────────────────────────
6 matched exactly, 2 matched using fuzzy matching, and 2 were not matched. Unmatched species: Costus scaber, Baccharis tricuneata.
> species_data
# A tibble: 10 × 2
   splist                 iucn_status  
   <chr>                  <chr>        
 1 Panthera uncia         Vulnerable   
 2 Cedrela odorata        Vulnerable   
 3 Schinus molle          Least Concern
 4 Eucaliptus globulus    Least Concern
 5 Libellula jesseana     Vulnerable   
 6 Dendrocygna automnalis Least Concern
 7 Falco sparverius       Least Concern
 8 Ormosia amazonica      Least Concern
 9 Costus scaber          ---          
10 Baccharis tricuneata   ---   
```

- Example usage of the get_iucn_common_name function This retrieves the
  vernacular names for the specified species

``` r
get_iucn_common_name(splist = species, format = "tbl")

── Matching names to IUCN genus list ────────────────────────────────────────────────────────
All input genera were matched successfully. 9 genera matched exactly and 1 genera matched using fuzzy matching.

── Matching names to IUCN species list ──────────────────────────────────────────────────────
6 matched exactly, 2 matched using fuzzy matching, and 2 were not matched. Unmatched species: Costus scaber, Baccharis tricuneata.

── Verifying IUCN data for common names. ────────────────────────────────────────────────────
# A tibble: 10 × 4
      id submitted_name         matched_species        common_name                 
   <int> <chr>                  <chr>                  <chr>                       
 1     1 Panthera uncia         Panthera uncia         Snow Leopard                
 2     2 Cedrela odorata        Cedrela odorata        Spanish Cedar               
 3     3 Schinus molle          Schinus molle          False Pepper Tree           
 4     4 Eucaliptus globulus    Eucalyptus globulus    ---                         
 5     5 Libellula jesseana     Libellula jesseana     Purple Skimmer              
 6     6 Dendrocygna automnalis Dendrocygna autumnalis Black-bellied Whistling-duck
 7     7 Falco sparverius       Falco sparverius       American Kestrel            
 8     8 Ormosia amazonica      Ormosia amazonica      ---                         
 9     9 Costus scaber          ---                    ---                         
10    10 Baccharis tricuneata   ---                    ---                         
> 
```

- `get_iucn_status()` -`get_iucn_common_name()`

``` r
species <- c("Panthera uncia", "Cedrela odorata",
+              "Schinus molle", "Eucaliptus globulus",
+              "Libellula jesseana", "Dendrocygna automnalis", 
+              "Falco sparverius", "Ormosia amazonica", 
+              "Costus scaber", "Baccharis tricuneata")
> 
> tibble::tibble(splist = species) |> 
+     dplyr::mutate(iucn_status = get_iucn_status(splist),
+                   iucn_common_name = get_iucn_common_name(splist))

── Matching names to IUCN genus list ────────────────────────────────────────────────────────
All input genera were matched successfully. 9 genera matched exactly and 1 genera matched using fuzzy matching.

── Matching names to IUCN species list ──────────────────────────────────────────────────────
6 matched exactly, 2 matched using fuzzy matching, and 2 were not matched. Unmatched species: Costus scaber, Baccharis tricuneata.

── Matching names to IUCN genus list ────────────────────────────────────────────────────────
All input genera were matched successfully. 9 genera matched exactly and 1 genera matched using fuzzy matching.

── Matching names to IUCN species list ──────────────────────────────────────────────────────
6 matched exactly, 2 matched using fuzzy matching, and 2 were not matched. Unmatched species: Costus scaber, Baccharis tricuneata.

── Verifying IUCN data for common names. ────────────────────────────────────────────────────
# A tibble: 10 × 3
   splist                 iucn_status   iucn_common_name            
   <chr>                  <chr>         <chr>                       
 1 Panthera uncia         Vulnerable    Snow Leopard                
 2 Cedrela odorata        Vulnerable    Spanish Cedar               
 3 Schinus molle          Least Concern False Pepper Tree           
 4 Eucaliptus globulus    Least Concern ---                         
 5 Libellula jesseana     Vulnerable    Purple Skimmer              
 6 Dendrocygna automnalis Least Concern Black-bellied Whistling-duck
 7 Falco sparverius       Least Concern American Kestrel            
 8 Ormosia amazonica      Least Concern ---                         
 9 Costus scaber          ---           ---                         
10 Baccharis tricuneata   ---           --- 
```

### Citation

When using information from the IUCN Red List provided via the
`iucnrdata` package through the `iucnr` package in your research or
projects, please ensure that you properly cite the source in accordance
with IUCN’s citation guidelines.

To cite the IUCN Red List of Threatened Species, use the following
format:

> IUCN. 2026. The IUCN Red List of Threatened Species. Version 2026-1. Data retrieved from GBIF (<https://www.gbif.org/dataset/19491596-35ae-4a91-9a98-85cf505f1bd3>).

For more information, refer to the official [IUCN Red List Citation
Guidelines](https://www.iucnredlist.org/about/citationinfo).
