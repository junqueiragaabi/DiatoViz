#' Theme Element for Diatom Silhouettes
#'
#' @description
#' In conjunction with the [ggplot2::theme] system, `element_diatom_code()`
#' enables diatom silhouettes in non-data components of the plot, e.g. axis
#' text. It replaces diatom codes (or scientific names) with their silhouettes.
#'
#' @details The element translates diatom codes into silhouette images and
#'   then lets [ggpath::element_path()] do the drawing.
#' @inheritParams ggpath::element_path
#'
#' @seealso [geom_diatom_code()], and [ggpath::element_path()]
#'   for more information on the other parameters.
#' @return An S7 object of class `element_diatom_code`.
#' @export
#' @examples
#' \donttest{
#' library(DiatoViz)
#' library(ggplot2)
#'
#' codes <- valid_diatom_code()[1:8]
#'
#' df <- data.frame(
#'   abundance = c(12, 30, 5, 18, 22, 9, 15, 27),
#'   species = codes
#' )
#'
#' # silhouettes on the x-axis
#' ggplot(df, aes(x = species, y = abundance)) +
#'   geom_col(width = 0.5) +
#'   theme_minimal() +
#'   theme(axis.text.x = element_diatom_code(size = 0.8))
#'
#' # silhouettes on the y-axis
#' ggplot(df, aes(y = species, x = abundance)) +
#'   geom_col(width = 0.5) +
#'   theme_minimal() +
#'   theme(axis.text.y = element_diatom_code(size = 0.8))
#' }
element_diatom_code <- S7::new_class(
  name = "element_diatom_code",
  package = "DiatoViz",
  parent = ggpath::element_path,
  constructor = function(alpha = 1L,
                         colour = NA_character_,
                         hjust = 0.5,
                         vjust = 0.5,
                         color = NULL,
                         angle = 0,
                         size = 0.5) {
    S7::new_object(
      ggpath::element_path(
        alpha = alpha,
        colour = colour,
        hjust = hjust,
        vjust = vjust,
        color = color,
        angle = angle,
        size = size
      )
    )
  }
)

# Translate the labels (diatom codes) to local paths and let ggpath's
# element_path method do the actual drawing.
S7::method(element_grob, element_diatom_code) <- function(element, label = "", ...) {
  if (is.null(label)) return(ggplot2::zeroGrob())

  diatom_code <- clean_diatom_code(as.character(label), keep_non_matches = FALSE)

  element_grob(
    S7::convert(element, ggpath::element_path),
    label = shape_from_diatom(diatom_code),
    ...
  )
}
