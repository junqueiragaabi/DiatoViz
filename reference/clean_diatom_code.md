# Standardize Diatom Codes

This function standardizes diatom codes. It accepts OMNIDIA codes in any
case (e.g. `"cpla"`) as well as scientific names written with spaces or
underscores (e.g. `"Cocconeis placentula"` or `"Cocconeis_placentula"`).

## Usage

``` r
clean_diatom_code(code, keep_non_matches = TRUE)
```

## Arguments

- code:

  a character vector of diatom codes or scientific names

- keep_non_matches:

  If `TRUE` (the default) an element of `code` that can't be matched to
  any of the internal mapping vectors will be kept as is. Otherwise it
  will be replaced with `NA`.

## Value

A character vector with the length of `code` and cleaned diatom codes if
they are included in
[`diatom_code_abbr_mapping`](https://junqueiragaabi.github.io/DiatoViz/reference/diatom_code_abbr_mapping.md).
Non matches may be replaced with `NA` (depending on the value of
`keep_non_matches`). Set `options(DiatoViz.verbose = FALSE)` to silence
the warning about non matches.

## Examples

``` r
clean_diatom_code(c("cpla", "Cocconeis placentula", "XXXX"))
#> [1] "CPLA" "CPLA" "XXXX"
clean_diatom_code(c("cpla", "XXXX"), keep_non_matches = FALSE)
#> [1] "CPLA" NA    
```
