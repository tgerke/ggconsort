check_cohorts <- function(id = TRUE) {
  data <- dplyr::tibble(id = 1:10, x = c(1, 1, 1, 2, 2, 2, 3, 3, NA, NA))
  start <- if (id) cohort_start(data, id = id) else cohort_start(data)
  start |>
    cohort_define(
      one = .full |> dplyr::filter(x == 1),
      two = .full |> dplyr::filter(x == 2),
      three = .full |> dplyr::filter(x == 3),
      unknown = .full |> dplyr::filter(is.na(x)),
      low = .full |> dplyr::filter(x <= 2),
      known = .full |> dplyr::filter(!is.na(x))
    )
}

test_that("cohort_check() passes cohorts that add up, invisibly", {
  cohorts <- check_cohorts()

  expect_invisible(checked <- cohort_check(cohorts, .full, one, two, three, unknown))
  expect_identical(checked, cohorts)
  expect_no_error(cohort_check(cohorts, known, one, two, three))
  expect_no_error(cohort_check(cohorts, low, one, two))
  expect_no_error(cohort_check(cohorts, .full, known, unknown))
})

test_that("cohort_check() reports what doesn't add up", {
  cohorts <- check_cohorts()

  expect_snapshot(error = TRUE, {
    # a filter dropped the missing values
    cohort_check(cohorts, .full, one, two, three)
    # overlapping parts
    cohort_check(cohorts, known, low, one, two, three)
    # a part that is not within the whole
    cohort_check(cohorts, low, one, two, three)
  })
})

test_that("without an id only the counts can be compared", {
  cohorts <- check_cohorts(id = FALSE)

  expect_no_error(cohort_check(cohorts, .full, one, two, three, unknown))
  expect_snapshot(error = TRUE, cohort_check(cohorts, .full, one, two, three))
})

test_that("parts can be selected with tidyselect", {
  cohorts <- check_cohorts()

  expect_no_error(cohort_check(cohorts, known, dplyr::any_of(c("one", "two", "three"))))
})

test_that("cohort_check() checks its arguments", {
  cohorts <- check_cohorts()

  expect_snapshot(error = TRUE, {
    cohort_check(mtcars, mpg, cyl)
    cohort_check(cohorts, c(one, two), three)
    cohort_check(cohorts, .full)
    cohort_check(cohorts, .full, nope)
  })
})
