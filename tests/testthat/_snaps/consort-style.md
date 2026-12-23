# geom_consort() checks its style arguments

    Code
      geom_consort(style = "fancy")
    Condition
      Error in `geom_consort()`:
      ! `style` must be one of "minimal" or "classic", not "fancy".
    Code
      geom_consort(label_size = -1)
    Condition
      Error in `geom_consort()`:
      ! `label_size` must be a single positive number.
    Code
      geom_consort(box_padding = "a")
    Condition
      Error in `geom_consort()`:
      ! `box_padding` must be a single non-negative number.
    Code
      geom_consort(row_gap = c(1, 2))
    Condition
      Error in `geom_consort()`:
      ! `row_gap` must be a single non-negative number.
    Code
      geom_consort(equal_columns = "yes")
    Condition
      Error in `geom_consort()`:
      ! `equal_columns` must be `TRUE` or `FALSE`.

