overlaps <- function(a, b) {
  a$left < b$right && b$left < a$right && a$top < b$bottom && b$top < a$bottom
}

# 1 em in inches at the default label size
em <- consort_style()$label_size / 72

test_that("a diagram has a natural size that holds every box without overlap", {
  layout <- layout_of(test_consort())
  boxes <- layout$boxes

  expect_gt(layout$width, 2)
  expect_gt(layout$height, 1.5)
  expect_true(all(boxes$left > 0 & boxes$left + boxes$w < layout$width))
  expect_true(all(boxes$top > 0 & boxes$top + boxes$h < layout$height))

  rects <- lapply(boxes$name, function(nm) box_named(layout, nm))
  pairs <- utils::combn(length(rects), 2)
  clash <- apply(pairs, 2, function(p) overlaps(rects[[p[[1]]]], rects[[p[[2]]]]))
  expect_false(any(clash))
})

test_that("rows are stacked with the row gap between them", {
  layout <- layout_of(test_consort())
  style <- consort_style()

  full <- box_named(layout, ".full")
  excluded <- box_named(layout, "excluded")
  consented <- box_named(layout, "consented")

  expect_equal(excluded$top - full$bottom, style$row_gap * em)
  expect_equal(consented$top - excluded$bottom, style$row_gap * em)
})

test_that("arms are the same size and symmetric about the main column", {
  layout <- layout_of(test_consort())
  style <- consort_style()

  main <- box_named(layout, "consented")
  arm_a <- box_named(layout, "arm_a")
  arm_b <- box_named(layout, "arm_b")

  expect_equal(main$cx - arm_a$cx, arm_b$cx - main$cx)
  expect_equal(arm_a$right - arm_a$left, arm_b$right - arm_b$left)
  expect_equal(arm_a$bottom - arm_a$top, arm_b$bottom - arm_b$top)
  # nothing else is in their row, so they sit one column gap apart
  expect_equal(arm_b$left - arm_a$right, style$col_gap * em)
})

test_that("without equal_columns boxes keep their own widths", {
  layout <- layout_of(test_consort(), equal_columns = FALSE)

  main <- box_named(layout, "consented")
  arm_a <- box_named(layout, "arm_a")
  arm_b <- box_named(layout, "arm_b")

  expect_lt(arm_a$right - arm_a$left, arm_b$right - arm_b$left)
  # the column lines stay symmetric all the same
  expect_equal(main$cx - arm_a$cx, arm_b$cx - main$cx)
  expect_gte(arm_b$left - arm_a$right, consort_style()$col_gap * em - 1e-9)
})

test_that("boxes in one column share a width", {
  layout <- layout_of(test_consort())

  full <- box_named(layout, ".full")
  consented <- box_named(layout, "consented")

  expect_equal(full$right - full$left, consented$right - consented$left)
  expect_equal(full$cx, consented$cx)
})

test_that("a side box hangs one column gap off the main column's line", {
  layout <- layout_of(test_consort())

  full <- box_named(layout, ".full")
  excluded <- box_named(layout, "excluded")

  expect_equal(excluded$left - full$cx, consort_style()$col_gap * em)
})

test_that("a side box next to a main box clears the box, and side boxes align", {
  consort <- test_cohort() |>
    consort_box_add(".full", row = 1) |>
    consort_box_add("excluded", row = 1, col = "side") |>
    consort_box_add("consented", row = 2, label = "C") |>
    consort_box_add("other", row = 2, col = "side", label = "A much longer side box label") |>
    consort_arrow_add(start = ".full", end = "excluded") |>
    consort_arrow_add(start = "consented", end = "other")
  layout <- layout_of(consort, equal_columns = FALSE)

  full <- box_named(layout, ".full")
  excluded <- box_named(layout, "excluded")
  other <- box_named(layout, "other")

  expect_equal(excluded$left - full$right, consort_style()$col_gap * em)
  expect_equal(excluded$left, other$left)
  expect_equal(excluded$cy, full$cy)
})

