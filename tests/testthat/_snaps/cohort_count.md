# cohort_count() requires a ggconsort cohort

    Code
      cohort_count(mtcars)
    Condition
      Error in `cohort_count()`:
      ! `.data` must be a ggconsort cohort created with `cohort_start()`, not a data frame.

# cohort_count_bullets() builds a header line with bullets

    Code
      cohort_count_bullets(cohorts, excluded)
    Condition
      Error in `cohort_count_bullets()`:
      ! `cohort_count_bullets()` needs at least two cohorts: a header followed by one or more bullet points.

# reasons are counted per participant and always sum to the header

    Code
      cohort_count_bullets(visits, lost, .by = reason)
    Condition
      Error in `cohort_count_bullets()`:
      ! `reason` must hold one value per participant in cohort "lost".
      x Some values of `id` have more than one.
    Code
      cohort_count_bullets(reason_cohort(), lost, .full, .by = reason)
    Condition
      Error in `cohort_count_bullets()`:
      ! With `.by`, `cohort_count_bullets()` needs exactly one cohort, the header, not 2.
    Code
      cohort_count_bullets(reason_cohort(), lost, .by = nope)
    Condition
      Error in `cohort_count_bullets()`:
      ! Can't select columns that don't exist.
      x Column `nope` doesn't exist.

