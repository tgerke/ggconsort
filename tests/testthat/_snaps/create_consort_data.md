# create_consort_data() requires a ggconsort object

    Code
      create_consort_data(mtcars)
    Condition
      Error in `create_consort_data()`:
      ! `.data` must be a ggconsort object with diagram elements added by `consort_box_add()`, `consort_arrow_add()`, or `consort_line_add()`.
    Code
      create_consort_data(test_cohort())
    Condition
      Error in `create_consort_data()`:
      ! `.data` must be a ggconsort object with diagram elements added by `consort_box_add()`, `consort_arrow_add()`, or `consort_line_add()`.

# layout modes cannot be mixed

    Code
      create_consort_data(consort_box_add(consort_box_add(test_cohort(), "a", row = 1,
      label = "A"), "b", 0, 0, "B"))
    Condition
      Error in `create_consort_data()`:
      ! All boxes must use the same layout: either `row`/`col` grid positions or `x`/`y` coordinates, not a mixture.
    Code
      create_consort_data(consort_stage_add(consort_box_add(test_cohort(), "a", 0, 10,
      "A"), "Stage", row = 1))
    Condition
      Error in `create_consort_data()`:
      ! `consort_stage_add()` requires a row/column layout; give your boxes `row`/`col` positions.
    Code
      create_consort_data(consort_arrow_add(consort_box_add(test_cohort(), "a", row = 1,
      label = "A"), start_x = 0, start_y = 10, end = "a", end_side = "top"))
    Condition
      Error in `create_consort_data()`:
      ! Explicit arrow/line coordinates (`start_x`, `end_y`, ...) are not available in a row/column layout; connect boxes by name instead.

# arrows and lines must connect boxes that exist

    Code
      create_consort_data(consort_arrow_add(consort, start = "full", end = "consentd"))
    Condition
      Error in `create_consort_data()`:
      ! Can't connect boxes that don't exist.
      x No box is named "consentd".
      i Boxes in this diagram: "full" and "consented".
    Code
      create_consort_data(consort_line_add(consort, start = "nope", end = c("full",
        "also_nope")))
    Condition
      Error in `create_consort_data()`:
      ! Can't connect boxes that don't exist.
      x No box is named "nope" and "also_nope".
      i Boxes in this diagram: "full" and "consented".
    Code
      create_consort_data(consort_arrow_add(consort, start = "full"))
    Condition
      Error in `create_consort_data()`:
      ! Every arrow and line needs a `start` and an `end`.
      x 1 of them is missing one.
      i Name the boxes to connect.
    Code
      create_consort_data(consort_arrow_add(consort_box_add(test_cohort(), "a", 0, 10,
      "A"), start = "a", end_x = 5))
    Condition
      Error in `create_consort_data()`:
      ! Every arrow and line needs a `start` and an `end`.
      x 1 of them is missing one.
      i Name a box, or give both coordinates.

