# plotting a cohort without consort elements is an error

    Code
      ggplot2::ggplot(test_cohort())
    Condition
      Error in `ggplot2::ggplot()`:
      ! This ggconsort cohort has no diagram elements yet. Add them with `consort_box_add()` and `consort_arrow_add()` before plotting.

