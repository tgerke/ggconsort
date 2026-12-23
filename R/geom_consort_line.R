#' @rdname geom_consort_legacy
#' @export
geom_consort_line <- function(x, xend, y, yend, ...) {
  lifecycle::deprecate_warn(
    "0.5.0", "geom_consort_line()", "consort_line_add()"
  )
  ggplot2::geom_segment(
    ggplot2::aes(x = x, xend = xend, y = y, yend = yend),
    linewidth = 0.15, linejoin = "mitre", lineend = "butt"
  )
}
