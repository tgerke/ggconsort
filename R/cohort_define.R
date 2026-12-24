#' Define ggconsort cohorts
#'
#' Following a call to \code{cohort_start}, use \code{cohort_define}
#' to construct cohorts from the full source data which are appended
#' to the \code{ggconsort_cohort} object.
#'
#' @section Grouped cohorts:
#' A definition that returns a grouped data frame defines one cohort for the
#' whole result plus one per group, named `<cohort>.<group>` with the group
#' value in lower snake case. For example,
#' `arm = randomized |> dplyr::group_by(treatment)` defines `arm`,
#' `arm.drug_a`, and `arm.drug_b`.
#'
#' @param .data A \code{ggconsort_cohort} object
#' @param ... A series of named expressions which define the cohorts. Each
#'   must return a data frame, and each name must be new: a cohort can't be
#'   redefined.
#'
#' @return The modified \code{ggconsort_cohort} object which now includes
#' additional \code{$data} items according to provided cohort definitions
#' @export
#'
#' @examples
#' # cohorts draw on `.full` (the source data) or any earlier cohort;
#' # dplyr::anti_join() is a convenient way to count exclusions
#' trial_data |>
#'   cohort_start("Assessed for eligibility", id = id) |>
#'   cohort_define(
#'     consented = .full |> dplyr::filter(declined != 1),
#'     excluded = dplyr::anti_join(.full, consented, by = "id")
#'   )
#'
#' # a grouped definition also defines one cohort per group
#' trial_data |>
#'   cohort_start("Assessed for eligibility", id = id) |>
#'   cohort_define(
#'     arm = .full |>
#'       dplyr::filter(!is.na(treatment)) |>
#'       dplyr::group_by(treatment)
#'   )
cohort_define <- function(.data, ...) {
  assert_cohort(.data)

  quos <- rlang::enquos(...)
  assert_named(quos, "...")

  for (cohort_name in names(quos)) {
    cohort <- rlang::eval_tidy(quos[[cohort_name]], data = .data$data)
    check_cohort_data(.data, cohort, cohort_name)
    .data <- cohort_add(.data, cohort_name, dplyr::ungroup(cohort))

    if (dplyr::is_grouped_df(cohort)) {
      keys <- dplyr::group_keys(cohort)
      suffix <- do.call(
        paste,
        c(lapply(keys, function(k) to_snake_case(as.character(k))), sep = ".")
      )
      groups <- dplyr::group_split(cohort)
      for (i in seq_along(groups)) {
        .data <- cohort_add(
          .data, paste0(cohort_name, ".", suffix[[i]]), groups[[i]]
        )
      }
    }
  }

  .data
}
