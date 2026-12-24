test_that("geom_consort() is a layer carrying its style", {
  layer <- geom_consort(style = "classic", label_size = 9)

  expect_s3_class(layer, "Layer")
  expect_s3_class(layer$geom, "GeomConsortDiagram")
  expect_equal(layer$geom_params$style$label_size, 9)
  expect_equal(layer$geom_params$style$stage, "badge")
})

test_that("building and drawing a diagram raises no warnings", {
  plot <- ggplot2::ggplot(test_consort()) +
    geom_consort() +
    theme_consort()

  expect_no_warning(ggplot2::ggplot_build(plot))
  # on a device, so that building the gtable doesn't open Rplots.pdf
  expect_no_warning(with_measuring_device(ggplot2::ggplotGrob(plot)))
})

prisma_like <- function() {
  cohorts <- test_cohort()
  cohorts |>
    consort_box_add(
      "identified", row = 1,
      label = "Records identified from:\nDatabases (n = 8)\nRegisters (n = 2)"
    ) |>
    consort_box_add(
      "removed", row = 1, col = "side",
      label = "Records removed before screening:\n\u2022 Duplicates (n = 2)\n\u2022 Marked ineligible by automation tools, a reason long enough to wrap (n = 1)"
    ) |>
    consort_box_add("consented", row = 2) |>
    consort_box_add("excluded", row = 2, col = "side") |>
    consort_arrow_add(start = "identified", end = "consented") |>
    consort_arrow_add(start = "identified", end = "removed") |>
    consort_arrow_add(start = "consented", end = "excluded") |>
    consort_stage_add(
      "Identification of studies via databases and registers",
      row = 0, col = c("main", "side"), fill = "#ffc000"
    ) |>
    consort_stage_add("Identification", row = 1, angle = 90) |>
    consort_stage_add("Screening", row = 2, angle = 90)
}

test_that("diagrams render consistently", {
  skip_if_not_installed("vdiffr")

  vdiffr::expect_doppelganger("consort-minimal", plot(test_consort()))
  vdiffr::expect_doppelganger(
    "consort-classic", plot(test_consort(), style = "classic")
  )
  vdiffr::expect_doppelganger("prisma-minimal", plot(prisma_like()))
  vdiffr::expect_doppelganger(
    "prisma-classic", plot(prisma_like(), style = "classic")
  )
})

test_that("styled diagrams render consistently", {
  skip_if_not_installed("vdiffr")

  cohorts <- test_cohort()
  consort <- cohorts |>
    consort_box_add(".full", row = 1) |>
    consort_box_add(
      "excluded", row = 2, col = "side",
      fill = "#fde2e2", color = "#8b0000", text_color = "#8b0000"
    ) |>
    consort_box_add(
      "consented", row = 3,
      label = "**Consented** (n = 7)\n- Arm A (n = 3)\n  - Treated (n = 3)\n- Arm B (n = 4)"
    ) |>
    consort_arrow_add(start = ".full", end = "consented") |>
    consort_arrow_add(start = ".full", end = "excluded") |>
    consort_stage_add("Enrollment", row = c(1, 3))

  plot <- ggplot2::ggplot(consort) +
    geom_consort(
      label_size = 12, fill = "grey95", box_color = "grey30", box_r = 0.6,
      linewidth = 0.5, box_padding = 0.9, arrow_length = 3, row_gap = 3,
      col_gap = 4, equal_columns = FALSE
    ) +
    theme_consort() +
    ggplot2::labs(title = "A title", caption = "A caption")

  vdiffr::expect_doppelganger("consort-styled", plot)
})

test_that("merges and three arms render consistently", {
  skip_if_not_installed("vdiffr")

  consort <- test_cohort() |>
    consort_box_add("consented", row = 1) |>
    consort_box_add("a", row = 2, col = -1, label = "Arm A (n = 2)") |>
    consort_box_add("b", row = 2, col = 0, label = "Arm B (n = 2)\n\u2022 Treated (n = 1)") |>
    consort_box_add("c", row = 2, col = 1, label = "Arm C (n = 3)") |>
    consort_box_add("all", row = 3, label = "Analyzed (n = 7)") |>
    consort_arrow_add(start = "consented", end = c("a", "b", "c")) |>
    consort_arrow_add(start = c("a", "b", "c"), end = "all")

  vdiffr::expect_doppelganger("consort-three-arms", plot(consort))
})

test_that("deprecated x/y diagrams still render", {
  skip_if_not_installed("vdiffr")

  plot <- ggplot2::ggplot(test_consort_xy()) +
    geom_consort(style = "classic") +
    theme_consort(margin_h = 10, margin_v = 2)

  vdiffr::expect_doppelganger("consort-xy", plot)
})
