# arrows and lines check their arguments

    Code
      consort_arrow_add(consort, start = 1, end = "b")
    Condition
      Error in `consort_arrow_add()`:
      ! `start` must be the name of a box, not a number.
    Code
      consort_line_add(consort, start = "a", end = TRUE)
    Condition
      Error in `consort_line_add()`:
      ! `end` must be the name of a box, not `TRUE`.
    Code
      consort_arrow_add(consort, start = c("a", "b"), end = c("a", "b"))
    Condition
      Error in `consort_arrow_add()`:
      ! Only one of `start` and `end` can name several boxes.
    Code
      consort_arrow_add(consort, start = "a", end = "b", end_side = "above")
    Condition
      Error in `consort_arrow_add()`:
      ! `end_side` must be one of "left", "right", "top", or "bottom".

# consort_box_add() rejects ambiguous or missing positions

    Code
      consort_box_add(test_cohort(), "a", 0, 10, "A", row = 1)
    Condition
      Error in `consort_box_add()`:
      ! Supply either `x` and `y` or `row`/`col` for a box, not both.
    Code
      consort_box_add(test_cohort(), "a", label = "A")
    Condition
      Error in `consort_box_add()`:
      ! A box needs a position: a `row`, with an optional `col`.
    Code
      consort_box_add(test_cohort(), "a", row = 1, col = "middle", label = "A")
    Condition
      Error in `consort_box_add()`:
      ! `col` must be "main", "side", "left", or a single number.
    Code
      consort_box_add(test_cohort(), "a", row = 1, col = "margin", label = "A")
    Condition
      Error in `consort_box_add()`:
      ! `col` must be "main", "side", "left", or a single number.
    Code
      consort_box_add(test_cohort(), "a", row = c(1, 2), label = "A")
    Condition
      Error in `consort_box_add()`:
      ! `row` must be a single number.

# consort_box_add() checks names and labels

    Code
      consort_box_add(test_cohort(), c("a", "b"), row = 1, label = "A")
    Condition
      Error in `consort_box_add()`:
      ! `name` must be a single string.
    Code
      consort_box_add(test_cohort(), "a", row = 1, label = c("A", "B"))
    Condition
      Error in `consort_box_add()`:
      ! `label` must be a single string.
    Code
      consort_box_add(consort_box_add(test_cohort(), "a", row = 1, label = "A"), "a",
      row = 2, label = "Again")
    Condition
      Error in `consort_box_add()`:
      ! A box named "a" already exists.
      i Box names must be unique so that arrows know where to go.

# consort_stage_add() stores badges and row spans

    Code
      consort_stage_add(test_cohort(), "x", row = "one")
    Condition
      Error in `consort_stage_add()`:
      ! `row` must be one row number, or two to span rows.
    Code
      consort_stage_add(test_cohort(), c("x", "y"), row = 1)
    Condition
      Error in `consort_stage_add()`:
      ! `label` must be a single string.
    Code
      consort_stage_add(test_cohort(), "x", row = 1, angle = "vertical")
    Condition
      Error in `consort_stage_add()`:
      ! `angle` must be a single number.
    Code
      consort_stage_add(test_cohort(), "x", row = 1, col = "middle")
    Condition
      Error in `consort_stage_add()`:
      ! `col` must be "main", "side", "left", "margin", or a single number.

# automatic labels need a cohort with a label

    Code
      consort_box_add(test_cohort(), "mystery", row = 1)
    Condition
      Error in `consort_box_add()`:
      ! `label` is missing and "mystery" is not a defined cohort.
      i Name the box after a cohort to label it automatically, or supply `label`.
    Code
      consort_box_add(unlabeled, "first", row = 1)
    Condition
      Error in `consort_box_add()`:
      ! Cohort "first" has no label to show in its box.
      i Add one with `cohort_label()`, or supply `label`.

# a hand-written count that contradicts the cohort is flagged

    Code
      box <- consort_box_add(test_cohort(), "consented", row = 1, label = "Consented (n = 9)")
    Condition
      Warning:
      The label for box "consented" shows n = 9, but cohort "consented" has 7.
      i Leave `label` out to have the count filled in from the data.

# stage badges span columns and resolve the margin column

    Code
      consort_stage_add(test_cohort(), "x", row = 1, col = c(0, 1, 2))
    Condition
      Error in `consort_stage_add()`:
      ! `col` must be one column, or two to span columns.

