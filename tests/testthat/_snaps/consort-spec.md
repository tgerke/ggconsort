# consort_spec() validates the diagram

    Code
      consort_spec(test_cohort())
    Condition
      Error:
      ! `.data` must be a ggconsort object with diagram elements added by `consort_box_add()`, `consort_arrow_add()`, or `consort_line_add()`.
    Code
      consort_spec(consort_arrow_add(consort_box_add(test_cohort(), "consented", row = 1),
      start = "consented", end = "nowhere"))
    Condition
      Error:
      ! Can't connect boxes that don't exist.
      x No box is named "nowhere".
      i Boxes in this diagram: "consented".

