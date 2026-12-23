#' @export
ggplot.ggconsort_cohort <- function(data = NULL, ...) {
  cli::cli_abort(c(
    "This ggconsort cohort has no diagram elements yet.",
    i = "Add them with {.fn consort_box_add} and {.fn consort_arrow_add}, or
         draw {.fn cohort_exclude} steps with {.fn consort_flow}."
  ))
}

#' @importFrom ggplot2 ggplot
#' @export
ggplot.ggconsort <- function(
  data = NULL,
  mapping = ggplot2::aes(),
  ...,
  environment = parent.frame()
) {
  spec <- consort_spec(data)
  plot_data <- create_consort_data(data)
  # the whole diagram travels with the plot data so geom_consort() can draw
  # it as one grob
  plot_data$spec <- rep(list(spec), nrow(plot_data))

  ggplot2::ggplot(plot_data) +
    ggplot2::coord_cartesian(clip = "off") +
    ggplot2::labs(alt = consort_alt_text(data))
}

#' Minimal theme for CONSORT diagrams
#'
#' A wrapper around [ggplot2::theme_void()] with optional plot margins. A
#' diagram already keeps its borders clear of the plot's edge, so margins
#' are only for extra white space around it.
#'
#' @param margin_h,margin_v Horizontal and vertical plot margins.
#' @param margin_unit Unit of the margins, passed to [ggplot2::margin()].
#'
#' @return A ggplot2 theme object.
#'
#' @examples
#' cohorts <- trial_data |>
#'   cohort_start("Assessed for eligibility", id = id) |>
#'   cohort_define(
#'     randomized = .full |> dplyr::filter(!is.na(treatment))
#'   ) |>
#'   cohort_label(randomized = "Randomized")
#'
#' consort <- cohorts |>
#'   consort_box_add(".full", row = 1) |>
#'   consort_box_add("randomized", row = 2) |>
#'   consort_arrow_add(start = ".full", end = "randomized")
#'
#' library(ggplot2)
#' ggplot(consort) +
#'   geom_consort() +
#'   theme_consort(margin_h = 1, margin_v = 1)
#' @export
theme_consort <- function(margin_h = 0, margin_v = 0, margin_unit = "line") {
  ggplot2::theme_void() +
    ggplot2::theme(
      plot.margin = ggplot2::margin(
        margin_v, margin_h, margin_v, margin_h,
        unit = margin_unit
      )
    )
}

#' Plot a ggconsort object
#'
#' Printing or plotting a `ggconsort` object draws it with [geom_consort()]
#' and [theme_consort()]. `plot()` returns the ggplot, so it can be
#' customized further or passed to [ggplot2::ggsave()].
#'
#' @param x A `ggconsort` object.
#' @param y Unused.
#' @param ... Arguments passed to [geom_consort()], such as `style` or
#'   `label_size`.
#' @param margin_h,margin_v Plot margins, passed to [theme_consort()].
#'
#' @return A ggplot.
#'
#' @examples
#' consort <- trial_data |>
#'   cohort_start("Assessed for eligibility", id = id) |>
#'   cohort_define(randomized = .full |> dplyr::filter(!is.na(treatment))) |>
#'   cohort_label(randomized = "Randomized") |>
#'   consort_box_add(".full", row = 1) |>
#'   consort_box_add("randomized", row = 2) |>
#'   consort_arrow_add(start = ".full", end = "randomized")
#'
#' plot(consort)
#' plot(consort, style = "classic")
#' @export
plot.ggconsort <- function(x, y = NULL, ..., margin_h = 0, margin_v = 0) {
  ggplot(x) +
    geom_consort(...) +
    theme_consort(margin_h = margin_h, margin_v = margin_v)
}

#' @export
print.ggconsort <- function(x, ...) {
  print(plot.ggconsort(x, ...))
  invisible(x)
}

# makes ggsave() work on a ggconsort object directly (#26)
#' @exportS3Method grid::grid.draw
grid.draw.ggconsort <- function(x, recording = TRUE) {
  grid::grid.draw(plot.ggconsort(x), recording = recording)
}
