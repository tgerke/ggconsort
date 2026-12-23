#' Add labels to ggconsort cohorts
#'
#' @param .data A \code{ggconsort_cohort} object
#' @param ... A series of named expressions which provide labels
#' corresponding to named cohorts in the \code{ggconsort_cohort} object
#'
#' @return The modified \code{ggconsort_cohort} object which now includes
#' additional \code{$labels} items according to provided label definitions
#' @export
#'
#' @examples
#' # labels feed cohort_count_adorn() and the automatic box labels of
#' # consort_box_add()
#' trial_data |>
#'   cohort_start("Assessed for eligibility") |>
#'   cohort_define(
#'     consented = .full |> dplyr::filter(declined != 1)
#'   ) |>
#'   cohort_label(consented = "Consented")
cohort_label <- function(.data, ...) {
  assert_cohort(.data)

  labels <- list(...)
  assert_named(labels, "...")

  bad <- names(labels)[!vapply(labels, rlang::is_string, logical(1))]
  if (length(bad)) {
    cli::cli_abort(c(
      "Every label must be a single string.",
      x = "Not a single string: {.val {bad}}."
    ))
  }

  unexpected <- setdiff(names(labels), names(.data$data))
  if (length(unexpected)) {
    cli::cli_abort(c(
      "Can't label cohorts that are not defined.",
      x = "Unknown cohort{?s}: {.val {unexpected}}.",
      i = "Defined cohorts: {.val {names(.data$data)}}."
    ))
  }

  .data$labels <- modify_list(.data$labels, labels)

  .data
}
