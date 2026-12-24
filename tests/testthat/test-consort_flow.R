flow_cohorts <- function() {
  dplyr::tibble(
    id = 1:10,
    declined = c(1, 1, 0, 0, 0, 0, 0, 0, 0, 0),
    reason = c(NA, NA, "Too young", "Too young", "No scan", NA, NA, NA, NA, NA),
    lost = c(0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
  ) |>
    cohort_start("Assessed", id = id) |>
    cohort_exclude(consented = "Consented", declined == 1 ~ "Declined") |>
    cohort_exclude(eligible = "Eligible", .by = reason, .excluded = "Not eligible")
}

test_that("consort_flow() lays a chain of exclusions down the main column", {
  spec <- consort_spec(consort_flow(flow_cohorts()))

  expect_equal(
    spec$boxes$name,
    c(".full", "not_consented", "consented", "not_eligible", "eligible")
  )
  expect_equal(spec$boxes$row, 1:5)
  expect_equal(
    spec$boxes$attach,
    c("center", "right", "center", "right", "center")
  )
  expect_equal(spec$edges$start, c(".full", ".full", "consented", "consented"))
  expect_equal(
    spec$edges$end,
    c("consented", "not_consented", "eligible", "not_eligible")
  )
  expect_true(all(spec$edges$arrow))
})

test_that("a single reason labels its box, and several are listed", {
  boxes <- consort_spec(consort_flow(flow_cohorts()))$boxes
  label <- function(name) boxes$label[boxes$name == name]

  expect_equal(label(".full"), "Assessed (n = 10)")
  expect_equal(label("not_consented"), "Declined (n = 2)")
  expect_equal(label("consented"), "Consented (n = 8)")
  expect_equal(
    label("not_eligible"),
    "Not eligible (n = 3)\n\u2022 Too young (n = 2)\n\u2022 No scan (n = 1)"
  )
})

test_that("steps without reasons, or that exclude nobody, show the count", {
  flow <- flow_cohorts() |>
    cohort_exclude(followed = "Followed up", .by = lost) |>
    consort_flow()
  boxes <- consort_spec(flow)$boxes

  expect_equal(boxes$label[boxes$name == "not_followed"], "Excluded (n = 0)")

  indicator <- dplyr::tibble(id = 1:4, gone = c(1, 0, 0, 1)) |>
    cohort_start("All", id = id) |>
    cohort_exclude(kept = "Kept", .by = gone) |>
    consort_flow()
  expect_equal(consort_spec(indicator)$boxes$label[[2]], "Excluded (n = 2)")
})

test_that("the result takes stage labels and draws", {
  flow <- consort_flow(flow_cohorts()) |>
    consort_stage_add("Screening", row = c(1, 5))

  expect_s3_class(flow, "ggconsort")
  expect_equal(nrow(consort_spec(flow)$stages), 1)
  expect_gt(consort_size(flow)[["height"]], 2)
})

test_that("consort_flow() needs a single chain of steps", {
  branching <- flow_cohorts() |>
    cohort_exclude(
      young = "Under 40", declined == 0 ~ "Did not decline", .from = .full
    )

  expect_snapshot(error = TRUE, {
    consort_flow(test_cohort())
    consort_flow(mtcars)
    consort_flow(branching)
  })
})

test_that("a chain can start from a cohort other than the source data", {
  flow <- dplyr::tibble(id = 1:6, arm = rep(c("A", "B"), 3), gone = c(1, 0, 0, 0, 0, 0)) |>
    cohort_start("Screened", id = id) |>
    cohort_define(arm_a = .full |> dplyr::filter(arm == "A")) |>
    cohort_label(arm_a = "Arm A") |>
    cohort_exclude(analyzed = "Analyzed", gone == 1 ~ "Withdrew", .from = arm_a) |>
    consort_flow()

  expect_equal(
    consort_spec(flow)$boxes$label,
    c("Arm A (n = 3)", "Withdrew (n = 1)", "Analyzed (n = 2)")
  )
})
