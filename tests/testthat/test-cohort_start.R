test_that("cohort_start() stores the source data, label, and id column", {
  cohorts <- cohort_start(trial_data, "Assessed for eligibility", id = id)

  expect_s3_class(cohorts, "ggconsort_cohort")
  expect_equal(cohorts$data$.full, trial_data)
  expect_equal(cohorts$labels$.full, "Assessed for eligibility")
  expect_equal(cohorts$id, "id")
  expect_null(cohort_start(trial_data)$id)
})

test_that("cohort_start() validates its inputs", {
  expect_snapshot(error = TRUE, {
    cohort_start(1:10)
    cohort_start(trial_data, label = c("a", "b"))
    cohort_start(trial_data, id = nope)
    cohort_start(trial_data, id = c(id, declined))
    cohort_start(dplyr::tibble(id = c(1, NA)), id = id)
  })
})

test_that("with an id, counts are participants rather than rows", {
  visits <- dplyr::tibble(
    id = rep(1:10, each = 3),
    visit = rep(1:3, times = 10),
    declined = rep(c(1, 0), times = c(9, 21))
  )
  by_row <- visits |>
    cohort_start("Assessed") |>
    cohort_define(consented = .full |> dplyr::filter(declined == 0))
  by_id <- visits |>
    cohort_start("Assessed", id = id) |>
    cohort_define(consented = .full |> dplyr::filter(declined == 0))

  expect_equal(cohort_count_int(by_row), c(.full = 30L, consented = 21L))
  expect_equal(cohort_count_int(by_id), c(.full = 10L, consented = 7L))
})

test_that("the print method describes rows or ids", {
  expect_snapshot({
    test_cohort()
    cohort_start(trial_data, "Assessed for eligibility", id = id)
  })
})
