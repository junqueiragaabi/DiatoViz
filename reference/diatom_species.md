# Diatom Species

Diatom species, their genus and, where a silhouette is available, their
OMNIDIA code.

## Usage

``` r
diatom_species
```

## Format

A data frame with 145 rows and 3 columns:

- species:

  Scientific name, genus and epithet separated by `"_"`.

- code:

  OMNIDIA code. Empty (`""`) if the package has no silhouette for the
  species.

- Genus:

  Genus name.

## Examples

``` r
head(diatom_species)
#> # A tibble: 6 × 3
#>   species                       code   Genus     
#>   <chr>                         <chr>  <chr>     
#> 1 Achnanthes_delicatula         ""     Achnanthes
#> 2 Achnanthes_lanceolata         "ALTG" Achnanthes
#> 3 Achnanthes_linkei             ""     Achnanthes
#> 4 Achnanthes_pseudogroenlandica ""     Achnanthes
#> 5 Achnanthes_saxonica           ""     Achnanthes
#> 6 Amphora_equalis               ""     Amphora   
```
