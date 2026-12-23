is_cohort <- function(x) {
  inherits(x, "ggconsort_cohort")
}

assert_cohort <- function(x, arg = rlang::caller_arg(x),
                          call = rlang::caller_env()) {
  if (!is_cohort(x)) {
    cli::cli_abort(
      "{.arg {arg}} must be a ggconsort cohort created with
      {.fn cohort_start}, not {.obj_type_friendly {x}}.",
      call = call
    )
  }
}

# participants when an id column was declared, rows otherwise
cohort_size <- function(.data, cohort) {
  if (is.null(.data$id)) {
    nrow(cohort)
  } else {
    dplyr::n_distinct(cohort[[.data$id]])
  }
}

resolve_id <- function(id, data, call = rlang::caller_env()) {
  if (rlang::quo_is_null(id)) {
    return(NULL)
  }
  pos <- tidyselect::eval_select(id, data, error_call = call)
  if (length(pos) != 1) {
    cli::cli_abort(
      "{.arg id} must select exactly one column, not {length(pos)}.",
      call = call
    )
  }
  name <- names(data)[[pos]]
  if (anyNA(data[[name]])) {
    cli::cli_abort(
      c(
        "The {.arg id} column {.code {name}} has missing values.",
        i = "Every row needs an id so that participants can be counted."
      ),
      call = call
    )
  }
  name
}

check_cohort_data <- function(.data, cohort, name,
                              call = rlang::caller_env()) {
  if (!is.data.frame(cohort)) {
    cli::cli_abort(
      "Cohort {.val {name}} must be a data frame, not
      {.obj_type_friendly {cohort}}.",
      call = call
    )
  }
  id <- .data$id
  if (is.null(id)) {
    return(invisible())
  }
  if (!id %in% names(cohort)) {
    cli::cli_abort(
      c(
        "Cohort {.val {name}} has lost the id column {.code {id}}.",
        i = "Keep {.code {id}} in every cohort so that participants can be
             counted."
      ),
      call = call
    )
  }
  if (anyNA(cohort[[id]])) {
    cli::cli_abort(
      "Cohort {.val {name}} has missing values in the id column
      {.code {id}}.",
      call = call
    )
  }
  unknown <- setdiff(cohort[[id]], .data$data$.full[[id]])
  if (length(unknown)) {
    cli::cli_abort(
      c(
        "Cohort {.val {name}} is not a subset of the source data.",
        x = "{length(unknown)} value{?s} of {.code {id}} not found in
             {.code .full}."
      ),
      call = call
    )
  }
  invisible()
}

cohort_add <- function(.data, name, cohort, call = rlang::caller_env()) {
  if (name %in% names(.data$data)) {
    cli::cli_abort(
      c(
        "Cohort {.val {name}} is already defined.",
        i = "Pick a new name: redefining a cohort would change its count
             without any sign in the diagram code."
      ),
      call = call
    )
  }
  .data$data[[name]] <- cohort
  .data
}

# `expr` is usually `rlang::expr(c(...))`, so it has to be evaluated where
# the caller's dots live
select_cohorts <- function(.data, expr, env = rlang::caller_env(),
                           call = rlang::caller_env()) {
  rlang::try_fetch(
    tidyselect::eval_select(
      expr,
      rlang::set_names(names(.data$data)),
      env = env,
      error_call = call
    ),
    error = function(cnd) {
      cli::cli_abort(
        c(
          "Can't select the requested cohorts.",
          i = "Defined cohorts: {.val {names(.data$data)}}."
        ),
        parent = cnd,
        call = call
      )
    }
  )
}
