# cohort_label() rejects unknown cohort names

    Code
      cohort_label(test_cohort(), nonexistent = "Oops")
    Condition
      Error in `cohort_label()`:
      ! Can't label cohorts that are not defined.
      x Unknown cohort: "nonexistent".
      i Defined cohorts: ".full", "consented", and "excluded".

# cohort_label() rejects labels that are not length-1 strings

    Code
      cohort_label(cohorts, consented = 1)
    Condition
      Error in `cohort_label()`:
      ! Every label must be a single string.
      x Not a single string: "consented".
    Code
      cohort_label(cohorts, consented = c("A", "B"))
    Condition
      Error in `cohort_label()`:
      ! Every label must be a single string.
      x Not a single string: "consented".
    Code
      cohort_label(cohorts, consented = NA_character_)
    Condition
      Error in `cohort_label()`:
      ! Every label must be a single string.
      x Not a single string: "consented".
    Code
      cohort_label(cohorts, consented = 1, excluded = "Fine", .full = NULL)
    Condition
      Error in `cohort_label()`:
      ! Every label must be a single string.
      x Not a single string: "consented" and ".full".

