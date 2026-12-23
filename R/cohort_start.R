#' Initialize a new ggconsort cohort
#'
#' Creates an object with an optional label which stores
#' the originating source data for downstream ggconsort cohorts
#'
#' @section Counting participants:
#' Without `id`, every count in the diagram is a number of rows, which is
#' only the number of participants when the data has one row per
#' participant. Supply `id` and ggconsort counts distinct values of that
#' column instead, so data with several rows per participant (one per visit,
#' say) is still counted correctly. It also checks, as cohorts are defined,
#' that each one keeps the id column and stays a subset of the source data.
#'
#' @param .data A data frame or tibble
#' @param label A label for the source data, such as
#'   `"Assessed for eligibility"`. It is the text of a diagram's first box.
#' @param id The column that identifies a participant (or a record, for a
#'   PRISMA diagram), as an unquoted name. Optional but recommended: see
#'   "Counting participants".
#'
#' @return Returns a \code{ggconsort_cohort} object with
#' \code{$data} and \code{$labels} items
#' @export
#'
#' @examples
#' trial_data |>
#'   cohort_start("Assessed for eligibility", id = id)
cohort_start <- function(.data, label = NULL, id = NULL) {
  if (!is.data.frame(.data)) {
    cli::cli_abort(
      "{.arg .data} must be a data frame, not {.obj_type_friendly {(.data)}}."
    )
  }
  if (!is.null(label) && !rlang::is_string(label)) {
    cli::cli_abort("{.arg label} must be a single string or {.code NULL}.")
  }
  id <- resolve_id(rlang::enquo(id), .data)

  structure(
    list(
      data = list(.full = .data),
      labels = if (!is.null(label)) list(.full = label) else list(),
      id = id
    ),
    class = "ggconsort_cohort"
  )
}

#' @export
print.ggconsort_cohort <- function(x, ...) {
  counts <- cohort_count(x)
  count_full <- dplyr::filter(counts, .data$cohort == ".full")$count
  n_cohorts <- nrow(counts) - 1

  desc_obs <- if (is.null(x$id)) {
    ngettext(
      count_full,
      "A ggconsort cohort of %d observation",
      "A ggconsort cohort of %d observations"
    )
  } else {
    paste0(
      "A ggconsort cohort of %d unique ", x$id,
      ngettext(count_full, " value", " values")
    )
  }
  desc_cohorts <- ngettext(n_cohorts, "with %d cohort", "with %d cohorts")
  description <- sprintf(paste(desc_obs, desc_cohorts), count_full, n_cohorts)
  description <- paste0(description, if (n_cohorts == 0) ".\n" else ":")

  cat(description)
  if (n_cohorts < 1) {
    return(invisible(x))
  }

  for (i in seq_len(min(n_cohorts, 8)) + 1) {
    # first cohort is the ".full" cohort
    cat("\n  - ", counts$cohort[[i]], " (", counts$count[[i]], ")", sep = "")
  }

  if (n_cohorts > 8) {
    cat("\n  ...and", n_cohorts - 8, "more.")
  }
  cat("\n")

  invisible(x)
}

#' @export
summary.ggconsort_cohort <- function(object, ...) {
  cohort_count(object)
}
