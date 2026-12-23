test_that("cohort_pull() returns one cohort as a data frame", {
  consented <- cohort_pull(test_cohort(), consented)

  expect_s3_class(consented, "tbl_df")
  expect_equal(consented$id, 4:10)
})

test_that("cohort_pull() returns a named list for several cohorts", {
  pulled <- cohort_pull(test_cohort(), consented, excluded)

  expect_named(pulled, c("consented", "excluded"))
})

test_that("cohort_pull() explains what it can't find", {
  expect_snapshot(error = TRUE, {
    cohort_pull(mtcars, mpg)
    cohort_pull(test_cohort(), nope)
  })
})
