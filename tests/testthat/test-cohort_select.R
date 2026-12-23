test_that("cohort_select() keeps the source data and the chosen cohorts", {
  selected <- cohort_select(test_cohort(), consented)

  expect_s3_class(selected, "ggconsort_cohort")
  expect_named(selected$data, c(".full", "consented"))
  expect_named(selected$labels, c(".full", "consented"))
})

test_that("cohort_select() accepts tidyselect helpers", {
  selected <- cohort_select(test_cohort(), dplyr::starts_with("ex"))

  expect_named(selected$data, c(".full", "excluded"))
})

test_that("cohort_select() requires a ggconsort cohort", {
  expect_snapshot(error = TRUE, cohort_select(mtcars, mpg))
})
