#' Exclude participants from a cohort, with reasons
#'
#' `cohort_exclude()` is one step of an attrition flow. It splits a cohort
#' into the participants who remain and those who are excluded, and records
#' a reason for each exclusion. The two parts always add up to the cohort
#' they came from.
#'
#' Give the reasons in one of two ways:
#'
#' * As `condition ~ "reason"` formulas, tried in order as in
#'   [dplyr::case_when()]: a participant is excluded for the first reason
#'   whose condition is true. A condition that is `NA` for a participant who
#'   is still in the running is an error, because the data doesn't say
#'   whether they should be excluded.
#' * With `.by`, a column that holds the reason for each excluded
#'   participant and is missing (or blank) for everyone else.
#'
#' The step defines two cohorts: the one named in `...`, for those who
#' remain, and `not_<name>` for those excluded. The excluded cohort has a
#' `.reason` column, which [cohort_count_bullets()] can tabulate with
#' `.by = .reason`. The next `cohort_exclude()` starts from those who
#' remain, and [consort_flow()] draws the whole chain.
#'
#' @param .data A `ggconsort_cohort` object.
#' @param ... One named string, the name and label of the cohort that
#'   remains (e.g. `randomized = "Randomized"`), and any number of
#'   `condition ~ "reason"` formulas.
#' @param .from The cohort to exclude from. By default, the cohort that
#'   remained after the previous `cohort_exclude()`, or the source data.
#' @param .by A column of reasons, as an unquoted name, used instead of
#'   formulas.
#' @param .excluded The label of the excluded cohort.
#'
#' @return The `ggconsort_cohort` object, with the two new cohorts.
#'
#' @seealso [consort_flow()] to draw the steps, and [consort_trial()] for
#'   the standard diagram of a randomized trial.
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
#'     bone_mets == 1 ~ "Bone metastasis"
#'   )
#'
#' flow
#'
#' cohort_count_bullets(flow, not_randomized, .by = .reason)
#'
#' # reasons that are already in a column
#' trial_data |>
#'   dplyr::filter(!is.na(treatment)) |>
#'   cohort_start("Randomized", id = id) |>
#'   cohort_exclude(
#'     analyzed = "Analyzed for primary outcome",
#'     .by = not_analyzed_reason
#'   )
#' @export
cohort_exclude <- function(.data, ..., .from = NULL, .by = NULL,
                           .excluded = "Excluded") {
  assert_cohort(.data)
  if (!rlang::is_string(.excluded)) {
    cli::cli_abort("{.arg .excluded} must be a single string.")
  }

  dots <- rlang::list2(...)
  named <- nzchar(rlang::names2(dots))
  if (sum(named) != 1 || !rlang::is_string(dots[[which(named)[[1]]]])) {
    cli::cli_abort(c(
      "{.fn cohort_exclude} needs exactly one named string: the cohort that
      remains and its label.",
      i = "For example, {.code randomized = \"Randomized\"}."
    ))
  }
  name <- names(dots)[named]
  label <- dots[[which(named)]]
  formulas <- dots[!named]

  .from <- rlang::enquo(.from)
  from <- if (rlang::quo_is_null(.from)) {
    .data$current %||% ".full"
  } else {
    names(select_cohorts(.data, .from))
  }
  if (length(from) != 1) {
    cli::cli_abort("{.arg .from} must select exactly one cohort.")
  }
  parent <- .data$data[[from]]

  .by <- rlang::enquo(.by)
  has_by <- !rlang::quo_is_null(.by)
  if (has_by == (length(formulas) > 0)) {
    cli::cli_abort(c(
      "Give the reasons for exclusion either as
      {.code condition ~ \"reason\"} formulas or with {.arg .by}.",
      x = if (has_by) "Both were supplied." else "Neither was supplied."
    ))
  }
  reasons <- if (has_by) {
    reasons_from_values(
      rlang::eval_tidy(.by, data = parent), parent, .data$id, ".by"
    )
  } else {
    reasons_from_formulas(formulas, parent, .data$id)
  }

  excluded <- !is.na(reasons$reason)
  removed <- parent[excluded, , drop = FALSE]
  removed$.reason <- factor(reasons$reason[excluded], levels = reasons$levels)

  .data <- cohort_add(.data, name, parent[!excluded, , drop = FALSE])
  .data <- cohort_add(.data, paste0("not_", name), removed)
  .data$labels[[name]] <- label
  .data$labels[[paste0("not_", name)]] <- .excluded

  .data$flow <- c(
    .data$flow,
    list(list(
      from = from, remaining = name, excluded = paste0("not_", name),
      described = reasons$described
    ))
  )
  .data$current <- name
  .data
}

# Who is affected by a step, and why, as one value per row of `data`: `NA`
# for a row that is not affected and the reason otherwise. `described` is
# FALSE when the step came from an indicator, which says who but not why.

# `rows` limits a step to part of the data: nobody is affected outside it.
# `required` is where a condition has to be known: elsewhere a missing
# condition counts as not met.
reasons_from_formulas <- function(formulas, data, id, env = NULL,
                                  rows = rep(TRUE, nrow(data)),
                                  required = rows, arg = NULL,
                                  call = rlang::caller_env()) {
  reason <- rep(NA_character_, nrow(data))
  levels <- character()

  for (formula in formulas) {
    if (!rlang::is_formula(formula, lhs = TRUE)) {
      cli::cli_abort(
        c(
          "Each reason must be a two-sided formula,
          {.code condition ~ \"reason\"}.",
          x = "Got {.obj_type_friendly {formula}}."
        ),
        call = call
      )
    }
    formula_env <- env %||% rlang::f_env(formula)
    shown <- rlang::as_label(rlang::f_lhs(formula))
    condition <- rlang::eval_tidy(
      rlang::f_lhs(formula), data = data, env = formula_env
    )
    text <- rlang::eval_tidy(rlang::f_rhs(formula), env = formula_env)
    if (!rlang::is_string(text)) {
      cli::cli_abort(
        "The reason for {.code {shown}} must be a single string.",
        call = call
      )
    }
    if (!is.logical(condition) || !length(condition) %in% c(1, nrow(data))) {
      cli::cli_abort(
        "{.code {shown}} must be {.code TRUE} or {.code FALSE} for each row
        of the cohort.",
        call = call
      )
    }
    condition <- rep_len(condition, nrow(data))

    open <- rows & is.na(reason)
    unknown <- open & required & is.na(condition)
    if (any(unknown)) {
      n <- count_units(data, unknown, id)
      unit <- unit_word(id)
      question <- if (is.null(arg)) {
        "whether they are excluded"
      } else {
        cli::format_inline("whether {.arg {arg}} applies to them")
      }
      cli::cli_abort(
        c(
          "{.code {shown}} is {.code NA} for {n} {unit}{cli::qty(n)}{?s}, so
          the data doesn't say {question}.",
          i = "Decide what happens to them in the condition, e.g. with
               {.fn is.na} or {.code %in%}."
        ),
        call = call
      )
    }
    reason[open & !is.na(condition) & condition] <- text
    levels <- union(levels, text)
  }

  check_one_per_participant(reason, data, id, "The conditions", call)
  list(reason = reason, levels = levels, described = TRUE)
}

# `values` is a column of reasons (missing or blank: not affected), or an
# indicator (TRUE or 1: affected).
reasons_from_values <- function(values, data, id, arg,
                                rows = rep(TRUE, nrow(data)),
                                call = rlang::caller_env()) {
  if (length(values) != nrow(data)) {
    quoted_column <- rlang::is_string(values) && values %in% names(data)
    cli::cli_abort(
      c(
        "{.arg {arg}} must give one value per row, not {length(values)}.",
        i = if (quoted_column) {
          "To use the column {.code {values}}, give its name without quotes."
        }
      ),
      call = call
    )
  }

  if (is.logical(values) || is.numeric(values)) {
    if (is.numeric(values) && !all(values[rows] %in% c(0, 1, NA))) {
      cli::cli_abort(
        "A numeric {.arg {arg}} must be an indicator of 0s and 1s.",
        call = call
      )
    }
    unknown <- rows & is.na(values)
    if (any(unknown)) {
      n <- count_units(data, unknown, id)
      unit <- unit_word(id)
      cli::cli_abort(
        "{.arg {arg}} is {.code NA} for {n} {unit}{cli::qty(n)}{?s}, so the
        data doesn't say whether it applies to them.",
        call = call
      )
    }
    reason <- ifelse(rows & values == 1, "", NA_character_)
    described <- FALSE
    levels <- ""
  } else if (is.character(values) || is.factor(values)) {
    levels <- if (is.factor(values)) levels(values) else NULL
    reason <- trimws(as.character(values))
    reason[!rows | !nzchar(reason)] <- NA_character_
    # most frequent first, unless a factor already gives an order
    levels <- levels %||% names(sort(-table(reason)))
    levels <- intersect(levels, reason)
    described <- TRUE
  } else {
    cli::cli_abort(
      "{.arg {arg}} must be a column of reasons or a 0/1 or logical
      indicator, not {.obj_type_friendly {values}}.",
      call = call
    )
  }

  check_one_per_participant(reason, data, id, paste0("`", arg, "`"), call)
  list(reason = reason, levels = levels, described = described)
}

# with several rows per participant, a step has to treat all of a
# participant's rows alike
check_one_per_participant <- function(reason, data, id, what, call) {
  if (is.null(id)) {
    return(invisible())
  }
  pairs <- unique(data.frame(id = data[[id]], reason = reason))
  split <- sum(duplicated(pairs$id))
  if (split > 0) {
    cli::cli_abort(
      c(
        "{what} must give one value per participant.",
        x = "{split} value{?s} of {.code {id}} {?has/have} rows that
             disagree."
      ),
      call = call
    )
  }
  invisible()
}

count_units <- function(data, rows, id) {
  if (is.null(id)) sum(rows) else dplyr::n_distinct(data[[id]][rows])
}

# what count_units() counts: without an id, all that is known is rows
unit_word <- function(id) {
  if (is.null(id)) "row" else "participant"
}
