#' Draw a chain of exclusions as a flow diagram
#'
#' Lays out the steps recorded by [cohort_exclude()]: the starting cohort
#' and each cohort that remains run down the main column, and beside each
#' step is a box with the participants excluded there and the reasons. The
#' result is an ordinary `ggconsort` object, so stage labels and further
#' boxes can be added to it with [consort_stage_add()] and
#' [consort_box_add()].
#'
#' A step with a single reason is labeled with that reason. A step with
#' several is labeled with the excluded cohort's label, and the reasons
#' are listed under it.
#'
#' Step `k` of the chain puts its side box on row `2k` and the cohort that
#' remains on row `2k + 1`. The starting cohort is on row 1.
#'
#' @param .data A `ggconsort_cohort` object with one or more
#'   [cohort_exclude()] steps, each starting from the cohort the previous
#'   one left.
#'
#' @return A `ggconsort` object.
#'
#' @seealso [consort_trial()] for a randomized trial.
#'
#' @examples
#' flow <- trial_data |>
#'   cohort_start("Assessed for eligibility", id = id) |>
#'   cohort_exclude(
#'     consented = "Consented",
#'     declined == 1 ~ "Declined to participate"
#'   ) |>
#'   cohort_exclude(
#'     randomized = "Randomized",
#'     prior_chemo == 1 ~ "Prior chemotherapy",
#'     bone_mets == 1 ~ "Bone metastasis",
#'     .excluded = "Not eligible"
#'   ) |>
#'   consort_flow()
#'
#' flow
#'
#' # stage labels span the rows they describe
#' flow |>
#'   consort_stage_add("Screening", row = c(1, 5))
#' @export
consort_flow <- function(.data) {
  assert_cohort(.data)
  steps <- .data$flow
  if (!length(steps)) {
    cli::cli_abort(c(
      "There are no exclusion steps to draw.",
      i = "Add them with {.fn cohort_exclude}."
    ))
  }

  from <- vapply(steps, function(s) s$from, character(1))
  remaining <- vapply(steps, function(s) s$remaining, character(1))
  if (!identical(from[-1], remaining[-length(remaining)])) {
    cli::cli_abort(c(
      "{.fn consort_flow} draws a single chain, in which each step starts
      from the cohort the previous one left.",
      x = "These steps start from {.val {from}}.",
      i = "Lay out a branching flow with {.fn consort_box_add}."
    ))
  }

  out <- consort_box_add(.data, from[[1]], row = 1)
  for (k in seq_along(steps)) {
    step <- steps[[k]]
    out <- out |>
      consort_box_add(
        step$excluded, row = 2 * k, col = "side",
        label = exclusion_label(.data, step$excluded, step$described)
      ) |>
      consort_box_add(step$remaining, row = 2 * k + 1) |>
      consort_arrow_add(start = step$from, end = step$remaining) |>
      consort_arrow_add(start = step$from, end = step$excluded)
  }
  out
}

# the text of a box of excluded participants: the cohort's label and count,
# with its reasons underneath, or the reason alone when there is only one
exclusion_label <- function(.data, cohort, described) {
  lines <- cohort_lines(.data, cohort, reasons = described)
  if (length(lines) == 2) {
    return(sub("^\u2022 ", "", lines[[2]]))
  }
  paste(lines, collapse = "\n")
}

# a cohort as lines of a box: "label (n = count)", and under it one bullet
# per value of the cohort's `.reason` column. `keep_empty` lists every
# reason, so that arms side by side show the same lines.
cohort_lines <- function(.data, cohort, reasons = TRUE, keep_empty = FALSE) {
  header <- format_counts(
    .data$labels[[cohort]],
    cohort_size(.data, .data$data[[cohort]]),
    cohort
  )
  if (!reasons) {
    return(header)
  }
  counts <- count_reasons(
    .data, cohort, rlang::quo(tidyselect::all_of(".reason")), "Not reported",
    keep_empty = keep_empty
  )
  if (!nrow(counts)) {
    return(header)
  }
  c(
    header,
    paste0(
      "\u2022 ",
      format_counts(counts$reason, counts$count, rep(cohort, nrow(counts)))
    )
  )
}
