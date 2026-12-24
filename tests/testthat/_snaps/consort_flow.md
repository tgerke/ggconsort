# consort_flow() needs a single chain of steps

    Code
      consort_flow(test_cohort())
    Condition
      Error in `consort_flow()`:
      ! There are no exclusion steps to draw.
      i Add them with `cohort_exclude()`.
    Code
      consort_flow(mtcars)
    Condition
      Error in `consort_flow()`:
      ! `.data` must be a ggconsort cohort created with `cohort_start()`, not a data frame.
    Code
      consort_flow(branching)
    Condition
      Error in `consort_flow()`:
      ! `consort_flow()` draws a single chain, in which each step starts from the cohort the previous one left.
      x These steps start from ".full", "consented", and ".full".
      i Lay out a branching flow with `consort_box_add()`.

