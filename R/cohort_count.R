#' Count the participants in each ggconsort cohort
#'
#' Counts are distinct values of the `id` column declared in
#' [cohort_start()], or rows when no `id` was given.
#'
#' @param .data A \code{ggconsort_cohort} object
#' @param ... Cohorts to include in the output, can be quoted or unquoted
#'   cohort names, or \pkg{tidyselect} helpers such as
#'   [tidyselect::starts_with()].
#'
#' @return A \code{tibble} with cohort name, count, and label.
#'
#' @describeIn cohort_count Returns a tibble with cohort name, count
#'   and label.
#' @export
#'

cohort_count <- function(.data, ...) {
  assert_cohort(.data)

  cohort <- select_cohorts(.data, rlang::expr(c(...)))

  # computed outside tibble(), where `.data` would be the data pronoun
  sizes <- vapply(
    .data$data,
    function(x) cohort_size(.data, x),
    integer(1),
    USE.NAMES = FALSE
  )
  cohort_names <- names(.data$data)
  counts <- dplyr::tibble(cohort = cohort_names, count = sizes)

  if (length(cohort)) {
    counts <- counts[cohort, ]
  }

  if (!length(.data$labels)) {
    return(counts)
  }

  labels <- list(
    cohort = names(.data$labels),
    label = unname(unlist(.data$labels))
  ) |>
    dplyr::as_tibble()
  dplyr::left_join(counts, labels, by = "cohort")
}

#' @describeIn cohort_count Returns a named vector with cohort counts.
#'
#' @export
cohort_count_int <- function(.data, ...) {
  counts <- cohort_count(.data, ...)

  rlang::set_names(counts$count, counts$cohort)
}

default_label_count <- function(label, count, ...) {
  count <- format(count, big.mark = ",", scientific = FALSE, trim = TRUE)
  glue::glue("{label} (n = {count})")
}

format_counts <- function(label, count, cohort, .label_fn = NULL) {
  .label_fn <- rlang::as_function(.label_fn %||% default_label_count)
  vapply(
    seq_along(label),
    function(i) {
      as.character(
        .label_fn(label = label[[i]], count = count[[i]], cohort = cohort[[i]])
      )
    },
    character(1)
  )
}

#' @describeIn cohort_count Returns a cohort count in "(n = )" or
#'   other custom format. By default, counts are formatted with comma
#'   separators, e.g. "Randomized (n = 5,932,291)". A cohort without a label
#'   is shown under its name.
#'
#' @param .label_fn An optional custom function for formatting cohort counts.
#'   It is called once per cohort with the arguments \code{label},
#'   \code{count}, and \code{cohort}, and should return a single string.
#'
#' @export
#' @examples
#' cohorts <- trial_data |>
#'   cohort_start("Assessed for eligibility", id = id) |>
#'     cohort_define(
#'       consented = .full |> dplyr::filter(declined != 1),
#'       consented_chemonaive = consented |> dplyr::filter(prior_chemo != 1)
#'     ) |>
#'     cohort_label(
#'       consented = "Consented",
#'       consented_chemonaive = "Chemotherapy naive"
#'     )
#'
#' cohorts |>
#'   cohort_count()
#'
#' cohorts |>
#'   cohort_count_adorn()
#'
#' cohorts |>
#'   cohort_count_adorn(
#'     starts_with("consented"),
#'     .label_fn = function(cohort, label, count, ...) {
#'       glue::glue("{count} {label} ({cohort})")
#'     }
#'   )
cohort_count_adorn <- function(.data, ..., .label_fn = NULL) {
  counts <- cohort_count(.data, ...)
  if (!"label" %in% names(counts)) {
    counts$label <- NA_character_
  }
  counts$label <- dplyr::coalesce(counts$label, counts$cohort)

  format_counts(counts$label, counts$count, counts$cohort, .label_fn)
}

