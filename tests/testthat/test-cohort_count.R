test_that("cohort_count() counts all cohorts with labels", {
  counts <- cohort_count(test_cohort())

  expect_s3_class(counts, "tbl_df")
  expect_equal(counts$cohort, c(".full", "consented", "excluded"))
  expect_equal(counts$count, c(10L, 7L, 3L))
  expect_equal(
    counts$label,
    c("Assessed for eligibility", "Consented", "Declined to participate")
  )
})

test_that("cohort_count() subsets cohorts with tidyselect", {
  counts <- cohort_count(test_cohort(), dplyr::starts_with("consent"))

  expect_equal(counts$cohort, "consented")
  expect_equal(counts$count, 7L)
})

test_that("cohort_count() requires a ggconsort cohort", {
  expect_snapshot(error = TRUE, cohort_count(mtcars))
})

test_that("cohort_count_int() returns a named integer vector", {
  expect_equal(
    cohort_count_int(test_cohort()),
    c(.full = 10L, consented = 7L, excluded = 3L)
  )
})

test_that("cohort_count_adorn() glues labels and counts", {
  expect_equal(
    cohort_count_adorn(test_cohort(), consented),
    "Consented (n = 7)"
  )
})

test_that("cohort_count_adorn() formats counts with commas (#23)", {
  big_cohort <- dplyr::tibble(id = seq_len(5234)) |>
    cohort_start("Records")

  expect_equal(
    cohort_count_adorn(big_cohort, .full),
    "Records (n = 5,234)"
  )
})

test_that("cohort_count_adorn() accepts a custom .label_fn", {
  out <- cohort_count_adorn(
    test_cohort(),
    consented,
    .label_fn = function(cohort, label, count, ...) {
      glue::glue("{count} {label} ({cohort})")
    }
  )

  expect_equal(as.character(out), "7 Consented (consented)")
})

test_that("cohort_count_adorn() shows an unlabeled cohort under its name", {
  cohorts <- dplyr::tibble(id = 1:3) |>
    cohort_start() |>
    cohort_define(first = .full |> dplyr::filter(id == 1))

  expect_equal(cohort_count_adorn(cohorts), c(".full (n = 3)", "first (n = 1)"))
  expect_equal(
    cohort_count_adorn(cohort_label(cohorts, first = "First"), first),
    "First (n = 1)"
  )
})

test_that("cohort_count_bullets() builds a header line with bullets", {
  cohorts <- test_cohort()

  expect_equal(
    cohort_count_bullets(cohorts, excluded, consented),
    "Declined to participate (n = 3)<br>\u2022 Consented (n = 7)"
  )

  expect_snapshot(error = TRUE, cohort_count_bullets(cohorts, excluded))
})

reason_cohort <- function() {
  dplyr::tibble(
    id = 1:8,
    reason = c("Moved", "Moved", "Moved", "Died", "Died", "Other", NA, NA)
  ) |>
    cohort_start(id = id) |>
    cohort_define(lost = .full) |>
    cohort_label(lost = "Lost to follow-up")
}

test_that("cohort_count_bullets() tabulates reasons from a column", {
  expect_equal(
    cohort_count_bullets(reason_cohort(), lost, .by = reason),
    paste(
      "Lost to follow-up (n = 8)",
      "\u2022 Moved (n = 3)",
      "\u2022 Died (n = 2)",
      "\u2022 Other (n = 1)",
      "\u2022 Not reported (n = 2)",
      sep = "<br>"
    )
  )
})

test_that("reasons follow factor levels and a custom missing label", {
  cohorts <- reason_cohort()
  cohorts$data$lost$reason <- factor(
    cohorts$data$lost$reason,
    levels = c("Other", "Died", "Moved")
  )

  expect_equal(
    cohort_count_bullets(cohorts, lost, .by = reason, .missing = "Unknown"),
    paste(
      "Lost to follow-up (n = 8)",
      "\u2022 Other (n = 1)",
      "\u2022 Died (n = 2)",
      "\u2022 Moved (n = 3)",
      "\u2022 Unknown (n = 2)",
      sep = "<br>"
    )
  )
})

test_that("reasons are counted per participant and always sum to the header", {
  visits <- dplyr::tibble(
    id = rep(1:3, each = 2),
    reason = rep(c("Moved", "Died", "Moved"), each = 2)
  ) |>
    cohort_start(id = id) |>
    cohort_define(lost = .full) |>
    cohort_label(lost = "Lost")

  expect_equal(
    cohort_count_bullets(visits, lost, .by = reason),
    "Lost (n = 3)<br>\u2022 Moved (n = 2)<br>\u2022 Died (n = 1)"
  )

  visits$data$lost$reason[2] <- "Died"
  expect_snapshot(error = TRUE, {
    cohort_count_bullets(visits, lost, .by = reason)
    cohort_count_bullets(reason_cohort(), lost, .full, .by = reason)
    cohort_count_bullets(reason_cohort(), lost, .by = nope)
  })
})
