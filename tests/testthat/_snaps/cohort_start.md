# cohort_start() validates its inputs

    Code
      cohort_start(1:10)
    Condition
      Error in `cohort_start()`:
      ! `.data` must be a data frame, not an integer vector.
    Code
      cohort_start(trial_data, label = c("a", "b"))
    Condition
      Error in `cohort_start()`:
      ! `label` must be a single string or `NULL`.
    Code
      cohort_start(trial_data, id = nope)
    Condition
      Error in `cohort_start()`:
      ! Can't select columns that don't exist.
      x Column `nope` doesn't exist.
    Code
      cohort_start(trial_data, id = c(id, declined))
    Condition
      Error in `cohort_start()`:
      ! `id` must select exactly one column, not 2.
    Code
      cohort_start(dplyr::tibble(id = c(1, NA)), id = id)
    Condition
      Error in `cohort_start()`:
      ! The `id` column `id` has missing values.
      i Every row needs an id so that participants can be counted.

# the print method describes rows or ids

    Code
      test_cohort()
    Output
      A ggconsort cohort of 10 observations with 2 cohorts:
        - consented (7)
        - excluded (3)
    Code
      cohort_start(trial_data, "Assessed for eligibility", id = id)
    Output
      A ggconsort cohort of 1200 unique id values with 0 cohorts.

