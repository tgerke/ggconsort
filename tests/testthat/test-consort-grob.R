# draw a plot on a pdf device and return the laid-out diagram grob
drawn_diagram <- function(plot, width = 8, height = 6) {
  path <- tempfile(fileext = ".pdf")
  grDevices::pdf(path, width = width, height = height)
  on.exit({
    grDevices::dev.off()
    unlink(path)
  })
  drawn <- grid::grid.force(ggplot2::ggplotGrob(plot), draw = TRUE)
  grid::getGrob(drawn, "consort_diagram_grob", grep = TRUE)
}

test_that("the diagram is laid out into edges, boxes, text, and stage labels", {
  diagram <- drawn_diagram(plot(test_consort()))
  names <- grid::childNames(diagram)

  # the default style rounds its boxes, so each is its own grob
  expect_equal(sum(grepl("^consort-box-", names)), 5)
  expect_true(all(c("consort-lines", "consort-arrows", "consort-text") %in% names))
  expect_equal(sum(grepl("^consort-stage-text-", names)), 2)
  expect_false(any(grepl("^consort-stage-[0-9]", names)))

  # edges are drawn first, so boxes sit on top of them
  expect_lt(match("consort-arrows", names), match("consort-box-1", names))

  arrows <- grid::getGrob(diagram, "consort-arrows")
  # two plain arrows and the two arms of the T-split
  expect_length(arrows$id.lengths, 4)
  lines <- grid::getGrob(diagram, "consort-lines")
  expect_length(lines$id.lengths, 1)

  text <- grid::getGrob(diagram, "consort-text")
  expect_true("Assessed for eligibility (n = 10)" %in% text$label)
})

test_that("square boxes are one grob, and classic stage labels are badges", {
  diagram <- drawn_diagram(plot(test_consort(), style = "classic"))
  names <- grid::childNames(diagram)

  expect_true("consort-boxes" %in% names)
  expect_equal(sum(grepl("^consort-stage-[0-9]", names)), 2)
  expect_equal(grid::getGrob(diagram, "consort-stage-1")$gp$fill, "#9bc0fc")
})

test_that("a diagram smaller than the device is centered at its natural size", {
  consort <- test_consort()
  size <- consort_size(consort)
  diagram <- drawn_diagram(plot(consort), width = size[["width"]] + 2, height = size[["height"]] + 1)

  text <- grid::getGrob(diagram, "consort-text")
  expect_equal(text$gp$fontsize, consort_style()$label_size)
})

test_that("a diagram larger than the device is scaled down as a whole", {
  diagram <- drawn_diagram(plot(test_consort()), width = 2.5, height = 2.5)

  text <- grid::getGrob(diagram, "consort-text")
  expect_lt(text$gp$fontsize, consort_style()$label_size * 0.7)

  # and still sits inside the 2.5 in panel (positions are in inches)
  expect_equal(unique(grid::unitType(text$x)), "inches")
  x <- as.numeric(text$x)
  y <- as.numeric(text$y)
  expect_true(all(x >= 0 & x <= 2.5 & y >= 0 & y <= 2.5))
})

test_that("per-box colors override the style", {
  consort <- test_cohort() |>
    consort_box_add("consented", row = 1) |>
    consort_box_add(
      "excluded", row = 2,
      fill = "#fde2e2", color = "#8b0000", text_color = "#8b0000"
    )
  diagram <- drawn_diagram(plot(consort, style = "classic"))

  boxes <- grid::getGrob(diagram, "consort-boxes")
  expect_equal(boxes$gp$fill, c("white", "#fde2e2"))
  expect_equal(boxes$gp$col, c("black", "#8b0000"))
  text <- grid::getGrob(diagram, "consort-text")
  expect_equal(text$gp$col, c("black", "#8b0000"))
})

test_that("bullets are drawn as circles, which pdf() can draw in any encoding", {
  consort <- test_cohort() |>
    consort_box_add(
      "excluded", row = 1, text_color = "#8b0000",
      label = "Excluded (n = 3)\n\u2022 Declined (n = 2)\n- Moved (n = 1)"
    )

  # pdf() draws a period, with a warning, for a character outside its
  # encoding, and outside Windows its default encoding has no bullet
  expect_no_warning(diagram <- drawn_diagram(plot(consort)))

  bullets <- grid::getGrob(diagram, "consort-bullets")
  expect_s3_class(bullets, "circle")
  expect_length(bullets$x, 2)
  expect_equal(bullets$gp$fill, rep("#8b0000", 2))

  text <- grid::getGrob(diagram, "consort-text")
  expect_equal(
    text$label, c("Excluded (n = 3)", "Declined (n = 2)", "Moved (n = 1)")
  )
  # each bullet is on the line of its text, and to the left of it
  expect_equal(as.numeric(bullets$y), as.numeric(text$y)[2:3])
  expect_true(all(as.numeric(bullets$x) < as.numeric(text$x)[2:3]))
})

test_that("a panel squeezed to nothing draws nothing instead of failing", {
  plot <- plot(test_consort(), margin_h = 500, margin_v = 500)

  expect_no_error(diagram <- drawn_diagram(plot, width = 3, height = 3))
  expect_length(grid::childNames(diagram), 0)
})