test_that("a left box mirrors a side box", {
  consort <- test_cohort() |>
    consort_box_add(".full", row = 1) |>
    consort_box_add("excluded", row = 2, col = "left") |>
    consort_box_add("consented", row = 3) |>
    consort_arrow_add(start = ".full", end = "consented") |>
    consort_arrow_add(start = ".full", end = "excluded")
  layout <- layout_of(consort)

  full <- box_named(layout, ".full")
  excluded <- box_named(layout, "excluded")

  expect_equal(full$cx - excluded$right, consort_style()$col_gap * em)
})

test_that("boxes side by side in grid columns share a height", {
  consort <- test_cohort() |>
    consort_box_add("a", row = 1, col = -1, label = "One line") |>
    consort_box_add("b", row = 1, col = 1, label = "Three\nlines\nhere")
  layout <- layout_of(consort)

  a <- box_named(layout, "a")
  b <- box_named(layout, "b")
  expect_equal(a$bottom - a$top, b$bottom - b$top)
  expect_equal(a$top, b$top)
})

test_that("long labels wrap at box_width", {
  consort <- test_cohort() |>
    consort_box_add(
      "long", row = 1,
      label = "A label that is long enough to need several lines of text"
    )

  wide <- layout_of(consort, box_width = Inf)
  narrow <- layout_of(consort, box_width = 12)

  expect_equal(wide$text[[1]]$n_lines, 1L)
  expect_gt(narrow$text[[1]]$n_lines, 2L)
  expect_lte(narrow$text[[1]]$width, 12 * em)
  expect_lt(narrow$width, wide$width)
  expect_gt(narrow$height, wide$height)
})

test_that("margin stage labels sit left of every box", {
  layout <- layout_of(test_consort())
  stages <- layout$stages

  expect_true(all(stages$margin))
  expect_true(all(stages$left + stages$w < min(layout$boxes$left)))
  # text labels are flush left, and centered on the rows they cover
  expect_equal(stages$left[[1]], stages$left[[2]])
  full <- box_named(layout, ".full")
  consented <- box_named(layout, "consented")
  expect_equal(
    stages$top[[1]] + stages$h[[1]] / 2,
    (full$top + consented$bottom) / 2
  )
})

test_that("a header stage stretches over the columns it spans", {
  consort <- test_cohort() |>
    consort_box_add(".full", row = 1) |>
    consort_box_add("excluded", row = 1, col = "side") |>
    consort_stage_add("Header", row = 0, col = c("main", "side"), fill = "gold")
  layout <- layout_of(consort)

  header <- layout$stages[1, ]
  full <- box_named(layout, ".full")
  excluded <- box_named(layout, "excluded")

  expect_true(header$col_span)
  expect_true(header$badge)
  expect_equal(header$left, full$left)
  expect_equal(header$left + header$w, excluded$right)
  expect_lt(header$top + header$h, full$top)
})

test_that("classic rotated badges stretch over the rows they span", {
  consort <- test_cohort() |>
    consort_box_add(".full", row = 1) |>
    consort_box_add("consented", row = 2) |>
    consort_stage_add("S", row = c(1, 2), angle = 90)

  classic <- layout_of(consort, style = "classic")
  full <- box_named(classic, ".full")
  consented <- box_named(classic, "consented")
  expect_equal(classic$stages$top[[1]], full$top)
  expect_equal(classic$stages$top[[1]] + classic$stages$h[[1]], consented$bottom)

  # a text label keeps its own size
  minimal <- layout_of(consort)
  expect_false(minimal$stages$badge[[1]])
  expect_lt(minimal$stages$h[[1]], consented$bottom - full$top)
})

