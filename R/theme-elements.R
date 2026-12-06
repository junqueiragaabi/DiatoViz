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
    obj <- S7::new_object(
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
    add_legacy_classes(obj)
  }
)

# ggplot2 gives its elements the old S3 classes "element_text" and "element"
# and relies on them when combining theme elements (combine_elements() checks
# subclasses with inherits()). Since R 4.6, subclasses from other packages no
# longer get them, so a child such as theme_minimal()'s axis.text.x.bottom
# would replace element_diatom_code() with a plain element_text and the
# silhouettes would disappear. Put the classes back where ggplot2 has them.
add_legacy_classes <- function(obj) {
  cls <- class(obj)
  out <- character()
  for (cl in cls) {
    out <- c(out, cl)
    if (cl %in% c("ggplot2::element_text", "ggplot2::element")) {
      out <- c(out, sub("^ggplot2::", "", cl))
    }
  }
  class(obj) <- unique(out)
  obj
}

# Translate the labels (diatom codes) to silhouettes and draw them.
# We don't call ggpath's element_path method: it searches the call stack for
# "tag" to detect plot tags, and changes the image size whenever any calling
# function contains "tag" (e.g. while rendering with pkgdown), which can make
# the silhouettes disappear.
S7::method(element_grob, element_diatom_code) <- function(element, label = "",
                                                          x = NULL, y = NULL,
                                                          ...) {
  if (is.null(label)) return(ggplot2::zeroGrob())

  diatom_code <- clean_diatom_code(as.character(label), keep_non_matches = FALSE)
  path <- shape_from_diatom(diatom_code)

  n <- length(path)
  hjust <- element@hjust
  vjust <- element@vjust
  if (is.null(x)) x <- rep(hjust, n)
  if (is.null(y)) y <- rep(vjust, n)
  x <- as.numeric(x)
  y <- as.numeric(y)

  grobs <- lapply(seq_len(n), function(i) {
    if (is.na(path[i])) return(grid::nullGrob())
    grid::rasterGrob(
      read_silhouette(path[i], alpha = element@alpha, colour = element@colour),
      vp = grid::viewport(
        x = grid::unit(x[i], "npc"),
        y = grid::unit(y[i], "npc"),
        width = grid::unit(1, "npc"),
        height = grid::unit(1, "npc"),
        angle = element@angle
      ),
      just = c(hjust, vjust),
      name = paste0("diatoviz.grob.", i)
    )
  })

  grid::gTree(
    children = do.call(grid::gList, grobs),
    size = element@image_size,
    cl = "diatoviz_element"
  )
}

# read a silhouette and apply alpha and colour ("b/w" for black and white)
read_silhouette <- function(path, alpha = 1, colour = NA) {
  img <- magick::image_read(path)
  if (length(alpha) == 1 && !is.na(alpha) && alpha < 1) {
    img <- magick::image_fx(img, expression = paste0(alpha, "*a"), channel = "alpha")
  }
  if (length(colour) == 1 && !is.na(colour)) {
    img <- if (colour == "b/w") {
      magick::image_quantize(img, colorspace = "gray")
    } else {
      magick::image_colorize(img, opacity = 100, color = colour)
    }
  }
  img
}

#' @exportS3Method grid::grobHeight
grobHeight.diatoviz_element <- function(x, ...) x$size

#' @exportS3Method grid::grobWidth
grobWidth.diatoviz_element <- function(x, ...) x$size
