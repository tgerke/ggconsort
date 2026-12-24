#' Add boxes, arrows, lines, and stage labels to a CONSORT diagram
#'
#' These functions add the visual elements of a CONSORT diagram to a
#' \code{ggconsort_cohort} object, converting it to a \code{ggconsort} object
#' that can be plotted with [ggplot2::ggplot()] and [geom_consort()].
#'
#' * `consort_box_add()` adds a text box at a (`row`, `col`) grid position.
#' * `consort_arrow_add()` adds an arrow between two boxes, referenced by
#'   `name`.
#' * `consort_line_add()` adds a line without an arrow head, with the same
#'   interface as `consort_arrow_add()`.
#' * `consort_stage_add()` adds a stage label such as "Allocation".
#'
#' @section Rows and columns:
#' Boxes declare a grid position with `row` and `col`. Rows count from 1 at
#' the top. `col` is one of:
#'
#' * `"main"`, the central column (column 0), where the flow runs down the
#'   page.
#' * A number, for other columns in which boxes are centered. Study arms
#'   usually sit either side of the main column, at -1 and 1.
#' * `"side"`, for a box that hangs off the right of the main column, with
#'   its left edge a fixed gap from the flow. This is where exclusions go.
#'   `"left"` is its mirror image.
#'
#' Stage labels may also use `"margin"` (their default), which places them
#' left of everything else, as in the official CONSORT and PRISMA templates.
#'
#' The positions are relative: when the diagram is drawn, ggconsort measures
#' every box and spaces the rows and columns so that nothing overlaps. See
#' "Layout" in [geom_consort()].
#'
#' @section Arrows:
#' Arrows need only `start` and `end` names:
#'
#' * boxes in the same column are connected vertically,
#' * boxes in the same row are connected horizontally,
#' * a box in another column and row is reached by an elbow that leaves the
#'   start box vertically and enters the end box from the side (or by a
#'   straight vertical arrow, if the end box is wide enough to lie under the
#'   start box), and
#' * a vector `end` (e.g. `end = c("arm_a", "arm_b")`) draws a T-split: one
#'   drop from the start box, a crossbar, and an arrow down into each end
#'   box. A vector `start` draws the reverse, several boxes merging into
#'   one.
#'
#' Every name must belong to a box in the diagram by the time it is plotted.
#'
#' @section Labels:
#' A label is plain text with a small amount of markup:
#'
#' * `<br>` or a newline starts a new line.
#' * A line starting with a bullet character or `"- "` is a bullet. Wrapped
#'   bullet text lines up under the text, not under the bullet.
#' * Two leading spaces indent a line one level.
#' * `**text**` is bold.
#'
#' Lines longer than the `box_width` of [geom_consort()] wrap. A single line
#' is centered in its box and anything longer is set flush left.
#' [cohort_count_adorn()] and [cohort_count_bullets()] build labels in this
#' format from cohort counts.
#'
#' @section Coordinate layouts:
#' `r lifecycle::badge("deprecated")`
#'
#' Boxes can also be placed at explicit `x` and `y` coordinates, with
#' `hjust`/`vjust` to justify them and `start_x`, `start_y`, `end_x`, and
#' `end_y` to start or end an arrow at a point. This is deprecated: a
#' row/column layout needs no coordinates, has a natural size, and adapts to
#' the device. A diagram can't mix the two.
#'
#' @param .data A \code{ggconsort_cohort} object, or a \code{ggconsort} object
#'   returned by a previous `consort_*_add()` call.
#' @param name A unique name for the box, used to connect arrows and lines
#'   to it.
#' @param label Text displayed in the box; see "Labels". When `name` matches
#'   a cohort defined with [cohort_define()] (or is `".full"`), `label` may
#'   be omitted: the box shows the cohort's label and count, as formatted by
#'   [cohort_count_adorn()].
#' @param row,col Grid position of the box or stage label; see "Rows and
#'   columns". For `consort_stage_add()`, `row` and `col` may be length-2
#'   vectors to span rows or columns: `row = c(1, 3)` centers the label on
#'   rows 1 to 3, and `col = c("main", "side")` makes a header bar across
#'   those columns.
#' @param start,end Names of the boxes where the arrow or line starts and
#'   ends. Either one may be a vector of names: several `end` boxes make a
#'   T-split from `start`, and several `start` boxes merge into `end`.
#' @param start_side,end_side The side of the box (`"left"`, `"right"`,
#'   `"top"`, or `"bottom"`) that the arrow or line leaves from or points
#'   to. Give both to draw a straight line between those two sides instead
#'   of the default route.
#' @param fill For `consort_box_add()`, an optional fill color for this box,
#'   overriding the [geom_consort()] `fill`. For `consort_stage_add()`, a
#'   fill color, which turns the label into a filled badge whatever the
#'   style.
#' @param color,text_color Optional border and text colors for this box,
#'   overriding the [geom_consort()] `box_color` and `label_color`.
#' @param angle Rotation of the stage label, in degrees (e.g. `90` for the
#'   vertical labels of a PRISMA diagram).
#' @param x,y,hjust,vjust,start_x,start_y,end_x,end_y
#'   `r lifecycle::badge("deprecated")` See "Coordinate layouts".
#'
#' @return A \code{ggconsort} object.
#'
#' @examples
#' cohorts <- trial_data |>
#'   cohort_start("Assessed for eligibility", id = id) |>
#'   cohort_define(
#'     randomized = .full |> dplyr::filter(!is.na(treatment)),
#'     excluded = dplyr::anti_join(.full, randomized, by = "id"),
#'     arm_a = randomized |> dplyr::filter(treatment == "Drug A"),
#'     arm_b = randomized |> dplyr::filter(treatment == "Drug B")
#'   ) |>
#'   cohort_label(
#'     randomized = "Randomized",
#'     excluded = "Excluded",
#'     arm_a = "Allocated to Drug A",
#'     arm_b = "Allocated to Drug B"
#'   )
#'
#' # boxes named after a cohort are labeled with its count
#' consort <- cohorts |>
#'   consort_box_add(".full", row = 1) |>
#'   consort_box_add("excluded", row = 2, col = "side") |>
#'   consort_box_add("randomized", row = 3) |>
#'   consort_box_add("arm_a", row = 4, col = -1) |>
#'   consort_box_add("arm_b", row = 4, col = 1) |>
#'   consort_arrow_add(start = ".full", end = "randomized") |>
#'   consort_arrow_add(start = ".full", end = "excluded") |>
#'   consort_arrow_add(start = "randomized", end = c("arm_a", "arm_b")) |>
#'   consort_stage_add("Enrollment", row = c(1, 3)) |>
#'   consort_stage_add("Allocation", row = 4)
#'
#' library(ggplot2)
#' ggplot(consort) +
#'   geom_consort() +
#'   theme_consort()
#' @export
consort_box_add <- function(
  .data, name, x = NULL, y = NULL, label = NULL,
  hjust = NULL, vjust = NULL, row = NULL, col = NULL,
  fill = NULL, color = NULL, text_color = NULL
) {
  .data <- consort_start(.data)

  if (!rlang::is_string(name)) {
    cli::cli_abort("{.arg name} must be a single string.")
  }
  if (name %in% consort_box_names(.data)) {
    cli::cli_abort(c(
      "A box named {.val {name}} already exists.",
      i = "Box names must be unique so that arrows know where to go."
    ))
  }

  is_cohort_box <- name %in% names(.data$data)
  if (is.null(label)) {
    if (!is_cohort_box) {
      cli::cli_abort(c(
        "{.arg label} is missing and {.val {name}} is not a defined cohort.",
        i = "Name the box after a cohort to label it automatically, or
             supply {.arg label}."
      ))
    }
    if (is.null(.data$labels[[name]])) {
      cli::cli_abort(c(
        "Cohort {.val {name}} has no label to show in its box.",
        i = "Add one with {.fn cohort_label}, or supply {.arg label}."
      ))
    }
    label <- cohort_count_adorn(.data)[match(name, names(.data$data))]
  } else {
    if (!rlang::is_string(label)) {
      cli::cli_abort("{.arg label} must be a single string.")
    }
    if (is_cohort_box) {
      check_label_count(.data, name, label)
    }
  }

  has_xy <- !is.null(x) && !is.null(y)
  has_row <- !is.null(row)
  if (has_xy && has_row) {
    cli::cli_abort(
      "Supply either {.arg x} and {.arg y} or {.arg row}/{.arg col} for a
      box, not both."
    )
  }
  if (!has_xy && !has_row) {
    cli::cli_abort(
      "A box needs a position: a {.arg row}, with an optional {.arg col}."
    )
  }

  if (has_row) {
    if (!(is.numeric(row) && length(row) == 1 && is.finite(row))) {
      cli::cli_abort("{.arg row} must be a single number.")
    }
    position <- resolve_box_col(col %||% "main")
    col <- position$col
    attach <- position$attach
    # nominal coordinates; the actual layout is computed at draw time
    x <- column_key(col, attach)
    y <- -row
  } else {
    lifecycle::deprecate_warn(
      "0.5.0", "consort_box_add(x)", "consort_box_add(row)",
      details = "Row/column layouts need no coordinates and size themselves."
    )
    row <- NA_real_
    col <- NA_real_
    attach <- NA_character_
  }

  .data$consort <- dplyr::bind_rows(
    .data$consort,
    dplyr::tibble(
      name = name, box_x = x, box_y = y, label = as.character(label),
      hjust = hjust %||% NA_real_, vjust = vjust %||% NA_real_,
      row = as.numeric(row), col = as.numeric(col), attach = attach,
      box_fill = fill %||% NA_character_,
      border_color = color %||% NA_character_,
      text_color = text_color %||% NA_character_,
      type = "box",
      start = NA, start_side = NA, end = NA, end_side = NA,
      start_x = NA, start_y = NA, end_x = NA, end_y = NA
    )
  )

  .data
}

