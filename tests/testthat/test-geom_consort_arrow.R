test_that("the legacy layers are deprecated", {
  lifecycle::expect_deprecated(geom_consort_arrow())
  lifecycle::expect_deprecated(geom_consort_line(0, 1, 0, 1))
})

test_that("the legacy layers still draw an x/y diagram", {
  skip_if_not_installed("ggtext")
  rlang::local_options(lifecycle_verbosity = "quiet")

  plot <- ggplot2::ggplot(test_consort_xy()) +
    geom_consort_arrow() +
    geom_consort_box() +
    theme_consort(margin_h = 10, margin_v = 2)

  expect_s3_class(plot, "ggplot")
  expect_no_error(with_measuring_device(ggplot2::ggplotGrob(plot)))
})
