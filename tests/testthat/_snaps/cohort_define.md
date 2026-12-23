# cohort_define() refuses to redefine a cohort

    Code
      cohort_define(test_cohort(), consented = dplyr::filter(.full, declined == 1))
    Condition
      Error in `cohort_define()`:
      ! Cohort "consented" is already defined.
      i Pick a new name: redefining a cohort would change its count without any sign in the diagram code.
    Code
      cohort_define(test_cohort(), .full = consented)
    Condition
      Error in `cohort_define()`:
      ! Cohort ".full" is already defined.
      i Pick a new name: redefining a cohort would change its count without any sign in the diagram code.

# cohort_define() needs named data frames

    Code
      cohort_define(test_cohort(), dplyr::filter(.full, declined == 1))
    Condition
      Error in `cohort_define()`:
      ! All items in `...` must be named.
    Code
      cohort_define(test_cohort(), n_declined = sum(.full$declined))
    Condition
      Error in `cohort_define()`:
      ! Cohort "n_declined" must be a data frame, not a number.
    Code
      cohort_define(mtcars, a = .full)
    Condition
      Error in `cohort_define()`:
      ! `.data` must be a ggconsort cohort created with `cohort_start()`, not a data frame.

# with an id, cohorts must keep it and stay within the source

    Code
      cohort_define(cohorts, no_id = dplyr::select(.full, x))
    Condition
      Error in `cohort_define()`:
      ! Cohort "no_id" has lost the id column `id`.
      i Keep `id` in every cohort so that participants can be counted.
    Code
      cohort_define(cohorts, extra = dplyr::bind_rows(.full, dplyr::tibble(id = 6:7)))
    Condition
      Error in `cohort_define()`:
      ! Cohort "extra" is not a subset of the source data.
      x 2 values of `id` not found in `.full`.
    Code
      cohort_define(cohorts, missing = dplyr::bind_rows(.full, dplyr::tibble(id = NA)))
    Condition
      Error in `cohort_define()`:
      ! Cohort "missing" has missing values in the id column `id`.

