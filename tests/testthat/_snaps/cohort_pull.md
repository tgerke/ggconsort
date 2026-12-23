# cohort_pull() explains what it can't find

    Code
      cohort_pull(mtcars, mpg)
    Condition
      Error in `cohort_pull()`:
      ! `.data` must be a ggconsort cohort created with `cohort_start()`, not a data frame.
    Code
      cohort_pull(test_cohort(), nope)
    Condition
      Error in `cohort_pull()`:
      ! Can't select the requested cohorts.
      i Defined cohorts: ".full", "consented", and "excluded".
      Caused by error in `cohort_pull()`:
      ! Can't select columns that don't exist.
      x Column `nope` doesn't exist.

