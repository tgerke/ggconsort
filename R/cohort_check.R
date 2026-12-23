#' Check that cohorts add up
#'
#' Asserts that some cohorts split another one exactly: nobody is in two of
#' the parts, and nobody in the whole is missing from all of them. Use it in
#' a pipeline that defines cohorts by hand, where a filter that drops
#' missing values or two overlapping conditions would otherwise put numbers
#' in the diagram that don't sum.
#'
#' With an `id` column (see [cohort_start()]) the check follows
#' participants. Without one, only the counts can be compared.
#'
#' Cohorts made by [cohort_exclude()] and [consort_trial()] add up by
#' construction and don't need this check.
#'
#' @param .data A `ggconsort_cohort` object.
#' @param whole The cohort that is split, as an unquoted name.
#' @param ... The cohorts it is split into, as unquoted names or
#'   \pkg{tidyselect} helpers.
#'
#' @return `.data`, invisibly, so the check can sit in the middle of a
#'   pipeline. An error if the cohorts don't add up.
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
#'   cohort_check(.full, randomized, excluded) |>
#'   cohort_check(randomized, arm_a, arm_b)
#'
#' # overlapping reasons don't split the excluded patients
#' reasons <- cohorts |>
#'   cohort_define(
#'     declined = excluded |> dplyr::filter(declined == 1),
#'     prior_chemo = excluded |> dplyr::filter(prior_chemo == 1),
#'     bone_mets = excluded |> dplyr::filter(bone_mets == 1)
#'   )
#' try(cohort_check(reasons, excluded, declined, prior_chemo, bone_mets))
#' @export
cohort_check <- function(.data, whole, ...) {
  assert_cohort(.data)

  whole <- names(select_cohorts(.data, rlang::enquo(whole)))
  if (length(whole) != 1) {
    cli::cli_abort("{.arg whole} must select exactly one cohort.")
  }
  parts <- names(select_cohorts(.data, rlang::expr(c(...))))
  if (!length(parts)) {
    cli::cli_abort("Name at least one cohort that {.val {whole}} splits into.")
  }

  n_whole <- cohort_size(.data, .data$data[[whole]])
  n_parts <- vapply(
    .data$data[parts], function(x) cohort_size(.data, x), integer(1)
  )
  counts <- paste0(parts, " (", n_parts, ")", collapse = " + ")
  summary <- paste0(whole, " (", n_whole, ") vs ", counts)

  id <- .data$id
  if (is.null(id)) {
    if (sum(n_parts) != n_whole) {
      cli::cli_abort(c(
        "Cohorts don't add up: {summary}.",
        x = "The parts sum to {sum(n_parts)}.",
        i = "Name an {.arg id} column in {.fn cohort_start} to see which
             participants are counted twice or not at all."
      ))
    }
    return(invisible(.data))
  }

  whole_ids <- unique(.data$data[[whole]][[id]])
  part_ids <- lapply(.data$data[parts], function(x) unique(x[[id]]))
  all_part_ids <- unlist(part_ids, use.names = FALSE)

  repeated <- unique(all_part_ids[duplicated(all_part_ids)])
  missing <- setdiff(whole_ids, all_part_ids)
  extra <- setdiff(all_part_ids, whole_ids)

  if (length(repeated) || length(missing) || length(extra)) {
    example <- function(ids) {
      paste(utils::head(ids, 3), collapse = ", ")
    }
    cli::cli_abort(c(
      "Cohorts don't add up: {summary}.",
      x = if (length(repeated)) {
        "{length(repeated)} participant{?s} in more than one part
         (e.g. {.code {id}} {example(repeated)})."
      },
      x = if (length(missing)) {
        "{length(missing)} participant{?s} from {.val {whole}} in none of
         the parts (e.g. {.code {id}} {example(missing)})."
      },
      x = if (length(extra)) {
        "{length(extra)} participant{?s} in the parts but not in
         {.val {whole}} (e.g. {.code {id}} {example(extra)})."
      }
    ))
  }

  invisible(.data)
}
