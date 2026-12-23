#' Draw a CONSORT diagram with ggplot2
#'
#' `geom_consort()` draws the boxes, arrows, lines, and stage labels of a
#' `ggconsort` object created with [consort_box_add()] and friends. Add it to
#' `ggplot(<ggconsort object>)`, usually followed by [theme_consort()].
#'
#' @section Layout:
#' The diagram is laid out when it is drawn, because that is when its text
#' can be measured. Boxes are sized to their labels, rows and columns are
#' separated by fixed gaps, and the result is centered in the plot. That
#' gives a row/column diagram a natural size, which [consort_size()] reports and
#' [consort_save()] uses. On a device smaller than the natural size the whole
#' diagram is scaled down to fit, text included, so nothing is clipped.
#'
#' @section Styles:
#' `style` picks a set of defaults, and every other argument overrides one
#' of them.
#'
#' * `"minimal"` (the default): thin dark gray rules, slightly rounded
#'   boxes, roomy padding, and stage labels as bold text in the left margin.
#' * `"classic"`: the look of the official CONSORT and PRISMA templates,
#'   with black square boxes and stage labels in blue rounded badges.
#'
#' | Argument | `"minimal"` | `"classic"` |
#' |---|---|---|
#' | `label_color` | `"#1a1a1a"` | `"black"` |
#' | `label_size` | 10 | 11 |
#' | `label_height` | 1.3 | 1.15 |
#' | `fill` | `"white"` | `"white"` |
#' | `box_color` | `"#404040"` | `"black"` |
#' | `linewidth` | 0.25 | 0.25 |
#' | `box_r` | 0.2 | 0 |
#' | `box_padding` | 0.6 | 0.4 |
#' | `box_width` | 26 | 30 |
#' | `arrow_length` | 1.6 | 2 |
#' | `row_gap`, `col_gap` | 2.2 | 2 |
#'
#' @param style The style to start from, `"minimal"` or `"classic"`. See
#'   "Styles".
#' @param label_color Color of the box label text.
#' @param label_size Size of the label text, in points.
#' @param label_height Line height of the label text, as a multiple of
#'   `label_size`.
#' @param family Font family of the label text. The default (`""`) uses the
#'   device default.
#' @param fill Fill color of the boxes. Individual boxes can override this
#'   with the `fill` argument of [consort_box_add()].
#' @param box_color Color of the box borders, arrows, and lines.
#' @param linewidth Width of the box borders, in the units ggplot2 uses for
#'   `linewidth`. Arrows and lines match it in the `"minimal"` style and are
#'   a little lighter in `"classic"`.
#' @param box_r Corner radius of the boxes. This, `box_padding`, `box_width`,
#'   `row_gap`, and `col_gap` are multiples of `label_size`, so they keep
#'   their proportions when the text size changes.
#' @param box_padding Space between a box's text and its border.
#' @param box_width The widest a box's text may be before it wraps onto
#'   another line. Use `Inf` to never wrap.
#' @param arrow_length Length of the arrow heads, in millimeters.
#' @param row_gap,col_gap The gap between rows, and the smallest gap between
#'   neighboring boxes in a row.
#' @param equal_columns Should all boxes in a column be drawn at the width
#'   of the column's widest box? Columns mirrored about the main column,
#'   such as two study arms, then share a width as well. The official
#'   CONSORT and PRISMA templates use uniform boxes, and so do both styles.
#'
#' @return A ggplot2 layer.
#'
#' @seealso [consort_size()] for the size a diagram needs, and
#'   [consort_alt_text()] for a text alternative.
#'
#' @examples
#' cohorts <- trial_data |>
#'   cohort_start("Assessed for eligibility", id = id) |>
#'   cohort_define(
#'     randomized = .full |> dplyr::filter(!is.na(treatment)),
#'     excluded = dplyr::anti_join(.full, randomized, by = "id")
#'   ) |>
#'   cohort_label(
#'     randomized = "Randomized",
#'     excluded = "Excluded"
#'   )
#'
#' consort <- cohorts |>
#'   consort_box_add(".full", row = 1) |>
#'   consort_box_add("excluded", row = 2, col = "side") |>
#'   consort_box_add("randomized", row = 3) |>
#'   consort_arrow_add(start = ".full", end = "randomized") |>
#'   consort_arrow_add(start = ".full", end = "excluded") |>
#'   consort_stage_add("Enrollment", row = c(1, 3))
#'
#' library(ggplot2)
#' ggplot(consort) +
#'   geom_consort() +
#'   theme_consort()
#'
#' # the look of the official template, with larger text
#' ggplot(consort) +
#'   geom_consort(style = "classic", label_size = 12) +
#'   theme_consort()
#' @export
geom_consort <- function(
  style = "minimal",
  label_color = NULL, label_size = NULL, label_height = NULL, family = NULL,
  fill = NULL, box_color = NULL, linewidth = NULL, box_r = NULL,
  box_padding = NULL, box_width = NULL, arrow_length = NULL,
  row_gap = NULL, col_gap = NULL, equal_columns = NULL
) {
  style <- consort_style(
    style,
    list(
      label_color = label_color, label_size = label_size,
      label_height = label_height, family = family, fill = fill,
      box_color = box_color, linewidth = linewidth, box_r = box_r,
      box_padding = box_padding, box_width = box_width,
      arrow_length = arrow_length, row_gap = row_gap, col_gap = col_gap,
      equal_columns = equal_columns
    )
  )

  ggplot2::layer(
    geom = GeomConsortDiagram,
    stat = "identity",
    position = "identity",
    data = NULL,
    mapping = ggplot2::aes(
      x = .data$x, y = .data$y, xend = .data$xend, yend = .data$yend,
      spec = .data$spec
    ),
    show.legend = FALSE,
    inherit.aes = FALSE,
    params = list(style = style)
  )
}

#' @rdname geom_consort
#' @format NULL
#' @usage NULL
#' @export
GeomConsortDiagram <- ggplot2::ggproto("GeomConsortDiagram", ggplot2::Geom,
  required_aes = c("x", "y"),
  optional_aes = c("xend", "yend", "spec"),
  draw_key = ggplot2::draw_key_blank,
  # the diagram is one grob built from the whole specification, which rides
  # along in a list-column; x and y only exist so that the deprecated x/y
  # layouts can train the plot's scales
  draw_panel = function(data, panel_params, coord, style = consort_style()) {
    spec <- data$spec[[1]]
    if (identical(spec$mode, "coord")) {
      to_npc <- function(x, y) {
        coord$transform(data.frame(x = x, y = y), panel_params)
      }
      boxes <- to_npc(spec$boxes$x, spec$boxes$y)
      spec$boxes$x <- boxes$x
      spec$boxes$y <- boxes$y
      starts <- to_npc(spec$edges$x, spec$edges$y)
      ends <- to_npc(spec$edges$xend, spec$edges$yend)
      spec$edges$x <- starts$x
      spec$edges$y <- starts$y
      spec$edges$xend <- ends$x
      spec$edges$yend <- ends$y
    }
    consort_grob(spec, style)
  }
)
