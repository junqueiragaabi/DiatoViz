## code to prepare `diatom_code_abbr_mapping` goes here
## Run from the package root.

load("data/diatom_species.rda")

with_code <- diatom_species[diatom_species$code != "", ]

# every code needs a silhouette in inst/
stopifnot(all(file.exists(file.path("inst", paste0(with_code$code, ".png")))))

diatom_code_abbr_mapping <- c(
  # the codes map to themselves
  stats::setNames(with_code$code, toupper(with_code$code)),
  # scientific names (upper case, "_" instead of spaces) map to the codes
  stats::setNames(with_code$code, toupper(gsub("\\s+", "_", trimws(with_code$species))))
)

stopifnot(!anyDuplicated(names(diatom_code_abbr_mapping)))

usethis::use_data(diatom_code_abbr_mapping, overwrite = TRUE)
