#' @rdname consort_box_add
#' @export
consort_arrow_add <- function(
  .data, start = NA, start_side = NA, end = NA, end_side = NA,
  start_x = NA, start_y = NA, end_x = NA, end_y = NA
) {
  consort_edge_add(
    .data, "arrow", start, start_side, end, end_side,
    start_x, start_y, end_x, end_y
  )
}

consort_edge_add <- function(.data, type, start, start_side, end, end_side,
                             start_x, start_y, end_x, end_y,
                             call = rlang::caller_env()) {
  .data <- consort_start(.data)

  for (arg in c("start", "end")) {
    value <- get(arg)
    if (!(is.character(value) || all(is.na(value)))) {
      cli::cli_abort(
        "{.arg {arg}} must be the name of a box, not
        {.obj_type_friendly {value}}.",
        call = call
      )
    }
  }
  if (length(start) > 1 && length(end) > 1) {
    cli::cli_abort(
      "Only one of {.arg start} and {.arg end} can name several boxes.",
      call = call
    )
  }
  sides <- c("left", "right", "top", "bottom")
  for (arg in c("start_side", "end_side")) {
    value <- get(arg)
    if (!all(is.na(value) | value %in% sides)) {
      cli::cli_abort(
        "{.arg {arg}} must be one of {.or {.val {sides}}}.",
        call = call
      )
    }
  }
  if (!all(is.na(c(start_x, start_y, end_x, end_y)))) {
    lifecycle::deprecate_warn(
      "0.5.0",
      I("Starting or ending an arrow or line at explicit coordinates"),
      details = "Connect boxes by name in a row/column layout instead.",
      env = call
    )
  }

  # a vector `end` marks a T-split (one drop from `start`, a crossbar, and an
  # arrow into each end box) and a vector `start` the reverse, a merge
  tee_group <- if (length(end) > 1) {
    paste0(start, "-tee")
  } else if (length(start) > 1) {
    paste0(end, "-merge")
  } else {
    NA
  }

  .data$consort <- dplyr::bind_rows(
    .data$consort,
    dplyr::tibble(
      name = NA, box_x = NA, box_y = NA, label = NA,
      type = type, tee_group = tee_group,
      start = start, start_side = start_side, end = end, end_side = end_side,
      start_x = start_x, start_y = start_y, end_x = end_x, end_y = end_y
    )
  )

  .data
}
