#' ggplot2 Layer for Visualizing Diatom Silhouettes
#'
#' @description This geom is used to plot silhouettes of diatoms instead
#'   of points in a ggplot. It requires x, y aesthetics as well as a valid
#'   diatom code (OMNIDIA) or scientific name. Valid codes can be checked with
#'   [`valid_diatom_code()`].
#'
#' @inheritParams ggplot2::geom_point
#' @section Aesthetics:
#' `geom_diatom_code()` understands the following aesthetics (required aesthetics are in bold):
#' \describe{
#'   \item{**x**}{ - The x-coordinate.}
#'   \item{**y**}{ - The y-coordinate.}
#'   \item{**diatom_code**}{ - The OMNIDIA diatom code (e.g. `"CPLA"`) or the
#'     scientific name (e.g. `"Cocconeis placentula"`). Should be one of
#'     [`valid_diatom_code()`] or [`diatom_species`]`$species`. The function
#'     cleans the input internally by calling [`clean_diatom_code()`].}
#'   \item{`alpha = NULL`}{ - The alpha channel, i.e. transparency level, as a numerical value between 0 and 1.}
#'   \item{`colour = NULL`}{ - The image will be colorized with this colour. Use the special character `"b/w"` to set it to black and white. For more information on valid colour names in ggplot2 see <https://ggplot2.tidyverse.org/articles/ggplot2-specs.html?q=colour#colour-and-fill>}
#'   \item{`angle = 0`}{ - The angle of the image as a numerical value between 0° and 360°.}
#'   \item{`hjust = 0.5`}{ - The horizontal adjustment relative to the given x coordinate. Must be a numerical value between 0 and 1.}
#'   \item{`vjust = 0.5`}{ - The vertical adjustment relative to the given y coordinate. Must be a numerical value between 0 and 1.}
#'   \item{`width = 1.0`}{ - The desired width of the image in `npc` (Normalised Parent Coordinates).
#'                           The default value is set to 1.0 which is *big* but it is necessary
#'                           because all used values are computed relative to the default.
#'                           A typical size is `width = 0.075` (see below examples).}
#'   \item{`height = 1.0`}{ - The desired height of the image in `npc` (Normalised Parent Coordinates).
#'                            The default value is set to 1.0 which is *big* but it is necessary
#'                            because all used values are computed relative to the default.
#'                            A typical size is `height = 0.1` (see below examples).}
#' }
#' @param ... Other arguments passed on to [ggplot2::layer()]. These are
#'   often aesthetics, used to set an aesthetic to a fixed value. See the below
#'   section "Aesthetics" for a full list of possible arguments.
#' @return A ggplot2 layer ([ggplot2::layer()]) that can be added to a plot
#'   created with [ggplot2::ggplot()].
#' @seealso [element_diatom_code()] to replace axis labels with silhouettes.
#' @export
#' @examples
#' \donttest{
#' library(DiatoViz)
#' library(ggplot2)
#'
#' codes <- valid_diatom_code()
#'
#' df <- data.frame(
#'   a = rep(1:5, 2),
#'   b = sort(rep(1:2, 5), decreasing = TRUE),
#'   species = codes[1:10]
#' )
#'
#' # keep alpha == 1 for all diatoms including a "C"
#' matches <- grepl("C", codes[1:10])
#' df$alpha <- ifelse(matches, 1, 0.2)
#' # also set a custom colour for the non "C" diatoms
#' df$colour <- ifelse(matches, NA, "gray")
#'
#' # scatterplot of silhouettes
#' ggplot(df, aes(x = a, y = b)) +
#'   geom_diatom_code(aes(diatom_code = species), height = 0.25) +
#'   geom_label(aes(label = species), nudge_y = -0.35, alpha = 0.5) +
#'   theme_void()
#'
#' # scientific names work as well
#' ggplot(data.frame(x = 1:2, y = 1, sp = c("Cocconeis placentula", "Amphora_veneta"))) +
#'   geom_diatom_code(aes(x = x, y = y, diatom_code = sp), height = 0.4) +
#'   theme_void()
#'
#' # apply alpha and colour via aesthetics from inside the dataset `df`
#' # please note that you have to add scale_alpha_identity() as well as
#' # scale_color_identity() to use the alpha and colour values in your dataset!
#' ggplot(df, aes(x = a, y = b)) +
#'   geom_diatom_code(aes(diatom_code = species, alpha = alpha, colour = colour), height = 0.25) +
#'   geom_label(aes(label = species), nudge_y = -0.35, alpha = 0.5) +
#'   scale_alpha_identity() +
#'   scale_color_identity() +
#'   theme_void()
#'
#' # black and white silhouettes
#' ggplot(df, aes(x = a, y = b)) +
#'   geom_diatom_code(aes(diatom_code = species), height = 0.25, colour = "b/w") +
#'   theme_void()
#' }
geom_diatom_code <- function(mapping = NULL, data = NULL,
                             stat = "identity", position = "identity",
                             ...,
                             na.rm = FALSE,
                             show.legend = FALSE,
                             inherit.aes = TRUE) {

  ggplot2::layer(
    data = data,
    mapping = mapping,
    stat = stat,
    geom = GeomDIATOM,
    position = position,
    show.legend = show.legend,
    inherit.aes = inherit.aes,
    params = list(
      na.rm = na.rm,
      ...
    )
  )
}

#' @rdname DiatoViz-package
#' @export
GeomDIATOM <- ggplot2::ggproto(
  "GeomDIATOM", ggpath::GeomFromPath,
  required_aes = c("x", "y", "diatom_code"),
  draw_panel = function(data, panel_params, coord, na.rm = FALSE) {

    diatom_code <- clean_diatom_code(as.character(data$diatom_code), keep_non_matches = FALSE)

    data$path <- shape_from_diatom(diatom_code)

    ggpath::GeomFromPath$draw_panel(
      data = data,
      panel_params = panel_params,
      coord = coord,
      na.rm = na.rm
    )
  }
)
