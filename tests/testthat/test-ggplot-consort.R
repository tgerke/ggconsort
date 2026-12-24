test_that("plotting a cohort without consort elements is an error", {
  expect_snapshot(error = TRUE, ggplot2::ggplot(test_cohort()))
})

test_that("ggplot() carries the diagram in its data", {
  plot <- ggplot2::ggplot(test_consort())

  expect_s3_class(plot, "ggplot")
  expect_equal(plot$data$spec[[1]], consort_spec(test_consort()))
  expect_length(plot$layers, 0)
})

test_that("plot() returns a ggplot and passes style arguments on", {
  plot <- plot(test_consort(), style = "classic", label_size = 8)

  expect_s3_class(plot, "ggplot")
  expect_equal(plot$layers[[1]]$geom_params$style$label_size, 8)
  expect_equal(plot$layers[[1]]$geom_params$style$box_color, "black")
})

test_that("print() draws the diagram and returns it invisibly", {
  path <- tempfile(fileext = ".pdf")
  grDevices::pdf(path)
  on.exit({
    grDevices::dev.off()
    unlink(path)
  })
  consort <- test_consort()

  expect_invisible(printed <- print(consort))
  expect_identical(printed, consort)
})

test_that("ggsave() works directly on a ggconsort object (#26)", {
  path <- tempfile(fileext = ".pdf")
  on.exit(unlink(path), add = TRUE)

  ggplot2::ggsave(path, test_consort(), width = 5, height = 4)

  expect_true(file.exists(path))
})

test_that("theme_consort() is a void theme with the requested margins", {
  theme <- theme_consort(margin_h = 2, margin_v = 1, margin_unit = "cm")

  expect_s3_class(theme, "theme")
  expect_equal(as.numeric(theme$plot.margin), c(1, 2, 1, 2))
  expect_equal(grid::unitType(theme$plot.margin), rep("cm", 4))
})