#' @describeIn cohort_count Returns a multi-line box label: the first
#'   selected cohort becomes the header line and the rest become bullet
#'   points, e.g. for the "Excluded" box of a CONSORT diagram:
#'   "Excluded (n = 262)" followed by one bulleted line per reason.
#'   Each line is formatted as by `cohort_count_adorn()`. With `.by`, the
#'   bullets are instead the values of a column in the header cohort, so a
#'   box can give reasons without one cohort per reason.
#'
#' @param .by A column of the header cohort holding one reason per
#'   participant, as an unquoted name. The bullets are then its values with
#'   their counts, most frequent first (or in level order, for a factor),
#'   and they always sum to the header count.
#' @param .missing The bullet text for participants whose `.by` value is
#'   missing.
#'
#' @export
#' @examples
#'
#' cohorts |>
#'   cohort_count_bullets(consented, consented_chemonaive)
#'
#' # reasons taken from a column
#' trial_data |>
#'   cohort_start("Assessed for eligibility", id = id) |>
#'   cohort_define(discontinued = .full |> dplyr::filter(discontinued == 1)) |>
#'   cohort_label(discontinued = "Discontinued intervention") |>
#'   cohort_count_bullets(discontinued, .by = discontinued_reason)
cohort_count_bullets <- function(.data, ..., .label_fn = NULL, .by = NULL,
                                 .missing = "Not reported") {
  labels <- cohort_count_adorn(.data, ..., .label_fn = .label_fn)
  .by <- rlang::enquo(.by)

  if (rlang::quo_is_null(.by)) {
    if (length(labels) < 2) {
      cli::cli_abort(
        "{.fn cohort_count_bullets} needs at least two cohorts: a header
        followed by one or more bullet points."
      )
    }
    bullets <- labels[-1]
  } else {
    if (length(labels) != 1) {
      cli::cli_abort(
        "With {.arg .by}, {.fn cohort_count_bullets} needs exactly one
        cohort, the header, not {length(labels)}."
      )
    }
    header <- names(select_cohorts(.data, rlang::expr(c(...))))
    reasons <- count_reasons(.data, header, .by, .missing)
    bullets <- format_counts(
      reasons$reason, reasons$count, rep(header, nrow(reasons)), .label_fn
    )
  }

  # \u2022 is the bullet character (non-ASCII literals fail R CMD check)
  paste0(
    c(labels[1], if (length(bullets)) paste0("\u2022 ", bullets)),
    collapse = "<br>"
  )
}

# one row per value of `by` in a cohort, with the number of participants;
# `keep_empty` also lists the levels of a factor that nobody has
count_reasons <- function(.data, cohort, by, missing, keep_empty = FALSE,
                          call = rlang::caller_env()) {
  df <- .data$data[[cohort]]
  pos <- tidyselect::eval_select(by, df, error_call = call)
  if (length(pos) != 1) {
    cli::cli_abort(
      "{.arg .by} must select exactly one column, not {length(pos)}.",
      call = call
    )
  }
  by_name <- names(df)[[pos]]
  reason <- df[[by_name]]

  if (!is.null(.data$id)) {
    pairs <- unique(data.frame(id = df[[.data$id]], reason = reason))
    if (anyDuplicated(pairs$id)) {
      cli::cli_abort(
        c(
          "{.code {by_name}} must hold one value per participant in cohort
          {.val {cohort}}.",
          x = "Some values of {.code {(.data$id)}} have more than one."
        ),
        call = call
      )
    }
    reason <- pairs$reason
  }

  levels <- if (is.factor(reason)) levels(reason) else NULL
  reason <- as.character(reason)
  counts <- if (keep_empty && !is.null(levels)) {
    table(factor(reason, levels = levels))
  } else {
    table(reason)
  }
  out <- dplyr::tibble(
    reason = names(counts),
    count = as.integer(counts)
  )
  if (is.null(levels)) {
    out <- out[order(-out$count, out$reason), ]
  } else {
    out <- out[order(match(out$reason, levels)), ]
  }
  n_missing <- sum(is.na(reason))
  if (n_missing > 0) {
    out <- dplyr::bind_rows(
      out, dplyr::tibble(reason = missing, count = n_missing)
    )
  }
  out
}