test_that("arrows run between box edges", {
  layout <- layout_of(test_consort())
  paths <- layout$paths

  full <- box_named(layout, ".full")
  excluded <- box_named(layout, "excluded")
  consented <- box_named(layout, "consented")
  arm_a <- box_named(layout, "arm_a")
  arm_b <- box_named(layout, "arm_b")

  # same column: straight down, bottom edge to top edge
  expect_equal(
    unname(paths[[1]]$points),
    rbind(c(full$cx, full$bottom), c(consented$cx, consented$top))
  )
  expect_true(paths[[1]]$arrow)

  # another column and row: down the main column, then into the box's side
  expect_equal(
    unname(paths[[2]]$points),
    rbind(
      c(full$cx, full$bottom),
      c(full$cx, excluded$cy),
      c(excluded$left, excluded$cy)
    )
  )

  # T-split: a drop to the crossbar, then one arrow into each arm
  bar_y <- arm_a$top - consort_style()$row_gap * em / 2
  expect_equal(
    unname(paths[[3]]$points),
    rbind(c(consented$cx, consented$bottom), c(consented$cx, bar_y))
  )
  expect_false(paths[[3]]$arrow)
  expect_equal(
    unname(paths[[4]]$points),
    rbind(c(consented$cx, bar_y), c(arm_a$cx, bar_y), c(arm_a$cx, arm_a$top))
  )
  expect_equal(
    unname(paths[[5]]$points),
    rbind(c(consented$cx, bar_y), c(arm_b$cx, bar_y), c(arm_b$cx, arm_b$top))
  )
  expect_true(paths[[5]]$arrow)
})

test_that("boxes in one row connect horizontally, and lines have no arrow", {
  consort <- test_cohort() |>
    consort_box_add(".full", row = 1) |>
    consort_box_add("excluded", row = 1, col = "side") |>
    consort_line_add(start = ".full", end = "excluded")
  layout <- layout_of(consort)

  full <- box_named(layout, ".full")
  excluded <- box_named(layout, "excluded")
  expect_equal(
    unname(layout$paths[[1]]$points),
    rbind(c(full$right, full$cy), c(excluded$left, excluded$cy))
  )
  expect_false(layout$paths[[1]]$arrow)
})

test_that("a vector start merges several boxes into one", {
  consort <- test_cohort() |>
    consort_box_add("a", row = 1, col = -1, label = "Arm A") |>
    consort_box_add("b", row = 1, col = 1, label = "Arm B") |>
    consort_box_add("all", row = 2, label = "A box wide enough to sit under both arms") |>
    consort_arrow_add(start = c("a", "b"), end = "all")
  layout <- layout_of(consort)

  a <- box_named(layout, "a")
  b <- box_named(layout, "b")
  all <- box_named(layout, "all")
  bar_y <- all$top - consort_style()$row_gap * em / 2

  expect_equal(
    unname(layout$paths[[1]]$points),
    rbind(c(a$cx, a$bottom), c(a$cx, bar_y), c(all$cx, bar_y))
  )
  expect_equal(
    unname(layout$paths[[2]]$points),
    rbind(c(b$cx, b$bottom), c(b$cx, bar_y), c(all$cx, bar_y))
  )
  expect_false(layout$paths[[1]]$arrow)
  expect_equal(
    unname(layout$paths[[3]]$points),
    rbind(c(all$cx, bar_y), c(all$cx, all$top))
  )
  expect_true(layout$paths[[3]]$arrow)
  # the arms stay close together: the wide box doesn't push them apart
  expect_equal(b$left - a$right, consort_style()$col_gap * em)
})

test_that("a single arrow to another column and row enters from the side", {
  consort <- test_cohort() |>
    consort_box_add("a", row = 1, col = -1, label = "Arm A") |>
    consort_box_add("all", row = 2, label = "All") |>
    consort_arrow_add(start = "a", end = "all")
  layout <- layout_of(consort)

  a <- box_named(layout, "a")
  all <- box_named(layout, "all")
  expect_equal(
    unname(layout$paths[[1]]$points),
    rbind(c(a$cx, a$bottom), c(a$cx, all$cy), c(all$left, all$cy))
  )
  # the box keeps clear of the line running down beside it
  expect_equal(all$left - a$cx, consort_style()$col_gap * em)
})

