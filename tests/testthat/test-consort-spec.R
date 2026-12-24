test_that("consort_spec() splits a diagram into boxes, edges, and stages", {
  spec <- consort_spec(test_consort())

  expect_equal(spec$mode, "grid")
  expect_named(spec, c("mode", "boxes", "edges", "stages"))

  expect_equal(
    spec$boxes$name,
    c(".full", "excluded", "consented", "arm_a", "arm_b")
  )
  expect_equal(spec$boxes$row, c(1, 2, 3, 4, 4))
  expect_equal(spec$boxes$col, c(0, 0, 0, -1, 1))
  expect_equal(
    spec$boxes$attach,
    c("center", "right", "center", "center", "center")
  )
  expect_equal(spec$boxes$label[[1]], "Assessed for eligibility (n = 10)")

  expect_equal(spec$edges$start, c(".full", ".full", "consented", "consented"))
  expect_equal(spec$edges$end, c("consented", "excluded", "arm_a", "arm_b"))
  expect_equal(spec$edges$tee, c(NA, NA, "consented-tee", "consented-tee"))
  expect_true(all(spec$edges$arrow))

  expect_equal(spec$stages$label, c("Enrollment", "Allocation"))
  expect_equal(spec$stages$row, c(1, 4))
  expect_equal(spec$stages$row2, c(3, 4))
  expect_equal(spec$stages$col, c(-Inf, -Inf))
  expect_equal(spec$stages$angle, c(0, 0))
  expect_true(all(is.na(spec$stages$fill)))
})

test_that("a diagram of boxes alone has empty edges and stages", {
  spec <- test_cohort() |>
    consort_box_add("consented", row = 1) |>
    consort_spec()

  expect_equal(nrow(spec$boxes), 1)
  expect_equal(nrow(spec$edges), 0)
  expect_equal(nrow(spec$stages), 0)
})

test_that("x/y diagrams keep their coordinates and have no T-splits", {
  spec <- consort_spec(test_consort_xy())

  expect_equal(spec$mode, "coord")
  expect_equal(spec$boxes$x, c(0, 10, 0))
  expect_equal(spec$boxes$y, c(20, 10, 0))
  expect_equal(spec$boxes$hjust, c(NA, 0, NA))
  expect_equal(spec$edges$x, c(NA, 0))
  expect_equal(spec$edges$y, c(NA, 10))
  expect_true(all(is.na(spec$edges$tee)))
})

test_that("consort_spec() validates the diagram", {
  expect_snapshot(error = TRUE, {
    consort_spec(test_cohort())
    test_cohort() |>
      consort_box_add("consented", row = 1) |>
      consort_arrow_add(start = "consented", end = "nowhere") |>
      consort_spec()
  })
})

test_that("an x/y diagram of boxes alone still has a spec and draws", {
  rlang::local_options(lifecycle_verbosity = "quiet")
  consort <- test_cohort() |> consort_box_add("a", 0, 10, "A")

  spec <- consort_spec(consort)
  expect_equal(spec$mode, "coord")
  expect_equal(nrow(spec$edges), 0)

  path <- tempfile(fileext = ".pdf")
  on.exit(unlink(path))
  expect_no_error(ggplot2::ggsave(path, consort, width = 3, height = 2))
})

test_that("<br> in a stage label is a line break", {
  consort <- test_cohort() |>
    consort_box_add("consented", row = 1) |>
    consort_stage_add("Identification<br>of studies", row = 1) |>
    consort_stage_add("Screening <BR/> of records", row = 1, col = "side")

  expect_equal(
    consort_spec(consort)$stages$label,
    c("Identification\nof studies", "Screening\nof records")
  )
  layout <- layout_of(consort)
  expect_equal(layout$stages$h[[1]], 2 * layout$line_height)
})
