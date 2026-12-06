# Get Started with DiatoViz

`DiatoViz` adds diatom silhouettes to `ggplot2` graphs. You can use them
in place of points with
[`geom_diatom_code()`](https://junqueiragaabi.github.io/DiatoViz/reference/geom_diatom_code.md),
or in place of axis labels with
[`element_diatom_code()`](https://junqueiragaabi.github.io/DiatoViz/reference/element_diatom_code.md).

## Install the package

You can install the development version of `DiatoViz` from GitHub:

``` r

if (!require("pak")) install.packages("pak")
pak::pak("junqueiragaabi/DiatoViz")
```

## Common usage

Let’s look at a few common ways to use `DiatoViz`. First, we load the
packages.

``` r

library(DiatoViz)
library(ggplot2)
library(dplyr)
```

### Which diatoms are available?

Each silhouette has an [OMNIDIA](https://omnidia.fr/en/) code.
[`valid_diatom_code()`](https://junqueiragaabi.github.io/DiatoViz/reference/valid_diatom_code.md)
lists all of them:

``` r

valid_diatom_code()
#>  [1] "ALTG" "AVEN" "BPAX" "BRUT" "BVIT" "CAFF" "CAMP" "CBAC" "CCIS" "CCYM"
#> [11] "CHEL" "CHUS" "CJAR" "CLAE" "CNTH" "CPED" "CPLA" "CPRX" "CRCU" "CSIL"
#> [21] "CSOL" "CTPU" "DMES" "DMON" "DOVA" "DTEL" "DTEN" "EBLU" "EEXI" "EINC"
#> [31] "ELBV" "ENMI" "ENNG" "EPEC" "ESLE" "ESOR" "FRHO" "FVAU" "FVUL" "GACU"
#> [41] "GAUG" "GCLA" "GGRA" "GMIN" "GOLI" "GPAR" "GTRU" "GVEN" "GYAC" "HARC"
#> [51] "LNIV" "LVEN" "MCIR" "NBRE" "NCTE" "NDIG" "NDIS" "NHAN" "NLAN" "NLIN"
#> [61] "NMEN" "NRAD" "NREC" "NRHY" "NTPT" "NVIR" "PCLT" "PELG" "PFIB" "PMES"
#> [71] "PMIC" "POBS" "PSBR" "PSCA" "RABB" "RGIB" "RSIN" "SBRE" "SCON" "SEBA"
#> [81] "SGRL" "SHAN" "SLEP" "SPIN" "SPUP" "SSMI" "TAPI" "TFAS" "TFLO"
```

You don’t need to remember the codes:
[`clean_diatom_code()`](https://junqueiragaabi.github.io/DiatoViz/reference/clean_diatom_code.md),
which every `DiatoViz` function calls internally, also understands
scientific names, in any letter case and with spaces or underscores.

``` r

clean_diatom_code(c("CPLA", "cpla", "Cocconeis placentula", "Cocconeis_placentula"))
#> [1] "CPLA" "CPLA" "CPLA" "CPLA"
```

### The data

For this tutorial we use a small dataset taken from the [World Register
of Marine Species (WoRMS)](https://www.marinespecies.org). It holds
taxonomic information on every diatom that has a silhouette in
`DiatoViz`. We built it with the
[worrms](https://docs.ropensci.org/worrms/) package. The simplified
version below looks up one species:

``` r

# install.packages("worrms")
worrms::wm_records_names("Cocconeis placentula", marine_only = FALSE)
```

The full script, `get_worms_data.R`, is in the package’s GitHub
repository. It looks up all species in `diatom_species` at once and
saves the result as a CSV file. You can [download the
CSV](https://raw.githubusercontent.com/junqueiragaabi/DiatoViz/main/vignettes/articles/diatom_worms.csv)
to follow along:

``` r

diatoms <- read.csv("diatom_worms.csv")

glimpse(diatoms)
#> Rows: 89
#> Columns: 13
#> $ code          <chr> "ALTG", "AVEN", "BPAX", "BRUT", "BVIT", "CAMP", "CBAC", …
#> $ species       <chr> "Achnanthes lanceolata", "Amphora veneta", "Bacillaria p…
#> $ aphia_id      <int> 149385, 149532, 558243, 156955, 157068, 149489, 163775, …
#> $ status        <chr> "unassessed", "unaccepted", "unassessed", "unassessed", …
#> $ accepted_name <chr> NA, "Amphora veneta f. veneta", NA, NA, NA, "Caloneis am…
#> $ authority     <chr> "(Brébisson ex Kützing) Grunow, 1880", "Kützing, 1844", …
#> $ year          <int> 1880, 1844, 1901, 1880, 1986, 1894, 1894, 1894, 1990, 19…
#> $ genus         <chr> "Achnanthes", "Amphora", "Bacillaria", "Berkeleya", "Bra…
#> $ family        <chr> "Achnanthaceae", "Catenulaceae", "Bacillariaceae", "Berk…
#> $ order         <chr> "Achnanthales", "Thalassiophysales", "Bacillariales", "N…
#> $ is_marine     <lgl> FALSE, FALSE, TRUE, TRUE, FALSE, TRUE, TRUE, FALSE, FALS…
#> $ is_brackish   <lgl> FALSE, TRUE, FALSE, FALSE, FALSE, TRUE, TRUE, FALSE, FAL…
#> $ is_freshwater <lgl> TRUE, TRUE, TRUE, FALSE, TRUE, TRUE, TRUE, TRUE, TRUE, T…
```

Every row is one species. The columns we use are:

- `code`: the OMNIDIA code,
- `species`: the scientific name,
- `year`: the year the name was published (from its `authority`),
- `genus` and `order`: the genus and the taxonomic order in WoRMS.

### Silhouettes as axis labels

[`element_diatom_code()`](https://junqueiragaabi.github.io/DiatoViz/reference/element_diatom_code.md)
turns axis labels that hold diatom codes into silhouettes. Here is the
oldest species name in each order, ordered by age:

``` r

oldest <- diatoms |>
  group_by(order) |>
  slice_min(year, n = 1, with_ties = FALSE) |>
  ungroup() |>
  mutate(age = as.integer(format(Sys.Date(), "%Y")) - year)

ggplot(oldest, aes(x = reorder(code, -age), y = age)) +
  geom_col(width = 0.6, fill = "#5b8e7d") +
  labs(
    title = "The oldest species name in each diatom order",
    y = "Age of the name (years)",
    caption = "Data: WoRMS (marinespecies.org)"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold"),
    plot.title.position = "plot",
    axis.title.x = element_blank(),
    # this line replaces the diatom codes with their silhouettes
    axis.text.x = element_diatom_code(size = 0.8)
  )
```

![](DiatoViz_files/figure-html/unnamed-chunk-7-1.png)

### Scientific names work too

[`geom_diatom_code()`](https://junqueiragaabi.github.io/DiatoViz/reference/geom_diatom_code.md)
draws a silhouette at each point, in place of a point. It needs the
`diatom_code` aesthetic, and `height` sets the size of the silhouettes
as a fraction of the panel. You can pass scientific names instead of
codes. Here are all *Gomphonema* species in `DiatoViz`, drawn from their
names:

``` r

gomphonema <- diatoms |>
  filter(genus == "Gomphonema") |>
  mutate(
    x = row_number(),
    label = sub("Gomphonema", "G.", species)
  )

ggplot(gomphonema, aes(x = x, y = 1)) +
  geom_diatom_code(aes(diatom_code = species), height = 0.6) +
  geom_text(aes(label = label), y = 0.55, size = 2.6, fontface = "italic") +
  scale_x_continuous(expand = expansion(add = 0.6)) +
  scale_y_continuous(limits = c(0.45, 1.45)) +
  theme_void()
```

![](DiatoViz_files/figure-html/unnamed-chunk-8-1.png)

## Data source

WoRMS Editorial Board (2026). World Register of Marine Species.
Available from <https://www.marinespecies.org>. <doi:10.14284/170>.
