#' The CONSORT flow diagram of a randomized trial, in one call
#'
#' Builds the participant flow diagram of the CONSORT 2025 statement from
#' participant-level data: enrollment, allocation to each arm, follow-up,
#' and analysis, with the reasons for each loss where the data records them.
#' It defines the cohorts, labels them, and lays out the boxes, arrows, and
#' stage labels, for any number of arms.
#'
#' @section What goes where:
#' Each argument fills one part of the CONSORT 2025 template.
#'
#' | Argument | Stage | Line in the diagram |
#' |---|---|---|
#' | `excluded` | Enrollment | Excluded, with reasons |
#' | `arm` | Allocation | Allocated to each arm |
#' | `not_received` | Allocation | Received, and did not receive, the allocated intervention |
#' | `discontinued` | Follow-up | Discontinued intervention |
#' | `lost` | Follow-up | Lost to follow-up for primary outcome |
#' | `not_analyzed` | Analysis | Analyzed for primary outcome, and excluded from analysis |
#'
#' Leave an argument out and its lines are left out. The statement expects a
#' diagram to be adapted to the trial: a surgical trial may have no
#' discontinuations, and the number assessed for eligibility is not always
#' known. If nobody in `.data` lacks an `arm` and `excluded` is not given,
#' the diagram starts at randomization.
#'
#' @section Describing a loss:
#' `excluded`, `not_received`, `discontinued`, `lost`, and `not_analyzed`
#' each say which participants were affected and, ideally, why. Each can be:
#'
#' * a column of reasons, which is missing or blank for participants who
#'   were not affected;
#' * a logical or 0/1 indicator, or an expression that gives one, such as
#'   `FASFL != "Y"` (the diagram then shows the count without reasons);
#' * a vector of `condition ~ "reason"` formulas, tried in order as in
#'   [dplyr::case_when()].
#'
#' Reasons from a factor are listed in the order of its levels, reasons from
#' formulas in the order written, and others from most to least frequent.
#'
#' `not_received`, `discontinued`, `lost`, and `not_analyzed` are read for
#' randomized participants only.
#' `excluded` covers the participants with no `arm`: one of them without a
#' reason is counted under "Other reasons", and a reason for someone who has
#' an `arm` is an error.
#'
#' @section The cohorts:
#' The result holds the cohorts behind the diagram, so an analysis can use
#' the same data frames the diagram counted. `randomized` and
#' `not_randomized` cover enrollment. For each arm there are `allocated`,
#' `received`, `not_received`, `discontinued`, `lost`, `analyzed`, and
#' `not_analyzed`, named with the arm in lower snake case after a dot:
#' `analyzed.drug_a`, for example. Pull one with [cohort_pull()]. Cohorts of
#' losses carry the reason in a `.reason` column.
#'
#' @param .data A data frame with one row per participant, or with several
#'   rows per participant and an `id`.
#' @param arm The column holding the allocated arm, as an unquoted name. It
#'   is missing for participants who were not randomized.
#' @param id The column that identifies a participant, as an unquoted name.
#'   See [cohort_start()].
#' @param excluded Reasons for exclusion before randomization. See
#'   "Describing a loss".
#' @param not_received Who did not receive the allocated intervention.
#' @param discontinued Who discontinued the intervention.
#' @param lost Who was lost to follow-up for the primary outcome.
#' @param not_analyzed Who was excluded from the analysis of the primary
#'   outcome.
#' @param labels The wording of the diagram, from [consort_labels()].
#' @param stages Should the stage labels (Enrollment, Allocation, Follow-up,
#'   Analysis) be drawn?
#'
#' @return A `ggconsort` object. Print it to draw the diagram, or style it
#'   with [geom_consort()].
#'
#' @references
#' Hopewell S, Chan A-W, Collins GS, et al. CONSORT 2025 statement: updated
#' guideline for reporting randomised trials. BMJ 2025;389:e081123.
#' \doi{10.1136/bmj-2024-081123}
#'
#' @seealso [cohort_exclude()] and [consort_flow()] for flows that are not
#'   randomized trials, and [consort_box_add()] to lay a diagram out by
#'   hand.
#'
#' @examples
#' study <- consort_trial(
#'   trial_data,
#'   arm = treatment,
#'   id = id,
#'   excluded = c(
#'     declined == 1 ~ "Declined to participate",
#'     prior_chemo == 1 ~ "Prior chemotherapy",
#'     bone_mets == 1 ~ "Bone metastasis"
#'   ),
#'   not_received = not_received_reason,
#'   discontinued = discontinued_reason,
#'   lost = lost_to_followup_reason,
#'   not_analyzed = not_analyzed_reason
#' )
#'
#' study
#'
#' # the population analyzed in one arm
#' cohort_pull(study, analyzed.drug_a)
#'
#' # the wording of the official template, in its classic look
#' consort_trial(
#'   trial_data,
#'   arm = treatment,
#'   id = id,
#'   not_analyzed = not_analyzed == 1,
#'   labels = consort_labels(spelling = "UK")
#' ) |>
#'   plot(style = "classic")
#' @export
consort_trial <- function(.data, arm, id = NULL, excluded = NULL,
                          not_received = NULL, discontinued = NULL,
                          lost = NULL, not_analyzed = NULL,
                          labels = consort_labels(), stages = TRUE) {
  if (!is.data.frame(.data)) {
    cli::cli_abort(
      "{.arg .data} must be a data frame, not {.obj_type_friendly {(.data)}}."
    )
  }
  if (!inherits(labels, "consort_labels")) {
    cli::cli_abort("{.arg labels} must come from {.fn consort_labels}.")
  }
  if (!rlang::is_bool(stages)) {
    cli::cli_abort("{.arg stages} must be {.code TRUE} or {.code FALSE}.")
  }

  study <- cohort_start(.data, labels$assessed, id = {{ id }})
  id <- study$id

  arm_pos <- tidyselect::eval_select(rlang::enquo(arm), .data)
  if (length(arm_pos) != 1) {
    cli::cli_abort(
      "{.arg arm} must select exactly one column, not {length(arm_pos)}."
    )
  }
  arm_values <- .data[[arm_pos]]
  arms <- if (is.factor(arm_values)) {
    levels(droplevels(arm_values))
  } else {
    sort(unique(as.character(arm_values[!is.na(arm_values)])))
  }
  if (!length(arms)) {
    cli::cli_abort(
      "Nobody has a value of {.arg arm}, so there is nobody to allocate."
    )
  }
  suffix <- to_snake_case(arms)
  if (anyDuplicated(suffix) || !all(nzchar(suffix))) {
    cli::cli_abort(c(
      "Can't make distinct cohort names from the values of {.arg arm}.",
      x = "{.val {arms}} become{?s/} {.val {suffix}}."
    ))
  }
  arm_values <- as.character(arm_values)
  randomized <- !is.na(arm_values)
  check_one_per_participant(arm_values, .data, id, "`arm`", rlang::current_env())

  # ---- who was lost where, and why ----------------------------------------
  slot <- function(quo, arg, rows, required = rows) {
    if (rlang::quo_is_null(quo)) {
      return(NULL)
    }
    value <- rlang::eval_tidy(quo, data = .data)
    is_formulas <- rlang::is_formula(value) ||
      (is.list(value) && length(value) && all(vapply(value, rlang::is_formula, NA)))
    if (is_formulas) {
      if (rlang::is_formula(value)) {
        value <- list(value)
      }
      reasons_from_formulas(
        value, .data, id, env = rlang::quo_get_env(quo),
        rows = rows, required = required, arg = arg,
        call = rlang::caller_env()
      )
    } else {
      reasons_from_values(
        value, .data, id, arg, rows = rows, call = rlang::caller_env()
      )
    }
  }
  everyone <- rep(TRUE, nrow(.data))
  # A screening condition is evaluated for everyone, so that one met by a
  # randomized participant is caught below, but it only has to be known for
  # those who were not randomized.
  screening <- slot(
    rlang::enquo(excluded), "excluded", everyone, required = !randomized
  )
  losses <- list(
    not_received = slot(rlang::enquo(not_received), "not_received", randomized),
    discontinued = slot(rlang::enquo(discontinued), "discontinued", randomized),
    lost = slot(rlang::enquo(lost), "lost", randomized),
    not_analyzed = slot(rlang::enquo(not_analyzed), "not_analyzed", randomized)
  )

  # ---- enrollment ---------------------------------------------------------
  add <- function(study, name, rows, label, reasons = NULL) {
    cohort <- .data[rows, , drop = FALSE]
    if (!is.null(reasons)) {
      cohort$.reason <- factor(reasons$reason[rows], levels = reasons$levels)
    }
    study <- cohort_add(study, name, cohort, call = rlang::caller_env())
    study$labels[[name]] <- label
    study
  }

  if (!is.null(screening)) {
    conflict <- randomized & !is.na(screening$reason)
    if (any(conflict)) {
      n <- count_units(.data, conflict, id)
      unit <- unit_word(id)
      cli::cli_abort(c(
        "{n} {unit}{cli::qty(n)}{?s} {?has/have} both an {.arg arm} and a
        reason for exclusion.",
        i = "{.arg excluded} describes participants who were not randomized."
      ))
    }
    unexplained <- !randomized & is.na(screening$reason)
    screening$reason[unexplained] <- labels$other_reasons
    if (any(unexplained)) {
      screening$levels <- union(screening$levels, labels$other_reasons)
    }
  }
  show_screening <- !is.null(screening) || any(!randomized)

  study <- add(study, "randomized", randomized, labels$randomized)
  if (show_screening) {
    study <- add(
      study, "not_randomized", !randomized, labels$excluded,
      if (!is.null(screening) && screening$described) screening
    )
  }

  # ---- one set of cohorts per arm -----------------------------------------
  affected <- lapply(losses, function(loss) {
    if (is.null(loss)) NULL else randomized & !is.na(loss$reason)
  })
  both <- function(a, b) {
    if (is.null(affected[[a]]) || is.null(affected[[b]])) {
      return(0L)
    }
    count_units(.data, affected[[a]] & affected[[b]], id)
  }
  n_both <- both("not_received", "discontinued")
  if (n_both > 0) {
    unit <- unit_word(id)
    cli::cli_warn(c(
      "{n_both} {unit}{cli::qty(n_both)}{?s} {?is/are} recorded both as not
      receiving the intervention and as discontinuing it.",
      i = "The diagram counts them in both lines."
    ))
  }

  for (i in seq_along(arms)) {
    in_arm <- randomized & arm_values == arms[[i]]
    name <- function(cohort) paste0(cohort, ".", suffix[[i]])
    study <- add(
      study, name("allocated"), in_arm,
      as.character(glue::glue_data(list(arm = arms[[i]]), labels$allocated))
    )
    for (loss in names(losses)) {
      if (is.null(losses[[loss]])) {
        next
      }
      hit <- in_arm & affected[[loss]]
      complement <- c(not_received = "received", not_analyzed = "analyzed")
      if (loss %in% names(complement)) {
        kept <- complement[[loss]]
        study <- add(study, name(kept), in_arm & !hit, labels[[kept]])
      }
      study <- add(
        study, name(loss), hit, labels[[loss]],
        if (losses[[loss]]$described) losses[[loss]]
      )
    }
  }

  # ---- the diagram --------------------------------------------------------
  described <- vapply(
    losses, function(loss) !is.null(loss) && loss$described, logical(1)
  )
  given <- !vapply(losses, is.null, logical(1))
  box_text <- function(...) paste(c(...), collapse = "\n")
  lines <- function(cohort, loss = NULL) {
    cohort_lines(
      study, cohort,
      reasons = !is.null(loss) && described[[loss]],
      # every arm lists the same reasons, zero counts included
      keep_empty = TRUE
    )
  }

  out <- study
  row <- 1
  if (show_screening) {
    out <- out |>
      consort_box_add(".full", row = 1) |>
      consort_box_add(
        "not_randomized", row = 2, col = "side",
        label = box_text(cohort_lines(
          study, "not_randomized",
          reasons = !is.null(screening) && screening$described
        ))
      ) |>
      consort_box_add("randomized", row = 3) |>
      consort_arrow_add(start = ".full", end = "randomized") |>
      consort_arrow_add(start = ".full", end = "not_randomized")
    row <- 3
  } else {
    out <- consort_box_add(out, "randomized", row = 1)
  }
  enrollment_rows <- c(1, row)

  cols <- arm_columns(length(arms))
  allocation_row <- row + 1
  has_followup <- given[["discontinued"]] || given[["lost"]]
  followup_row <- if (has_followup) allocation_row + 1
  has_analysis <- given[["not_analyzed"]]
  analysis_row <- if (has_analysis) allocation_row + 1 + has_followup

  for (i in seq_along(arms)) {
    name <- function(cohort) paste0(cohort, ".", suffix[[i]])
    out <- consort_box_add(
      out, name("allocated"), row = allocation_row, col = cols[[i]],
      label = box_text(
        lines(name("allocated")),
        if (given[["not_received"]]) {
          c(lines(name("received")), lines(name("not_received"), "not_received"))
        }
      )
    )
    last <- name("allocated")
    if (has_followup) {
      out <- out |>
        consort_box_add(
          name("followup"), row = followup_row, col = cols[[i]],
          label = box_text(
            if (given[["discontinued"]]) {
              lines(name("discontinued"), "discontinued")
            },
            if (given[["lost"]]) lines(name("lost"), "lost")
          )
        ) |>
        consort_arrow_add(start = last, end = name("followup"))
      last <- name("followup")
    }
    if (has_analysis) {
      out <- out |>
        consort_box_add(
          name("analyzed"), row = analysis_row, col = cols[[i]],
          label = box_text(
            lines(name("analyzed")),
            lines(name("not_analyzed"), "not_analyzed")
          )
        ) |>
        consort_arrow_add(start = last, end = name("analyzed"))
    }
  }
  out <- consort_arrow_add(
    out, start = "randomized", end = paste0("allocated.", suffix)
  )

  if (stages) {
    out <- out |>
      consort_stage_add(labels$stages[[1]], row = enrollment_rows) |>
      consort_stage_add(labels$stages[[2]], row = allocation_row)
    if (has_followup) {
      out <- consort_stage_add(out, labels$stages[[3]], row = followup_row)
    }
    if (has_analysis) {
      out <- consort_stage_add(out, labels$stages[[4]], row = analysis_row)
    }
  }
  out
}

