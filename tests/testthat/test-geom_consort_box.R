test_that("geom_consort_box() is deprecated", {
  skip_if_not_installed("ggtext")

  lifecycle::expect_deprecated(geom_consort_box())
})

test_that("geom_consort_box() converts label_size points to mm (#18)", {
  skip_if_not_installed("ggtext")
  rlang::local_options(lifecycle_verbosity = "quiet")

  layer <- geom_consort_box(label_size = 14)

  expect_equal(layer$aes_params$size, 14 / ggplot2::.pt)
})
