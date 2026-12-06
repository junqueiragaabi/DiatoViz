# Alternate Diatom Code Mapping

A named character vector mapping alternate diatom identifiers to their
OMNIDIA code. Names are upper case OMNIDIA codes and upper case
scientific names (with underscores instead of spaces); values are the
OMNIDIA codes.

## Usage

``` r
diatom_code_abbr_mapping
```

## Format

A named character vector

- name attribute:

  The "alternate" name.

- value attribute:

  The "correct" OMNIDIA code.

## Examples

``` r
diatom_code_abbr_mapping[c("CPLA", "ALTG", "CAFF")]
#>   CPLA   ALTG   CAFF 
#> "CPLA" "ALTG" "CAFF" 
```
