#' Alternate Diatom Code Mapping
#'
#' A named character vector mapping alternate diatom identifiers to their
#' OMNIDIA code. Names are upper case OMNIDIA codes and upper case scientific
#' names (with underscores instead of spaces); values are the OMNIDIA codes.
#'
#' @examples
#' diatom_code_abbr_mapping[c("CPLA", "ALTG", "CAFF")]
#'
#' @format A named character vector
#' \describe{
#'   \item{name attribute}{The "alternate" name.}
#'   \item{value attribute}{The "correct" OMNIDIA code.}
#' }
"diatom_code_abbr_mapping"


#' Diatom Species
#'
#' Diatom species, their genus and, where a silhouette is available, their
#' OMNIDIA code.
#'
#' @format A data frame with 145 rows and 3 columns:
#' \describe{
#'   \item{species}{Scientific name, genus and epithet separated by `"_"`.}
#'   \item{code}{OMNIDIA code. Empty (`""`) if the package has no silhouette for the species.}
#'   \item{Genus}{Genus name.}
#' }
#' @examples
#' head(diatom_species)
"diatom_species"
