# turns a cohort into a ggconsort object the first time an element is added
consort_start <- function(.data) {
  if (inherits(.data, "ggconsort")) {
    return(.data)
  }

  assert_cohort(.data, call = rlang::caller_env())

  .data[["consort"]] <- list()
  class(.data) <- c("ggconsort", class(.data))

  .data
}
