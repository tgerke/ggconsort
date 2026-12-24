# cohort_check() reports what doesn't add up

    Code
      cohort_check(cohorts, .full, one, two, three)
    Condition
      Error in `cohort_check()`:
      ! Cohorts don't add up: .full (10) vs one (3) + two (3) + three (2).
      x 2 participants from ".full" in none of the parts (e.g. `id` 9, 10).
    Code
      cohort_check(cohorts, known, low, one, two, three)
    Condition
      Error in `cohort_check()`:
      ! Cohorts don't add up: known (8) vs low (6) + one (3) + two (3) + three (2).
      x 6 participants in more than one part (e.g. `id` 1, 2, 3).
    Code
      cohort_check(cohorts, low, one, two, three)
    Condition
      Error in `cohort_check()`:
      ! Cohorts don't add up: low (6) vs one (3) + two (3) + three (2).
      x 2 participants in the parts but not in "low" (e.g. `id` 7, 8).

# without an id only the counts can be compared

    Code
      cohort_check(cohorts, .full, one, two, three)
    Condition
      Error in `cohort_check()`:
      ! Cohorts don't add up: .full (10) vs one (3) + two (3) + three (2).
      x The parts sum to 8.
      i Name an `id` column in `cohort_start()` to see which participants are counted twice or not at all.

# cohort_check() checks its arguments

    Code
      cohort_check(mtcars, mpg, cyl)
    Condition
      Error in `cohort_check()`:
      ! `.data` must be a ggconsort cohort created with `cohort_start()`, not a data frame.
    Code
      cohort_check(cohorts, c(one, two), three)
    Condition
      Error in `cohort_check()`:
      ! `whole` must select exactly one cohort.
    Code
      cohort_check(cohorts, .full)
    Condition
      Error in `cohort_check()`:
      ! Name at least one cohort that ".full" splits into.
    Code
      cohort_check(cohorts, .full, nope)
    Condition
      Error in `cohort_check()`:
      ! Can't select the requested cohorts.
      i Defined cohorts: ".full", "one", "two", "three", "unknown", "low", and "known".
      Caused by error in `cohort_check()`:
      ! Can't select columns that don't exist.
      x Column `nope` doesn't exist.