#' @rdname consort_box_add
#' @export
consort_stage_add <- function(
  .data, label, row, col = "margin", fill = NULL, angle = 0
) {
  .data <- consort_start(.data)

  if (!rlang::is_string(label)) {
    cli::cli_abort("{.arg label} must be a single string.")
  }
  if (!is.numeric(row) || !length(row) %in% 1:2) {
    cli::cli_abort(
      "{.arg row} must be one row number, or two to span rows."
    )
  }
  if (!length(col) %in% 1:2) {
    cli::cli_abort("{.arg col} must be one column, or two to span columns.")
  }
  if (!(is.numeric(angle) && length(angle) == 1 && is.finite(angle))) {
    cli::cli_abort("{.arg angle} must be a single number.")
  }
  col <- vapply(
    as.list(col), resolve_stage_col, numeric(1), call = rlang::current_env()
  )
  row_first <- min(row)
  row_last <- max(row)
  col_first <- min(col)
  col_last <- max(col)

  .data$consort <- dplyr::bind_rows(
    .data$consort,
    dplyr::tibble(
      name = NA, label = label,
      box_x = mean(c(col_first, col_last)),
      box_y = -mean(c(row_first, row_last)),
      hjust = NA_real_, vjust = NA_real_,
      row = row_first, row2 = row_last,
      col = col_first, col2 = col_last,
      stage_fill = fill %||% NA_character_, angle = angle,
      type = "stage",
      start = NA, start_side = NA, end = NA, end_side = NA,
      start_x = NA, start_y = NA, end_x = NA, end_y = NA
    )
  )

  .data
}

