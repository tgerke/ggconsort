# Named sets of defaults for geom_consort(). Lengths are in multiples of the
# label font size ("em"), apart from label_size (points), linewidth (as in
# ggplot2), and arrow_length (millimeters).
consort_styles <- list(
  minimal = list(
    label_color = "#1a1a1a", label_size = 10, label_height = 1.3,
    family = "", fill = "white", box_color = "#404040",
    linewidth = 0.25, edge_ratio = 1, box_r = 0.2, box_padding = 0.6,
    box_width = 26, arrow_length = 1.6, arrow_angle = 24,
    row_gap = 2.2, col_gap = 2.2, equal_columns = TRUE,
    stage = "text", stage_fill = NA_character_, stage_color = "#595959",
    stage_border = NA_character_, stage_face = "bold", stage_r = 0.2,
    stage_gap = 1.6
  ),
  classic = list(
    label_color = "black", label_size = 11, label_height = 1.15,
    family = "", fill = "white", box_color = "black",
    linewidth = 0.25, edge_ratio = 0.6, box_r = 0, box_padding = 0.4,
    box_width = 30, arrow_length = 2, arrow_angle = 30,
    row_gap = 2, col_gap = 2, equal_columns = TRUE,
    stage = "badge", stage_fill = "#9bc0fc", stage_color = "black",
    stage_border = "black", stage_face = "plain", stage_r = 0.3,
    stage_gap = 1.6
  )
)

consort_style <- function(style = "minimal", overrides = list(),
                          call = rlang::caller_env()) {
  style <- rlang::arg_match0(
    style, names(consort_styles), arg_nm = "style", error_call = call
  )
  overrides <- Filter(Negate(is.null), overrides)

  positive <- c(
    "label_size", "label_height", "linewidth", "box_width", "arrow_length"
  )
  non_negative <- c("box_r", "box_padding", "row_gap", "col_gap")
  for (arg in intersect(names(overrides), c(positive, non_negative))) {
    value <- overrides[[arg]]
    ok <- is.numeric(value) && length(value) == 1 && !is.na(value) &&
      if (arg %in% positive) value > 0 else value >= 0
    if (!ok) {
      cli::cli_abort(
        "{.arg {arg}} must be a single
        {if (arg %in% positive) 'positive' else 'non-negative'} number.",
        call = call
      )
    }
  }
  if (!is.null(overrides$equal_columns) &&
    !rlang::is_bool(overrides$equal_columns)) {
    cli::cli_abort(
      "{.arg equal_columns} must be {.code TRUE} or {.code FALSE}.",
      call = call
    )
  }

  utils::modifyList(consort_styles[[style]], overrides)
}
