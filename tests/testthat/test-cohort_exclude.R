screening <- function() {
  dplyr::tibble(
    id = 1:10,
    declined = c(1, 1, 0, 0, 0, 0, 0, 0, 0, 0),
    ineligible = c(1, 0, 1, 1, 0, 0, 0, 0, 0, 0),
    reason = c("Moved", "", NA, "Died", "Moved", " ", NA, NA, NA, NA)
  ) |>
    cohort_start("Assessed", id = id)
}

test_that("cohort_exclude() splits a cohort into those who remain and the rest", {
  flow <- screening() |>
    cohort_exclude(
      enrolled = "Enrolled",
      declined == 1 ~ "Declined",
      ineligible == 1 ~ "Not eligible"
    )

  expect_named(flow$data, c(".full", "enrolled", "not_enrolled"))
  expect_equal(flow$data$enrolled$id, 5:10)
  expect_equal(flow$data$not_enrolled$id, 1:4)
  expect_equal(flow$labels$enrolled, "Enrolled")
  expect_equal(flow$labels$not_enrolled, "Excluded")
  expect_equal(flow$current, "enrolled")
  expect_no_error(cohort_check(flow, .full, enrolled, not_enrolled))
})

test_that("the first reason that applies is the one recorded", {
  flow <- screening() |>
    cohort_exclude(
      enrolled = "Enrolled",
      declined == 1 ~ "Declined",
      ineligible == 1 ~ "Not eligible"
    )

  # participant 1 both declined and was ineligible
  expect_equal(
    as.character(flow$data$not_enrolled$.reason),
    c("Declined", "Declined", "Not eligible", "Not eligible")
  )
  expect_equal(levels(flow$data$not_enrolled$.reason), c("Declined", "Not eligible"))
  expect_equal(
    cohort_count_bullets(flow, not_enrolled, .by = .reason),
    "Excluded (n = 4)<br>\u2022 Declined (n = 2)<br>\u2022 Not eligible (n = 2)"
  )
})

test_that("each step starts from those who remained, unless told otherwise", {
  flow <- screening() |>
    cohort_exclude(consented = "Consented", declined == 1 ~ "Declined") |>
    cohort_exclude(
      enrolled = "Enrolled", ineligible == 1 ~ "Not eligible",
      .excluded = "Screen failure"
    ) |>
    cohort_exclude(
      eligible = "Eligible", ineligible == 1 ~ "Not eligible",
      .from = .full
    )

  expect_equal(cohort_count_int(flow)[["not_enrolled"]], 2L)
  expect_equal(flow$labels$not_enrolled, "Screen failure")
  expect_equal(cohort_count_int(flow)[["not_eligible"]], 3L)
  expect_equal(
    vapply(flow$flow, function(s) s$from, ""),
    c(".full", "consented", ".full")
  )
})

test_that("reasons can come from a column, where blank means not excluded", {
  flow <- screening() |>
    cohort_exclude(followed = "Followed up", .by = reason)

  expect_equal(flow$data$not_followed$id, c(1L, 4L, 5L))
  # the most frequent reason first
  expect_equal(levels(flow$data$not_followed$.reason), c("Moved", "Died"))
  expect_true(flow$flow[[1]]$described)
})

test_that("a factor of reasons keeps its level order", {
  flow <- screening()
  flow$data$.full$reason <- factor(
    flow$data$.full$reason, levels = c("Died", "Moved", "Never seen")
  )
  flow <- cohort_exclude(flow, followed = "Followed up", .by = reason)

  expect_equal(levels(flow$data$not_followed$.reason), c("Died", "Moved"))
})

test_that("an indicator says who is excluded but not why", {
  flow <- screening() |>
    cohort_exclude(consented = "Consented", .by = declined)

  expect_equal(flow$data$not_consented$id, 1:2)
  expect_false(flow$flow[[1]]$described)

  logical <- screening() |>
    cohort_exclude(consented = "Consented", .by = declined == 1)
  expect_equal(logical$data$not_consented$id, 1:2)
})

test_that("a missing condition is an error, not a silent drop", {
  cohorts <- dplyr::tibble(id = 1:5, x = c(1, 0, NA, 0, NA)) |>
    cohort_start("All", id = id)

  expect_snapshot(error = TRUE, {
    cohorts |> cohort_exclude(kept = "Kept", x == 1 ~ "x is 1")
    cohorts |> cohort_exclude(kept = "Kept", .by = x)
  })

  # without an id the message counts rows, which is all that is known
  expect_snapshot(
    error = TRUE,
    dplyr::tibble(x = c(1, NA)) |>
      cohort_start("All") |>
      cohort_exclude(kept = "Kept", x == 1 ~ "x is 1")
  )

  # a missing value doesn't matter once an earlier reason has applied
  decided <- cohorts |>
    cohort_exclude(kept = "Kept", is.na(x) ~ "x unknown", x == 1 ~ "x is 1")
  expect_equal(cohort_count_int(decided)[["not_kept"]], 3L)
})

test_that("cohort_exclude() checks its arguments", {
  cohorts <- screening()

  expect_snapshot(error = TRUE, {
    cohort_exclude(mtcars, a = "A", mpg > 20 ~ "Thirsty")
    cohorts |> cohort_exclude(declined == 1 ~ "Declined")
    cohorts |> cohort_exclude(a = "A", b = "B", declined == 1 ~ "Declined")
    cohorts |> cohort_exclude(a = 1, declined == 1 ~ "Declined")
    cohorts |> cohort_exclude(a = "A")
    cohorts |> cohort_exclude(a = "A", declined == 1 ~ "Declined", .by = reason)
    cohorts |> cohort_exclude(a = "A", "Declined")
    cohorts |> cohort_exclude(a = "A", declined == 1 ~ 2)
    cohorts |> cohort_exclude(a = "A", declined ~ "Declined")
    cohorts |> cohort_exclude(a = "A", .by = list(1))
    cohorts |> cohort_exclude(a = "A", .by = id)
    cohorts |> cohort_exclude(a = "A", declined == 1 ~ "Declined", .from = nope)
    cohorts |> cohort_exclude(a = "A", declined == 1 ~ "D", .excluded = NA)
  })
})

test_that("a step can't reuse the names of existing cohorts", {
  expect_snapshot(error = TRUE, {
    screening() |>
      cohort_exclude(enrolled = "Enrolled", declined == 1 ~ "Declined") |>
      cohort_exclude(enrolled = "Enrolled", ineligible == 1 ~ "Not eligible")
  })
})

test_that("with several rows per participant, a step decides per participant", {
  visits <- dplyr::tibble(
    id = rep(1:4, each = 2),
    withdrew = c(1, 1, 0, 0, 0, 0, 1, 1),
    ever_missed = c(1, 0, 0, 0, 0, 0, 0, 0)
  ) |>
    cohort_start("All", id = id)

  flow <- cohort_exclude(visits, stayed = "Stayed", withdrew == 1 ~ "Withdrew")
  expect_equal(cohort_count_int(flow), c(.full = 4L, stayed = 2L, not_stayed = 2L))

  expect_snapshot(
    error = TRUE,
    cohort_exclude(visits, attended = "Attended", ever_missed == 1 ~ "Missed")
  )
})
