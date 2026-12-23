#' The size a CONSORT diagram needs
#'
#' A row/column diagram has a natural size: the width and height at which
#' its text is drawn at `label_size`, with every gap as specified.
#' `consort_size()` reports it, so a figure can be made exactly as large as
#' its content instead of by trial and error. `consort_save()` saves a
#' diagram at that size.
#'
#' A diagram drawn smaller than its natural size is scaled down to fit, and
#' one drawn larger is centered in the extra space, so these sizes are a
#' starting point, not a constraint.
#'
#' Text is measured on a PDF device. Other devices measure the same text
#' slightly differently, so the diagram can come out a percent or two
#' smaller than `label_size` there.
#'
#' @param x A `ggconsort` object, or a ggplot made from one with
#'   [geom_consort()]. Give the ggplot when it has a title, a caption, plot
#'   margins, or styling: they all count toward the size.
#' @param ... For a `ggconsort` object, arguments passed to
#'   [geom_consort()], such as `style` or `label_size`. For
#'   `consort_save()`, arguments passed to [ggplot2::ggsave()].
#'
#' @return `consort_size()` returns a named numeric vector with `width` and
#'   `height`, in inches. `consort_save()` returns the file name, invisibly.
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
#' consort_size(consort)
#' consort_size(consort, label_size = 14)
#'
#' # in Quarto or R Markdown, size the chunk to the diagram:
#' # ```{r}
#' # #| fig-width: !expr consort_size(consort)[["width"]]
#' # #| fig-height: !expr consort_size(consort)[["height"]]
#' # consort
#' # ```
#'
#' file <- tempfile(fileext = ".pdf")
#' consort_save(file, consort)
#' unlink(file)
#' @export
consort_size <- function(x, ...) {
  plot <- as_consort_plot(x, ...)
  layer <- consort_layer(plot)
  spec <- plot$data$spec[[1]]
  if (!identical(spec$mode, "grid")) {
    cli::cli_abort(
      "Only row/column diagrams have a natural size. This one places its
      boxes at {.arg x}/{.arg y} coordinates."
    )
  }

  size <- with_measuring_device({
    layout <- consort_layout_grid(spec, layer$geom_params$style)
    table <- ggplot2::ggplotGrob(plot)
    fixed <- function(units, convert) {
      absolute <- grid::unitType(units) != "null"
      sum(convert(units[absolute], "inches", valueOnly = TRUE))
    }
    c(
      width = layout$width + fixed(table$widths, grid::convertWidth),
      height = layout$height + fixed(table$heights, grid::convertHeight)
    )
  })
  # rounded up, so the diagram never has to shrink to fit its own size
  ceiling(size * 100) / 100
}

#' @rdname consort_size
#' @param filename File to create. The extension picks the device, as in
#'   [ggplot2::ggsave()].
#' @param width,height Size of the figure, in inches. Whichever is left out
#'   comes from `consort_size()`.
#' @export
consort_save <- function(filename, x, width = NULL, height = NULL, ...) {
  plot <- as_consort_plot(x)
  if (is.null(width) || is.null(height)) {
    size <- consort_size(plot)
    width <- width %||% size[["width"]]
    height <- height %||% size[["height"]]
  }
  ggplot2::ggsave(filename, plot, width = width, height = height, ...)
  invisible(filename)
}

as_consort_plot <- function(x, ..., call = rlang::caller_env()) {
  if (inherits(x, "ggconsort")) {
    return(plot.ggconsort(x, ...))
  }
  if (!inherits(x, "ggplot")) {
    cli::cli_abort(
      "{.arg x} must be a ggconsort object or a ggplot made from one, not
      {.obj_type_friendly {x}}.",
      call = call
    )
  }
  rlang::check_dots_empty(call = call)
  consort_layer(x, call = call)
  x
}

consort_layer <- function(plot, call = rlang::caller_env()) {
  is_consort <- vapply(
    plot$layers,
    function(layer) inherits(layer$geom, "GeomConsortDiagram"),
    logical(1)
  )
  if (!any(is_consort) || !"spec" %in% names(plot$data)) {
    cli::cli_abort(
      "{.arg x} is a ggplot without a {.fn geom_consort} layer.",
      call = call
    )
  }
  plot$layers[[which(is_consort)[[1]]]]
}
