test_that("consort_style() starts from a named style", {
  minimal <- consort_style()
  classic <- consort_style("classic")

  expect_equal(minimal$stage, "text")
  expect_equal(classic$stage, "badge")
  expect_equal(classic$stage_fill, "#9bc0fc")
  expect_setequal(names(minimal), names(classic))
})

test_that("overrides replace style values and NULL leaves them alone", {
  custom <- consort_style("classic", list(label_size = 14, fill = NULL))

  expect_equal(custom$label_size, 14)
  expect_equal(custom$fill, "white")
  expect_equal(custom$box_r, 0)
})

test_that("geom_consort() checks its style arguments", {
  expect_snapshot(error = TRUE, {
    geom_consort(style = "fancy")
    geom_consort(label_size = -1)
    geom_consort(box_padding = "a")
    geom_consort(row_gap = c(1, 2))
    geom_consort(equal_columns = "yes")
  })
})