# a box's column and how it sits on it: centered on the column line, or
# hanging off one side of it
resolve_box_col <- function(col, call = rlang::caller_env()) {
  if (is.numeric(col) && length(col) == 1 && is.finite(col)) {
    return(list(col = col, attach = "center"))
  }
  if (rlang::is_string(col) && col %in% c("main", "side", "left")) {
    return(switch(
      col,
      main = list(col = 0, attach = "center"),
      side = list(col = 0, attach = "right"),
      left = list(col = 0, attach = "left")
    ))
  }
  cli::cli_abort(
    "{.arg col} must be {.val main}, {.val side}, {.val left}, or a single
    number.",
    call = call
  )
}

# stage labels are placed by column key: the value that orders columns from
# left to right, with -Inf standing for the margin left of everything
resolve_stage_col <- function(col, call = rlang::caller_env()) {
  if (is.numeric(col) && length(col) == 1 && !is.na(col)) {
    return(col)
  }
  if (rlang::is_string(col) && col %in% c("main", "side", "left", "margin")) {
    return(switch(
      col,
      main = 0,
      side = column_key(0, "right"),
      left = column_key(0, "left"),
      margin = -Inf
    ))
  }
  cli::cli_abort(
    "{.arg col} must be {.val main}, {.val side}, {.val left},
    {.val margin}, or a single number.",
    call = call
  )
}

consort_box_names <- function(.data) {
  elements <- .data$consort
  if (!is.data.frame(elements)) {
    return(character())
  }
  elements$name[elements$type == "box"]
}

# a hand-written label on a box named after a cohort: the first "n = ..." it
# shows should be that cohort's count
check_label_count <- function(.data, name, label) {
  number <- "(?:[0-9]{1,3}(?:[,.\\s][0-9]{3})+|[0-9]+)"
  shown <- regmatches(
    label,
    regexpr(paste0("(?<=n = |n=|n =|n= )", number), label, perl = TRUE)
  )
  if (!length(shown)) {
    return(invisible())
  }
  shown <- as.numeric(gsub("[^0-9]", "", shown))
  actual <- cohort_size(.data, .data$data[[name]])
  if (!isTRUE(shown == actual)) {
    cli::cli_warn(c(
      "The label for box {.val {name}} shows n = {shown}, but cohort
      {.val {name}} has {actual}.",
      i = "Leave {.arg label} out to have the count filled in from the data."
    ))
  }
  invisible()
}
