# Theme Element for Diatom Silhouettes

In conjunction with the
[ggplot2::theme](https://ggplot2.tidyverse.org/reference/theme.html)
system, `element_diatom_code()` enables diatom silhouettes in non-data
components of the plot, e.g. axis text. It replaces diatom codes (or
scientific names) with their silhouettes.

## Usage

``` r
element_diatom_code(
  alpha = 1L,
  colour = NA_character_,
  hjust = 0.5,
  vjust = 0.5,
  color = NULL,
  angle = 0,
  size = 0.5
)
```

## Arguments

- alpha:

  The alpha channel, i.e. transparency level, as a numerical value
  between 0 and 1. `1L` skips alpha channel modification for more speed.

- colour, color:

  The image will be colorized with this color. Defaults to
  `NA_character_` which means no change of color at all. Use the special
  character `"b/w"` to set it to black and white. For more information
  on valid color names in ggplot2 see
  <https://ggplot2.tidyverse.org/articles/ggplot2-specs.html?q=colour#colour-and-fill>.

- hjust:

  A numeric vector specifying horizontal justification. If specified,
  overrides the `just` setting.

- vjust:

  A numeric vector specifying vertical justification. If specified,
  overrides the `just` setting.

- angle:

  The angle of the element as a numerical value between 0° and 360°.

- size:

  The output grob size as a
  [grid::unit](https://rdrr.io/r/grid/unit.html). If given a numeric,
  `cm` will be applied as unit. Stored in the `image_size` property so
  the inherited text `size` property retains the numeric type required
  by
  [`ggplot2::element_text()`](https://ggplot2.tidyverse.org/reference/element.html).

## Value

An S7 object of class `element_diatom_code`.

## Details

The element translates diatom codes into silhouette images and then lets
[`ggpath::element_path()`](https://mrcaseb.github.io/ggpath/reference/element_path.html)
do the drawing.

## See also

[`geom_diatom_code()`](https://junqueiragaabi.github.io/DiatoViz/reference/geom_diatom_code.md),
and
[`ggpath::element_path()`](https://mrcaseb.github.io/ggpath/reference/element_path.html)
for more information on the other parameters.

## Examples

``` r
# \donttest{
library(DiatoViz)
library(ggplot2)

codes <- valid_diatom_code()[1:8]

df <- data.frame(
  abundance = c(12, 30, 5, 18, 22, 9, 15, 27),
  species = codes
)

# silhouettes on the x-axis
ggplot(df, aes(x = species, y = abundance)) +
  geom_col(width = 0.5) +
  theme_minimal() +
  theme(axis.text.x = element_diatom_code(size = 0.8))


# silhouettes on the y-axis
ggplot(df, aes(y = species, x = abundance)) +
  geom_col(width = 0.5) +
  theme_minimal() +
  theme(axis.text.y = element_diatom_code(size = 0.8))

# }
```
