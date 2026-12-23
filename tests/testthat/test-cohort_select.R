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

test_that("cohort_select() drops exclusion steps that lost a cohort", {
  flow <- dplyr::tibble(id = 1:6, a = c(1, 0, 0, 0, 0, 0), b = c(0, 1, 0, 0, 0, 0)) |>
    cohort_start("All", id = id) |>
    cohort_exclude(first = "First", a == 1 ~ "A") |>
    cohort_exclude(second = "Second", b == 1 ~ "B")

  kept <- cohort_select(flow, first, not_first)
  expect_length(kept$flow, 1)
  expect_null(kept$current)
  expect_equal(
    consort_spec(consort_flow(kept))$boxes$name,
    c(".full", "not_first", "first")
  )
})
