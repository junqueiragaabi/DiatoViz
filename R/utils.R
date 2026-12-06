#' Output Valid Diatom Codes
#'
#' @description The codes are the abbreviations used by the OMNIDIA software.
#'
#' @export
#' @return A sorted vector of type `"character"`.
#' @examples
#' # List valid diatom codes
#' valid_diatom_code()
valid_diatom_code <- function() {
  sort(unique(unname(DiatoViz::diatom_code_abbr_mapping)))
}


# Extracted from nflreadr/nbaplotR/futebolplotR and slightly modified

#' Standardize Diatom Codes
#'
#' This function standardizes diatom codes. It accepts OMNIDIA codes in any
#' case (e.g. `"cpla"`) as well as scientific names written with spaces or
#' underscores (e.g. `"Cocconeis placentula"` or `"Cocconeis_placentula"`).
#'
#' @param code a character vector of diatom codes or scientific names
#' @param keep_non_matches If `TRUE` (the default) an element of `code` that can't
#'   be matched to any of the internal mapping vectors will be kept as is. Otherwise
#'   it will be replaced with `NA`.
#'
#' @return A character vector with the length of `code` and cleaned diatom codes
#'   if they are included in [`diatom_code_abbr_mapping`].
#'   Non matches may be replaced with `NA` (depending on the value of `keep_non_matches`).
#'   Set `options(DiatoViz.verbose = FALSE)` to silence the warning about non matches.
#' @export
#' @examples
#' clean_diatom_code(c("cpla", "Cocconeis placentula", "XXXX"))
#' clean_diatom_code(c("cpla", "XXXX"), keep_non_matches = FALSE)
clean_diatom_code <- function(code,
                              keep_non_matches = TRUE) {
  stopifnot(is.character(code))

  m <- DiatoViz::diatom_code_abbr_mapping

  key <- gsub("\\s+", "_", toupper(trimws(code)))
  a <- unname(m[key])

  not_found <- is.na(a) & !is.na(code)
  if (any(not_found) && getOption("DiatoViz.verbose", default = interactive())) {
    map <- "DiatoViz::diatom_code_abbr_mapping"
    unmatched <- utils::head(code[not_found], 10)
    cli::cli_warn("Not found in {.code {map}}: {.val {unmatched}}")
  }

  if (isTRUE(keep_non_matches)) a <- ifelse(!is.na(a), a, code)

  a
}


# internal helper that outputs local paths to silhouette files
# (NA where no silhouette exists, so the output always has the input's length)
shape_from_diatom <- function(code) {
  path <- file.path(system.file(package = "DiatoViz"), paste0(code, ".png"))
  path[is.na(code) | !file.exists(path)] <- NA_character_
  path
}
