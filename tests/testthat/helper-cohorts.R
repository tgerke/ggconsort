# a small cohort used across tests: 10 subjects, 3 declined
test_cohort <- function() {
  df <- dplyr::tibble(
    id = 1:10,
    declined = c(rep(1, 3), rep(0, 7))
  )

  df |>
    cohort_start("Assessed for eligibility") |>
    cohort_define(
      consented = .full |> dplyr::filter(declined == 0),
      excluded = dplyr::anti_join(.full, consented, by = "id")
    ) |>
    cohort_label(
      consented = "Consented",
      excluded = "Declined to participate"
    )
}

# enrollment and a two-arm split, in a row/column layout
test_consort <- function() {
  test_cohort() |>
    consort_box_add(".full", row = 1) |>
    consort_box_add("excluded", row = 2, col = "side") |>
    consort_box_add("consented", row = 3) |>
    consort_box_add("arm_a", row = 4, col = -1, label = "Arm A (n = 3)") |>
    consort_box_add("arm_b", row = 4, col = 1, label = "Arm B, the longer one (n = 4)") |>
    consort_arrow_add(start = ".full", end = "consented") |>
    consort_arrow_add(start = ".full", end = "excluded") |>
    consort_arrow_add(start = "consented", end = c("arm_a", "arm_b")) |>
    consort_stage_add("Enrollment", row = c(1, 3)) |>
    consort_stage_add("Allocation", row = 4)
}

# the same enrollment diagram at explicit coordinates (deprecated)
test_consort_xy <- function() {
  rlang::local_options(lifecycle_verbosity = "quiet")
  cohorts <- test_cohort()

  cohorts |>
    consort_box_add("full", 0, 20, cohort_count_adorn(cohorts, .full)) |>
    consort_box_add(
      "exclusions", 10, 10, cohort_count_adorn(cohorts, excluded),
      hjust = 0
    ) |>
    consort_box_add("consented", 0, 0) |>
    consort_arrow_add(
      start = "full", start_side = "bottom",
      end = "consented", end_side = "top"
    ) |>
    consort_arrow_add(
      start_x = 0, start_y = 10,
      end = "exclusions", end_side = "left"
    )
}

# the natural-size layout of a diagram, measured on a throwaway device
layout_of <- function(consort, style = "minimal", ...) {
  with_measuring_device(
    consort_layout_grid(consort_spec(consort), consort_style(style, list(...)))
  )
}

box_named <- function(layout, name) {
  box_rect(layout$boxes[layout$boxes$name == name, ])
}

# text widths that don't depend on a device: a tenth of an inch a character
fake_measure <- function(text, bold = FALSE) nchar(text) / 10
