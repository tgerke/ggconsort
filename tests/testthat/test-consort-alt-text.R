test_that("consort_alt_text() reads the diagram row by row under its stages", {
  expect_equal(
    consort_alt_text(test_consort()),
    paste(
      "Flow diagram.",
      "Enrollment: Assessed for eligibility (n = 10).",
      "Declined to participate (n = 3).",
      "Consented (n = 7).",
      "Allocation: Arm A (n = 3).",
      "Arm B, the longer one (n = 4)."
    )
  )
})

test_that("bullets are introduced by their header and markup is dropped", {
  cohorts <- test_cohort()
  consort <- cohorts |>
    consort_box_add(
      "summary", row = 1,
      label = paste(
        "**Assessed** (n = 10)",
        cohort_count_bullets(cohorts, .full, excluded, consented),
        sep = "<br>"
      )
    )

  expect_equal(
    consort_alt_text(consort),
    paste(
      "Flow diagram.",
      "Assessed (n = 10);",
      "Assessed for eligibility (n = 10):",
      "Declined to participate (n = 3); Consented (n = 7)."
    )
  )
})

test_that("ggplot() sets the alt text on the plot", {
  consort <- test_consort()

  expect_equal(
    ggplot2::get_alt_text(ggplot2::ggplot(consort)),
    consort_alt_text(consort)
  )
})

test_that("x/y diagrams are read from the top down", {
  expect_equal(
    consort_alt_text(test_consort_xy()),
    paste(
      "Flow diagram.",
      "Assessed for eligibility (n = 10).",
      "Declined to participate (n = 3).",
      "Consented (n = 7)."
    )
  )
})

test_that("a header bar is read in its place, before the boxes under it", {
  consort <- test_cohort() |>
    consort_box_add("consented", row = 1) |>
    consort_box_add("excluded", row = 1, col = "side") |>
    consort_stage_add(
      "Identification of studies", row = 0, col = c("main", "side"),
      fill = "gold"
    ) |>
    consort_stage_add("Screening", row = 1, angle = 90)

  expect_equal(
    consort_alt_text(consort),
    paste(
      "Flow diagram.",
      "Identification of studies.",
      "Screening: Consented (n = 7).",
      "Declined to participate (n = 3)."
    )
  )
})

test_that("consort_alt_text() needs a diagram", {
  expect_snapshot(error = TRUE, {
    consort_alt_text(test_cohort())
    consort_alt_text(mtcars)
  })
})
