# The elements added by consort_*_add(), completed with the columns that
# only some element types set, and checked.
consort_elements <- function(.data, call = rlang::caller_env()) {
  if (!inherits(.data, "ggconsort")) {
    cli::cli_abort(
      "{.arg .data} must be a ggconsort object with diagram elements added
      by {.fn consort_box_add}, {.fn consort_arrow_add}, or
      {.fn consort_line_add}.",
      call = call
    )
  }

  elements <- .data$consort
  optional_defaults <- list(
    hjust = NA_real_, vjust = NA_real_,
    row = NA_real_, row2 = NA_real_, col = NA_real_, col2 = NA_real_,
    attach = NA_character_,
    stage_fill = NA_character_, angle = NA_real_, tee_group = NA_character_,
    box_fill = NA_character_, border_color = NA_character_,
    text_color = NA_character_
  )
  for (nm in names(optional_defaults)) {
    if (!nm %in% names(elements)) elements[[nm]] <- optional_defaults[[nm]]
  }

  is_box <- elements$type == "box"
  grid_mode <- any(is_box & !is.na(elements$row))
  if (grid_mode && any(is_box & is.na(elements$row))) {
    cli::cli_abort(
      "All boxes must use the same layout: either {.arg row}/{.arg col} grid
      positions or {.arg x}/{.arg y} coordinates, not a mixture.",
      call = call
    )
  }
  if (!grid_mode && any(elements$type == "stage")) {
    cli::cli_abort(
      "{.fn consort_stage_add} requires a row/column layout; give your boxes
      {.arg row}/{.arg col} positions.",
      call = call
    )
  }
  is_edge <- elements$type %in% c("arrow", "line")
  has_explicit <- !is.na(elements$start_x) | !is.na(elements$start_y) |
    !is.na(elements$end_x) | !is.na(elements$end_y)
  if (grid_mode && any(is_edge & has_explicit)) {
    cli::cli_abort(
      "Explicit arrow/line coordinates ({.arg start_x}, {.arg end_y}, ...)
      are not available in a row/column layout; connect boxes by name
      instead.",
      call = call
    )
  }
  check_consort_edges(elements, is_box, is_edge, grid_mode, call = call)

  attr(elements, "grid_mode") <- grid_mode
  elements
}

# every arrow and line must have somewhere to start and end; an unknown box
# name would otherwise leave the edge undrawn without any message
check_consort_edges <- function(elements, is_box, is_edge, grid_mode,
                                call = rlang::caller_env()) {
  boxes <- elements$name[is_box]
  edges <- elements[is_edge, , drop = FALSE]
  if (!nrow(edges)) {
    return(invisible())
  }

  named <- unique(stats::na.omit(as.character(c(edges$start, edges$end))))
  unknown <- setdiff(named, boxes)
  if (length(unknown)) {
    cli::cli_abort(
      c(
        "Can't connect boxes that don't exist.",
        x = "No box is named {.val {unknown}}.",
        i = "Boxes in this diagram: {.val {boxes}}."
      ),
      call = call
    )
  }

  start_ok <- !is.na(edges$start) |
    (!grid_mode & !is.na(edges$start_x) & !is.na(edges$start_y))
  end_ok <- !is.na(edges$end) |
    (!grid_mode & !is.na(edges$end_x) & !is.na(edges$end_y))
  if (any(!start_ok | !end_ok)) {
    cli::cli_abort(
      c(
        "Every arrow and line needs a {.arg start} and an {.arg end}.",
        x = "{sum(!start_ok | !end_ok)} of them {?is/are} missing one.",
        i = if (grid_mode) {
          "Name the boxes to connect."
        } else {
          "Name a box, or give both coordinates."
        }
      ),
      call = call
    )
  }
  invisible()
}

# The diagram as three plain data frames, which is what the layout engine
# works from.
consort_spec <- function(.data, call = rlang::caller_env()) {
  elements <- consort_elements(.data, call = call)
  grid_mode <- attr(elements, "grid_mode")

  b <- elements[elements$type == "box", , drop = FALSE]
  boxes <- data.frame(
    name = b$name,
    label = as.character(b$label),
    row = b$row,
    col = b$col,
    attach = ifelse(is.na(b$attach), "center", b$attach),
    x = as.numeric(b$box_x),
    y = as.numeric(b$box_y),
    hjust = b$hjust,
    vjust = b$vjust,
    fill = b$box_fill,
    color = b$border_color,
    text_color = b$text_color
  )

  e <- elements[elements$type %in% c("arrow", "line"), , drop = FALSE]
  edges <- data.frame(
    start = as.character(e$start),
    end = as.character(e$end),
    start_side = as.character(e$start_side),
    end_side = as.character(e$end_side),
    x = as.numeric(e$start_x),
    y = as.numeric(e$start_y),
    xend = as.numeric(e$end_x),
    yend = as.numeric(e$end_y),
    arrow = e$type == "arrow",
    tee = if (grid_mode) {
      as.character(e$tee_group)
    } else {
      rep(NA_character_, nrow(e))
    }
  )

  s <- elements[elements$type == "stage", , drop = FALSE]
  stages <- data.frame(
    # stage labels are plain text, where a line break is a newline
    label = gsub(
      "[ \t]*<br\\s*/?>[ \t]*", "\n", as.character(s$label),
      ignore.case = TRUE
    ),
    row = s$row,
    row2 = dplyr::coalesce(s$row2, s$row),
    col = s$col,
    col2 = dplyr::coalesce(s$col2, s$col),
    fill = s$stage_fill,
    angle = dplyr::coalesce(s$angle, 0)
  )

  list(
    mode = if (grid_mode) "grid" else "coord",
    boxes = boxes,
    edges = edges,
    stages = stages
  )
}
