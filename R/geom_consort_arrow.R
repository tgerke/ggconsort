#' Legacy CONSORT layers
#'
#' @description
#' `r lifecycle::badge("deprecated")`
#'
#' These layers predate [geom_consort()], which draws boxes, arrows, and
#' lines in one layer. They draw from explicit `x`/`y` coordinates only,
#' anchor arrows at box centers, and shift each box by its text
#' justification. For a line in a diagram, use [consort_line_add()].
#'
#' @param label_color,label_size,label_height Color, size (in points), and
#'   line height of the box labels.
#' @param ... For `geom_consort_box()`, additional arguments passed to
#'   `ggtext::geom_richtext()`. Otherwise ignored.
#' @param x,xend,y,yend Coordinates of the line segment drawn by
#'   `geom_consort_line()`.
#'
#' @return A ggplot2 layer or list of layers.
#'
#' @keywords internal
#' @name geom_consort_legacy
NULL

#' @rdname geom_consort_legacy
#' @export
geom_consort_arrow <- function(...) {
  lifecycle::deprecate_warn(
    "0.5.0", "geom_consort_arrow()", "geom_consort()"
  )
  list(
    ggplot2::geom_segment(
      ggplot2::aes(x = .data$x, xend = .data$xend, y = .data$y, yend = .data$yend),
      data = function(d) dplyr::filter(d, .data$type == "arrow"),
      linewidth = 0.15, linejoin = "mitre", lineend = "butt",
      arrow = ggplot2::arrow(length = ggplot2::unit(2, "mm"), type = "closed")
    ),
    ggplot2::geom_segment(
      ggplot2::aes(x = .data$x, xend = .data$xend, y = .data$y, yend = .data$yend),
      data = function(d) dplyr::filter(d, .data$type == "line"),
      linewidth = 0.15
    )
  )
}
