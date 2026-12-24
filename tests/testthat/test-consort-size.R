test_that("consort_size() reports the natural size in inches", {
  size <- consort_size(test_consort())

  expect_named(size, c("width", "height"))
  expect_gt(size[["width"]], 3)
  expect_lt(size[["width"]], 6)
  expect_gt(size[["height"]], 2)
  expect_lt(size[["height"]], 4)
})

test_that("the size follows the style", {
  consort <- test_consort()

  small <- consort_size(consort)
  large <- consort_size(consort, label_size = 20)
  expect_gt(large[["width"]], small[["width"]] * 1.8)
  expect_gt(large[["height"]], small[["height"]] * 1.8)

  expect_equal(
    consort_size(consort, style = "classic"),
    consort_size(plot(consort, style = "classic"))
  )
})

test_that("titles and margins count toward the size of a ggplot", {
  consort <- test_consort()
  bare <- consort_size(consort)

  titled <- consort_size(plot(consort) + ggplot2::labs(title = "Figure 1"))
  expect_equal(titled[["width"]], bare[["width"]])
  expect_gt(titled[["height"]], bare[["height"]] + 0.1)

  padded <- consort_size(plot(consort, margin_h = 1, margin_v = 1) +
    ggplot2::theme(plot.margin = ggplot2::margin(1, 1, 1, 1, unit = "in")))
  expect_equal(padded[["width"]], bare[["width"]] + 2, tolerance = 0.01)
  expect_equal(padded[["height"]], bare[["height"]] + 2, tolerance = 0.01)
})

test_that("measuring leaves the active graphics device alone", {
  path <- tempfile(fileext = ".pdf")
  grDevices::pdf(path)
  on.exit({
    grDevices::dev.off()
    unlink(path)
  })
  before <- grDevices::dev.cur()

  consort_size(test_consort())

  expect_equal(grDevices::dev.cur(), before)
})

test_that("consort_size() needs a row/column diagram", {
  expect_snapshot(error = TRUE, {
    consort_size(test_consort_xy())
    consort_size(mtcars)
    consort_size(ggplot2::ggplot(mtcars))
    consort_size(plot(test_consort()), label_size = 12)
  })
})

test_that("consort_save() saves at the natural size by default", {
  skip_if_not_installed("ragg")
  path <- tempfile(fileext = ".png")
  on.exit(unlink(path))
  consort <- test_consort()
  size <- consort_size(consort)

  expect_equal(consort_save(path, consort, dpi = 100), path)
  expect_true(file.exists(path))

  # the PNG header holds the pixel dimensions
  bytes <- readBin(path, "raw", 24)
  pixels <- function(i) sum(as.integer(bytes[i:(i + 3)]) * 256^(3:0))
  expect_equal(pixels(17), round(size[["width"]] * 100))
  expect_equal(pixels(21), round(size[["height"]] * 100))
})

test_that("consort_save() takes an explicit width or height", {
  path <- tempfile(fileext = ".pdf")
  on.exit(unlink(path))

  consort_save(path, plot(test_consort(), style = "classic"), width = 9)
  expect_true(file.exists(path))
})
