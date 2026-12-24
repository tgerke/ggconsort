#' Extract a cohort data frame
#'
#' Pull a single tibble from a \code{ggconsort_cohort} object,
#' often for downstream analysis or deeper inspection.
#'
#' @param .data A \code{ggconsort_cohort} object
#'
#' @param ... The cohort to pull as an unquoted expression
#'
#' @return A tibble for a single cohort, or a named list of tibbles when
#'   several are selected.
#'
#' @export
#' @examples
#' cohorts <- trial_data |>
#'   cohort_start("Assessed for eligibility", id = id) |>
#'     cohort_define(
#'       consented = .full |> dplyr::filter(declined != 1),
#'       consented_chemonaive = consented |> dplyr::filter(prior_chemo != 1)
#'     )
#'
#' cohorts |> cohort_pull(consented_chemonaive)

cohort_pull <- function(.data, ...) {
  assert_cohort(.data)

  cohort <- select_cohorts(.data, rlang::expr(c(...)))

  if (length(cohort) == 1) {
    return(.data$data[[cohort]])
  }

  .data$data[cohort]
}
