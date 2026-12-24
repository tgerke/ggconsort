# a missing condition is an error, not a silent drop

    Code
      cohort_exclude(cohorts, kept = "Kept", x == 1 ~ "x is 1")
    Condition
      Error in `cohort_exclude()`:
      ! `x == 1` is `NA` for 2 participants, so the data doesn't say whether they are excluded.
      i Decide what happens to them in the condition, e.g. with `is.na()` or `%in%`.
    Code
      cohort_exclude(cohorts, kept = "Kept", .by = x)
    Condition
      Error in `cohort_exclude()`:
      ! `.by` is `NA` for 2 participants, so the data doesn't say whether it applies to them.

---

    Code
      cohort_exclude(cohort_start(dplyr::tibble(x = c(1, NA)), "All"), kept = "Kept",
      x == 1 ~ "x is 1")
    Condition
      Error in `cohort_exclude()`:
      ! `x == 1` is `NA` for 1 row, so the data doesn't say whether they are excluded.
      i Decide what happens to them in the condition, e.g. with `is.na()` or `%in%`.

# cohort_exclude() checks its arguments

    Code
      cohort_exclude(mtcars, a = "A", mpg > 20 ~ "Thirsty")
    Condition
      Error in `cohort_exclude()`:
      ! `.data` must be a ggconsort cohort created with `cohort_start()`, not a data frame.
    Code
      cohort_exclude(cohorts, declined == 1 ~ "Declined")
    Condition
      Error in `cohort_exclude()`:
      ! `cohort_exclude()` needs exactly one named string: the cohort that remains and its label.
      i For example, `randomized = "Randomized"`.
    Code
      cohort_exclude(cohorts, a = "A", b = "B", declined == 1 ~ "Declined")
    Condition
      Error in `cohort_exclude()`:
      ! `cohort_exclude()` needs exactly one named string: the cohort that remains and its label.
      i For example, `randomized = "Randomized"`.
    Code
      cohort_exclude(cohorts, a = 1, declined == 1 ~ "Declined")
    Condition
      Error in `cohort_exclude()`:
      ! `cohort_exclude()` needs exactly one named string: the cohort that remains and its label.
      i For example, `randomized = "Randomized"`.
    Code
      cohort_exclude(cohorts, a = "A")
    Condition
      Error in `cohort_exclude()`:
      ! Give the reasons for exclusion either as `condition ~ "reason"` formulas or with `.by`.
      x Neither was supplied.
    Code
      cohort_exclude(cohorts, a = "A", declined == 1 ~ "Declined", .by = reason)
    Condition
      Error in `cohort_exclude()`:
      ! Give the reasons for exclusion either as `condition ~ "reason"` formulas or with `.by`.
      x Both were supplied.
    Code
      cohort_exclude(cohorts, a = "A", "Declined")
    Condition
      Error in `cohort_exclude()`:
      ! Each reason must be a two-sided formula, `condition ~ "reason"`.
      x Got a string.
    Code
      cohort_exclude(cohorts, a = "A", declined == 1 ~ 2)
    Condition
      Error in `cohort_exclude()`:
      ! The reason for `declined == 1` must be a single string.
    Code
      cohort_exclude(cohorts, a = "A", declined ~ "Declined")
    Condition
      Error in `cohort_exclude()`:
      ! `declined` must be `TRUE` or `FALSE` for each row of the cohort.
    Code
      cohort_exclude(cohorts, a = "A", .by = list(1))
    Condition
      Error in `cohort_exclude()`:
      ! `.by` must give one value per row, not 1.
    Code
      cohort_exclude(cohorts, a = "A", .by = id)
    Condition
      Error in `cohort_exclude()`:
      ! A numeric `.by` must be an indicator of 0s and 1s.
    Code
      cohort_exclude(cohorts, a = "A", declined == 1 ~ "Declined", .from = nope)
    Condition
      Error in `cohort_exclude()`:
      ! Can't select the requested cohorts.
      i Defined cohorts: ".full".
      Caused by error in `cohort_exclude()`:
      ! Can't select columns that don't exist.
      x Column `nope` doesn't exist.
    Code
      cohort_exclude(cohorts, a = "A", declined == 1 ~ "D", .excluded = NA)
    Condition
      Error in `cohort_exclude()`:
      ! `.excluded` must be a single string.

# a step can't reuse the names of existing cohorts

    Code
      cohort_exclude(cohort_exclude(screening(), enrolled = "Enrolled", declined ==
      1 ~ "Declined"), enrolled = "Enrolled", ineligible == 1 ~ "Not eligible")
    Condition
      Error in `cohort_exclude()`:
      ! Cohort "enrolled" is already defined.
      i Pick a new name: redefining a cohort would change its count without any sign in the diagram code.

# with several rows per participant, a step decides per participant

    Code
      cohort_exclude(visits, attended = "Attended", ever_missed == 1 ~ "Missed")
    Condition
      Error in `cohort_exclude()`:
      ! The conditions must give one value per participant.
      x 1 value of `id` has rows that disagree.

