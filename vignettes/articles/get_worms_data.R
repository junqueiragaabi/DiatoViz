# Builds `diatom_worms.csv`, the small dataset used in the "Get Started"
# article. It looks up every DiatoViz species in WoRMS (World Register of
# Marine Species, https://www.marinespecies.org) with the worrms package.
#
# Run from the package root:
#   source("vignettes/articles/get_worms_data.R")

library(DiatoViz)

species <- DiatoViz::diatom_species
species <- species[species$code != "", ]
species$name <- gsub("_", " ", species$species)

# WoRMS can return several records for one name (homonyms, varieties, ...).
# Keep the species-rank record with exactly this name, preferring
# "accepted" over "unaccepted" over any other status and, among homonyms,
# the oldest name (later homonyms are usually other concepts).
year_of <- function(authority) {
  suppressWarnings(as.integer(sub(".*?([0-9]{4}).*", "\\1", authority, perl = TRUE)))
}

pick_record <- function(r, name) {
  if (is.null(r) || nrow(r) == 0) return(NULL)
  r <- as.data.frame(r)
  same <- r[r$scientificname == name & r$rank == "Species", ]
  if (nrow(same) > 0) r <- same
  # "sensu ..." records are misapplied names
  not_sensu <- r[!grepl("^sensu", r$authority), ]
  if (nrow(not_sensu) > 0) r <- not_sensu
  priority <- match(r$status, c("accepted", "unaccepted"), nomatch = 3)
  r[order(priority, year_of(r$authority)), ][1, ]
}

# exact name match, in batches of 50 (the WoRMS API limit)
lookup_exact <- function(names) {
  batches <- split(names, ceiling(seq_along(names) / 50))
  out <- lapply(batches, function(b) {
    res <- worrms::wm_records_names(b, marine_only = FALSE)
    Map(pick_record, res, b)
  })
  stats::setNames(unlist(out, recursive = FALSE), names)
}

# fuzzy match (taxamatch) for the names WoRMS does not know exactly
lookup_fuzzy <- function(name) {
  r <- tryCatch(
    worrms::wm_records_taxamatch(name, marine_only = FALSE)[[1]],
    error = function(e) NULL
  )
  pick_record(r, name)
}

records <- lookup_exact(species$name)
for (n in names(records)[vapply(records, is.null, logical(1))]) {
  records[[n]] <- lookup_fuzzy(n)
}

unmatched <- names(records)[vapply(records, is.null, logical(1))]
if (length(unmatched)) message("Not found in WoRMS: ", paste(unmatched, collapse = ", "))

found <- species[!species$name %in% unmatched, ]
cols <- c("AphiaID", "status", "valid_name", "authority", "genus", "family",
          "order", "isMarine", "isBrackish", "isFreshwater")
rec <- do.call(rbind, lapply(records[found$name], function(r) r[, cols]))

diatom_worms <- data.frame(
  code          = found$code,
  species       = found$name,
  aphia_id      = rec$AphiaID,
  status        = rec$status,
  # only names assessed by WoRMS point to a reliable accepted name
  accepted_name = ifelse(rec$status %in% c("accepted", "unaccepted"), rec$valid_name, NA),
  authority     = rec$authority,
  # year the name was described (first four digit number of the authority)
  year          = year_of(rec$authority),
  genus         = rec$genus,
  family        = rec$family,
  order         = rec$order,
  is_marine     = rec$isMarine %in% 1,
  is_brackish   = rec$isBrackish %in% 1,
  is_freshwater = rec$isFreshwater %in% 1
)

utils::write.csv(
  diatom_worms,
  "vignettes/articles/diatom_worms.csv",
  row.names = FALSE,
  fileEncoding = "UTF-8"
)