test_that("giving both sides draws a straight line between them", {
  consort <- test_cohort() |>
    consort_box_add("a", row = 1, col = -1, label = "A") |>
    consort_box_add("b", row = 2, col = 1, label = "B") |>
    consort_arrow_add(start = "a", start_side = "right", end = "b", end_side = "top")
  layout <- layout_of(consort)

  a <- box_named(layout, "a")
  b <- box_named(layout, "b")
  expect_equal(
    unname(layout$paths[[1]]$points),
    rbind(c(a$right, a$cy), c(b$cx, b$top))
  )
})

test_that("a diagram is drawn at natural size, or scaled down to fit", {
  spec <- consort_spec(test_consort())
  style <- consort_style()

  fits <- with_measuring_device({
    natural <- consort_layout_grid(spec, style)
    list(
      natural = natural,
      roomy = consort_fit(spec, style, c(natural$width + 2, natural$height + 2)),
      tight = consort_fit(spec, style, c(natural$width / 2, natural$height))
    )
  })

  expect_equal(fits$roomy$scale, 1)
  expect_equal(fits$roomy$width, fits$natural$width)

  expect_lt(fits$tight$scale, 0.5)
  expect_gt(fits$tight$scale, 0.4)
  expect_lte(fits$tight$width, fits$natural$width / 2)
  # everything shrinks together
  expect_equal(fits$tight$em, fits$tight$scale * fits$natural$em)
  expect_lt(fits$tight$height, fits$natural$height * 0.6)
})

test_that("solve_columns() separates columns only where their rows meet", {
  elements <- data.frame(
    row = c(1, 2, 3, 3),
    key = c(0, 0.25, -1, 1),
    attach = c("center", "right", "center", "center"),
    w = c(4, 3, 2, 2)
  )
  keys <- c(-1, 0, 0.25, 1)
  rows <- 1:3
  no_arrows <- matrix(FALSE, 4, 3)

  x <- solve_columns(elements, keys, rows, no_arrows, gap = 1)
  # arms share row 3: centers 2 + 1 apart, mirrored about the main column
  expect_equal(x[c(1, 2, 4)], c(-1.5, 0, 1.5))
  # the side column only has to clear the line it hangs off
  expect_equal(x[[3]], 1)

  # an arrow running down the main column through row 3 pushes the arms out
  # of its way
  through <- no_arrows
  through[2, 3] <- TRUE
  x <- solve_columns(elements, keys, rows, through, gap = 1)
  expect_equal(x[c(1, 2, 4)], c(-2, 0, 2))
})

test_that("x/y layouts place boxes at their coordinates", {
  spec <- consort_spec(test_consort_xy())
  # what geom_consort() does with the scales: data coordinates to npc
  spec$boxes$x <- spec$boxes$x / 10
  spec$boxes$y <- spec$boxes$y / 20
  spec$edges$x <- spec$edges$x / 10
  spec$edges$y <- spec$edges$y / 20
  panel <- c(6, 4)

  layout <- with_measuring_device(
    consort_layout_coord(spec, consort_style(), panel)
  )
  full <- box_named(layout, "full")
  exclusions <- box_named(layout, "exclusions")
  consented <- box_named(layout, "consented")

  # centered on (0, 20), i.e. the top-left corner of the panel
  expect_equal(c(full$cx, full$cy), c(0, 0))
  expect_equal(c(consented$cx, consented$cy), c(0, 4))
  # hjust = 0 puts the left edge at x
  expect_equal(c(exclusions$left, exclusions$cy), c(6, 2))

  expect_equal(
    unname(layout$paths[[1]]$points),
    rbind(c(full$cx, full$bottom), c(consented$cx, consented$top))
  )
  expect_equal(
    unname(layout$paths[[2]]$points),
    rbind(c(0, 2), c(exclusions$left, exclusions$cy))
  )
})