# grid columns for k arms, symmetric about the main column: -1 and 1 for two
# arms, -1, 0, 1 for three, -2, -1, 1, 2 for four
arm_columns <- function(k) {
  half <- k %/% 2
  if (k %% 2 == 1) {
    seq(-half, half)
  } else {
    c(seq(-half, -1), seq_len(half))
  }
}

#' Wording for a CONSORT diagram
#'
#' The labels [consort_trial()] puts in its boxes and stage labels. Start
#' from American or British spelling and replace any label by name.
#'
#' `spelling = "UK"` gives the wording of the official CONSORT 2025
#' template ("Randomised", "Analysed for primary outcome", "Enrolment").
#'
#' @param spelling `"US"` (the default) or `"UK"`.
#' @param assessed The starting box.
#' @param excluded The box of participants excluded before randomization.
#' @param other_reasons The reason shown for excluded participants who have
#'   none.
#' @param randomized The box of randomized participants.
#' @param allocated The first line of each arm. `{arm}` is replaced with the
#'   name of the arm.
#' @param received,not_received The lines on receipt of the allocated
#'   intervention.
#' @param discontinued,lost The lines of the follow-up box.
#' @param analyzed,not_analyzed The lines of the analysis box.
#' @param stages The four stage labels, in order.
#'
#' @return A list of labels, for the `labels` argument of
#'   [consort_trial()].
#'
#' @examples
#' consort_labels(spelling = "UK")$randomized
#'
#' # a single-arm study with its own wording
#' consort_labels(
#'   randomized = "Enrolled",
#'   allocated = "Treated with {arm}",
#'   lost = "Withdrew from the study"
#' )$allocated
#' @export
consort_labels <- function(spelling = c("US", "UK"), assessed = NULL,
                           excluded = NULL, other_reasons = NULL,
                           randomized = NULL, allocated = NULL,
                           received = NULL, not_received = NULL,
                           discontinued = NULL, lost = NULL, analyzed = NULL,
                           not_analyzed = NULL, stages = NULL) {
  spelling <- rlang::arg_match(spelling)
  uk <- spelling == "UK"

  labels <- list(
    assessed = "Assessed for eligibility",
    excluded = "Excluded",
    other_reasons = "Other reasons",
    randomized = if (uk) "Randomised" else "Randomized",
    allocated = "Allocated to {arm}",
    received = "Received allocated intervention",
    not_received = "Did not receive allocated intervention",
    discontinued = "Discontinued intervention",
    lost = "Lost to follow-up for primary outcome",
    analyzed = if (uk) {
      "Analysed for primary outcome"
    } else {
      "Analyzed for primary outcome"
    },
    not_analyzed = "Excluded from analysis",
    stages = c(
      if (uk) "Enrolment" else "Enrollment",
      "Allocation", "Follow-up", "Analysis"
    )
  )

  custom <- Filter(
    Negate(is.null),
    list(
      assessed = assessed, excluded = excluded,
      other_reasons = other_reasons, randomized = randomized,
      allocated = allocated, received = received,
      not_received = not_received, discontinued = discontinued, lost = lost,
      analyzed = analyzed, not_analyzed = not_analyzed
    )
  )
  for (name in names(custom)) {
    if (!rlang::is_string(custom[[name]])) {
      cli::cli_abort("{.arg {name}} must be a single string.")
    }
    labels[[name]] <- custom[[name]]
  }
  if (!is.null(stages)) {
    if (!is.character(stages) || length(stages) != 4 || anyNA(stages)) {
      cli::cli_abort("{.arg stages} must be four strings, one per stage.")
    }
    labels$stages <- stages
  }

  structure(labels, class = "consort_labels")
}
