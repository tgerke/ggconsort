test_that("cohort_define() adds cohorts that can build on earlier ones", {
  cohorts <- test_cohort()

  expect_named(cohorts$data, c(".full", "consented", "excluded"))
  expect_equal(nrow(cohorts$data$consented), 7)
  expect_equal(nrow(cohorts$data$excluded), 3)
})

test_that("definitions see variables from the calling environment", {
  define_with_cutoff <- function(cutoff) {
    dplyr::tibble(id = 1:10) |>
      cohort_start() |>
      cohort_define(low = .full |> dplyr::filter(id <= cutoff))
  }

  expect_equal(nrow(define_with_cutoff(4)$data$low), 4)
})

test_that("cohort_define() refuses to redefine a cohort", {
  expect_snapshot(error = TRUE, {
    test_cohort() |>
      cohort_define(consented = .full |> dplyr::filter(declined == 1))
    test_cohort() |> cohort_define(.full = consented)
  })
})

test_that("cohort_define() needs named data frames", {
  expect_snapshot(error = TRUE, {
    test_cohort() |> cohort_define(.full |> dplyr::filter(declined == 1))
    test_cohort() |> cohort_define(n_declined = sum(.full$declined))
    cohort_define(mtcars, a = .full)
  })
})

test_that("with an id, cohorts must keep it and stay within the source", {
  cohorts <- dplyr::tibble(id = 1:5, x = 1) |> cohort_start(id = id)

  expect_snapshot(error = TRUE, {
    cohorts |> cohort_define(no_id = .full |> dplyr::select(x))
    cohorts |>
      cohort_define(extra = dplyr::bind_rows(.full, dplyr::tibble(id = 6:7)))
    cohorts |>
      cohort_define(
        missing = dplyr::bind_rows(.full, dplyr::tibble(id = NA))
      )
  })
})

test_that("a grouped definition also defines one cohort per group", {
  cohorts <- trial_data |>
    cohort_start(id = id) |>
    cohort_define(
      arm = .full |>
        dplyr::filter(!is.na(treatment)) |>
        dplyr::group_by(treatment)
    )

  expect_named(cohorts$data, c(".full", "arm", "arm.drug_a", "arm.drug_b"))
  expect_equal(
    cohort_count_int(cohorts),
    c(.full = 1200L, arm = 938L, arm.drug_a = 469L, arm.drug_b = 469L)
  )
  expect_false(dplyr::is_grouped_df(cohorts$data$arm))
  expect_false(dplyr::is_grouped_df(cohorts$data$arm.drug_a))
  expect_equal(unique(cohorts$data$arm.drug_b$treatment), "Drug B")
})
