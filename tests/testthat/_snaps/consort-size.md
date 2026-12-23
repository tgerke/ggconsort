# consort_size() needs a row/column diagram

    Code
      consort_size(test_consort_xy())
    Condition
      Error in `consort_size()`:
      ! Only row/column diagrams have a natural size. This one places its boxes at `x`/`y` coordinates.
    Code
      consort_size(mtcars)
    Condition
      Error in `consort_size()`:
      ! `x` must be a ggconsort object or a ggplot made from one, not a data frame.
    Code
      consort_size(ggplot2::ggplot(mtcars))
    Condition
      Error in `consort_size()`:
      ! `x` is a ggplot without a `geom_consort()` layer.
    Code
      consort_size(plot(test_consort()), label_size = 12)
    Condition
      Error in `consort_size()`:
      ! `...` must be empty.
      x Problematic argument:
      * label_size = 12

