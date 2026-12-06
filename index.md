# DiatoViz

`DiatoViz` is an R package developed for diatomists.

The `DiatoViz` package provides a simple function to add silhouettes of
diatoms to plots generated `ggplot2`. Currently, the package contains 89
diatom silhouettes. The silhouettes of diatoms were created using the
[**SHERPA**](https://www.uni-due.de/phykologie/sherpa) software (Kloster
et al. 2014).

## Installation

You can install the development version of `DiatoViz` from
[GitHub](https://github.com/) with R package
[**remotes**](https://cran.r-project.org/package=remotes):

``` r

#install.packages("remotes")
remotes::install_github("junqueiragaabi/DiatoViz")
```

## How does it work?

Diatoms are identified by the abbreviations of the
[**Omnidia**](https://omnidia.fr/en/) software (see
[`valid_diatom_code()`](https://junqueiragaabi.github.io/DiatoViz/reference/valid_diatom_code.md))
or by their scientific name (e.g. `"Cocconeis placentula"`, see
`diatom_species`). The main function
[`geom_diatom_code()`](https://junqueiragaabi.github.io/DiatoViz/reference/geom_diatom_code.md)
draws diatom species shapes. Here you can see some of the diatoms
currently available to plot.

``` r

library(tidyverse)
library(DiatoViz)

diatoms <- DiatoViz::valid_diatom_code()

df_example <- data.frame(
  a = c(rep(1:5, 17),c(1,2,3,4)),
  b = sort(c(rep(1:17, 5), c(0,0,0,0)), decreasing = TRUE),
  species = diatoms) %>%
  slice(1:30)

ggplot(df_example, aes(x = a, y = b)) +
  geom_diatom_code(aes(diatom_code = species), height = 0.1) +
  geom_label(aes(label = species), nudge_y = -0.45) +
  theme_void()+
  theme(plot.margin = margin(15,15,15,15,"pt"))+
  coord_cartesian(clip = "off")
```

![](reference/figures/README-plot-1.png)

Silhouettes can also replace axis labels with the theme element
[`element_diatom_code()`](https://junqueiragaabi.github.io/DiatoViz/reference/element_diatom_code.md):

``` r

df_abundance <- data.frame(
  species = c("ALTG", "AVEN", "CPLA", "GPAR", "NLAN"),
  abundance = c(12, 30, 5, 18, 22)
)

ggplot(df_abundance, aes(x = species, y = abundance)) +
  geom_col(width = 0.6, fill = "#5b8e7d") +
  theme_minimal() +
  theme(axis.text.x = element_diatom_code(size = 1))
```

![](reference/figures/README-axis-1.png)

## 🧡 Contribution

Can’t find the diatom you want?

Contributions to `DiatoViz` package are welcome!

Please contact [Gabriela Junqueira](mailto:mgjn.junqueira@gmail.com) or
submit a pull request.

## Credits

We extend our gratitude to [Sebastian Carl](https://github.com/mrcaseb)
for his creation of the nflplotR and nbaplotR packages, which played a
crucial role in shaping `DiatoViz`.

## References

Kloster M., Kauer G. & Beszteri B. (2014): SHERPA: an image segmentation
and outline feature extraction tool for diatoms and other objects. BMC
Bioinformatics 15:218.
