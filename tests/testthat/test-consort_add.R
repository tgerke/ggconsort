test_that("consort_box_add() converts a cohort to a ggconsort object", {
  consort <- test_cohort() |>
    consort_box_add("full", row = 1, label = "Assessed")

  expect_s3_class(consort, "ggconsort")
  expect_s3_class(consort, "ggconsort_cohort")
  expect_equal(nrow(consort$consort), 1)
  expect_equal(consort$consort$type, "box")
  expect_equal(consort$consort$name, "full")
})

test_that("consort_box_add() stores hjust/vjust overrides (#24)", {
  rlang::local_options(lifecycle_verbosity = "quiet")
  consort <- test_cohort() |>
    consort_box_add("a", 0, 10, "A") |>
    consort_box_add("b", 0, 0, "B", hjust = 0, vjust = 1)

  expect_equal(consort$consort$hjust, c(NA, 0))
  expect_equal(consort$consort$vjust, c(NA, 1))
})

test_that("consort_arrow_add() and consort_line_add() add typed rows", {
  consort <- test_cohort() |>
    consort_box_add("a", row = 1, label = "A") |>
    consort_box_add("b", row = 2, label = "B") |>
    consort_arrow_add(start = "a", start_side = "bottom", end = "b", end_side = "top") |>
    consort_line_add(start = "a", end = "b")

  expect_equal(consort$consort$type, c("box", "box", "arrow", "line"))
  expect_equal(consort$consort$start_side[[3]], "bottom")
})

test_that("arrows and lines check their arguments", {
  consort <- test_cohort() |>
    consort_box_add("a", row = 1, label = "A") |>
    consort_box_add("b", row = 2, label = "B")

  expect_snapshot(error = TRUE, {
    consort |> consort_arrow_add(start = 1, end = "b")
    consort |> consort_line_add(start = "a", end = TRUE)
    consort |> consort_arrow_add(start = c("a", "b"), end = c("a", "b"))
    consort |> consort_arrow_add(start = "a", end = "b", end_side = "above")
  })
})

test_that("x/y coordinates are deprecated", {
  lifecycle::expect_deprecated(
    consort_box_add(test_cohort(), "a", 0, 10, "A")
  )
  lifecycle::expect_deprecated(
    test_cohort() |>
      consort_box_add("a", row = 1, label = "A") |>
      consort_arrow_add(start_x = 0, start_y = 1, end = "a")
  )
  expect_no_warning(
    test_cohort() |>
      consort_box_add("a", row = 1, label = "A") |>
      consort_box_add("b", row = 2, label = "B") |>
      consort_arrow_add(start = "a", end = "b")
  )
})

test_that("consort_box_add() accepts a row/col grid position", {
  consort <- test_cohort() |>
    consort_box_add("full", row = 1, label = "Assessed") |>
    consort_box_add("side", row = 2, col = "side", label = "Excluded") |>
    consort_box_add("arm", row = 3, col = -1, label = "Arm A")

  expect_equal(consort$consort$row, c(1, 2, 3))
  # a side box belongs to the main column and hangs off its right
  expect_equal(consort$consort$col, c(0, 0, -1))
  expect_equal(consort$consort$attach, c("center", "right", "center"))
  # nominal coordinates keep the ggplot scales finite
  expect_equal(consort$consort$box_x, c(0, 0.25, -1))
  expect_equal(consort$consort$box_y, c(-1, -2, -3))

  left <- test_cohort() |>
    consort_box_add("left", row = 1, col = "left", label = "Left")
  expect_equal(left$consort$attach, "left")
  expect_equal(left$consort$box_x, -0.25)
})

test_that("consort_box_add() rejects ambiguous or missing positions", {
  expect_snapshot(error = TRUE, {
    test_cohort() |> consort_box_add("a", 0, 10, "A", row = 1)
    test_cohort() |> consort_box_add("a", label = "A")
    test_cohort() |> consort_box_add("a", row = 1, col = "middle", label = "A")
    test_cohort() |> consort_box_add("a", row = 1, col = "margin", label = "A")
    test_cohort() |> consort_box_add("a", row = c(1, 2), label = "A")
  })
})

test_that("consort_box_add() checks names and labels", {
  expect_snapshot(error = TRUE, {
    test_cohort() |> consort_box_add(c("a", "b"), row = 1, label = "A")
    test_cohort() |> consort_box_add("a", row = 1, label = c("A", "B"))
    test_cohort() |>
      consort_box_add("a", row = 1, label = "A") |>
      consort_box_add("a", row = 2, label = "Again")
  })
})

test_that("consort_stage_add() stores badges and row spans", {
  consort <- test_cohort() |>
    consort_box_add("a", row = 1, label = "A") |>
    consort_stage_add("Screening", row = c(1, 3), angle = 90)

  stage <- consort$consort[consort$consort$type == "stage", ]
  expect_equal(stage$row, 1)
  expect_equal(stage$row2, 3)
  # the default "margin" column is a sentinel resolved by
  # create_consort_data() once every box position is known
  expect_equal(stage$col, -Inf)
  expect_equal(stage$angle, 90)
  # no fill of its own: the style decides how the label looks
  expect_equal(stage$stage_fill, NA_character_)
  expect_snapshot(error = TRUE, {
    test_cohort() |> consort_stage_add("x", row = "one")
    test_cohort() |> consort_stage_add(c("x", "y"), row = 1)
    test_cohort() |> consort_stage_add("x", row = 1, angle = "vertical")
    test_cohort() |> consort_stage_add("x", row = 1, col = "middle")
  })
})

test_that("stage labels can sit in or span the grid columns", {
  consort <- test_cohort() |>
    consort_box_add("a", row = 1, label = "A") |>
    consort_stage_add("Header", row = 0, col = c("main", "side"), fill = "gold") |>
    consort_stage_add("Left", row = 1, col = "left")

  stages <- consort$consort[consort$consort$type == "stage", ]
  expect_equal(stages$col, c(0, -0.25))
  expect_equal(stages$col2, c(0.25, -0.25))
  expect_equal(stages$stage_fill, c("gold", NA))
})

test_that("a vector `end` marks arrows as a T-split group", {
  consort <- test_cohort() |>
    consort_box_add("main", row = 1, label = "Main") |>
    consort_box_add("a", row = 2, col = -1, label = "A") |>
    consort_box_add("b", row = 2, col = 1, label = "B") |>
    consort_arrow_add(start = "main", end = c("a", "b"))

  arrows <- consort$consort[consort$consort$type == "arrow", ]
  expect_equal(nrow(arrows), 2)
  expect_equal(arrows$tee_group, rep("main-tee", 2))
})

test_that("a vector `start` marks arrows as a merge group", {
  consort <- test_cohort() |>
    consort_box_add("a", row = 1, col = -1, label = "A") |>
    consort_box_add("b", row = 1, col = 1, label = "B") |>
    consort_box_add("all", row = 2, label = "All") |>
    consort_arrow_add(start = c("a", "b"), end = "all")

  arrows <- consort$consort[consort$consort$type == "arrow", ]
  expect_equal(arrows$start, c("a", "b"))
  expect_equal(arrows$tee_group, rep("all-merge", 2))
})

test_that("consort_box_add() labels boxes automatically from cohort names", {
  consort <- test_cohort() |>
    consort_box_add("consented", row = 1)

  box <- consort$consort[consort$consort$type == "box", ]
  expect_equal(box$label, "Consented (n = 7)")

  # the source data is a cohort too
  full <- test_cohort() |> consort_box_add(".full", row = 1)
  expect_equal(full$consort$label, "Assessed for eligibility (n = 10)")
})

test_that("automatic labels need a cohort with a label", {
  unlabeled <- dplyr::tibble(id = 1:3) |>
    cohort_start() |>
    cohort_define(first = .full |> dplyr::filter(id == 1))

  expect_snapshot(error = TRUE, {
    test_cohort() |> consort_box_add("mystery", row = 1)
    unlabeled |> consort_box_add("first", row = 1)
  })
})

test_that("a hand-written count that contradicts the cohort is flagged", {
  expect_snapshot({
    box <- test_cohort() |>
      consort_box_add("consented", row = 1, label = "Consented (n = 9)")
  })
  expect_equal(box$consort$label, "Consented (n = 9)")

  expect_no_warning(
    test_cohort() |>
      consort_box_add("consented", row = 1, label = "Consented (n=7, 70%)")
  )
  expect_no_warning(
    test_cohort() |> consort_box_add("consented", row = 1, label = "Consented")
  )
  big <- dplyr::tibble(id = seq_len(1200)) |>
    cohort_start("Assessed") |>
    cohort_define(everyone = .full)
  expect_no_warning(
    consort_box_add(big, "everyone", row = 1, label = "All (n = 1,200)")
  )
  expect_no_warning(
    consort_box_add(big, "everyone", row = 1, label = "All (n = 1 200)")
  )
})

test_that("consort_box_add() stores per-box style overrides", {
  consort <- test_cohort() |>
    consort_box_add(
      "a", row = 1, label = "A",
      fill = "grey90", color = "red", text_color = "blue"
    ) |>
    consort_box_add("b", row = 2, label = "B")

  boxes <- consort$consort[consort$consort$type == "box", ]
  expect_equal(boxes$box_fill, c("grey90", NA))
  expect_equal(boxes$border_color, c("red", NA))
  expect_equal(boxes$text_color, c("blue", NA))
})

test_that("stage badges span columns and resolve the margin column", {
  consort <- test_cohort() |>
    consort_box_add("a", row = 1, col = -1, label = "A") |>
    consort_box_add("b", row = 1, col = 1, label = "B") |>
    consort_stage_add("Header", row = 1, col = c(-1, 1)) |>
    consort_stage_add("Margin", row = 1)

  data <- create_consort_data(consort)
  stages <- data[data$type == "stage", ]

  # the header spans columns -1..1 and is centered between them
  expect_equal(stages$col[1], -1)
  expect_equal(stages$col2[1], 1)
  expect_equal(stages$x[1], 0)

  # the default "margin" column resolves to one left of the leftmost box
  expect_equal(stages$col[2], -2)
  expect_equal(stages$col2[2], -2)

  expect_snapshot(
    error = TRUE,
    test_cohort() |> consort_stage_add("x", row = 1, col = c(0, 1, 2))
  )
})
