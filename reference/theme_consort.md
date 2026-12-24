# Minimal theme for CONSORT diagrams

A wrapper around
[`ggplot2::theme_void()`](https://ggplot2.tidyverse.org/reference/ggtheme.html)
with optional plot margins. A diagram already keeps its borders clear of
the plot's edge, so margins are only for extra white space around it.

## Usage

``` r
theme_consort(margin_h = 0, margin_v = 0, margin_unit = "line")
```

## Arguments

- margin_h, margin_v:

  Horizontal and vertical plot margins.

- margin_unit:

  Unit of the margins, passed to
  [`ggplot2::margin()`](https://ggplot2.tidyverse.org/reference/element.html).

## Value

A ggplot2 theme object.

## Examples

``` r
cohorts <- trial_data |>
  cohort_start("Assessed for eligibility", id = id) |>
  cohort_define(
    randomized = .full |> dplyr::filter(!is.na(treatment))
  ) |>
  cohort_label(randomized = "Randomized")

consort <- cohorts |>
  consort_box_add(".full", row = 1) |>
  consort_box_add("randomized", row = 2) |>
  consort_arrow_add(start = ".full", end = "randomized")

library(ggplot2)
ggplot(consort) +
  geom_consort() +
  theme_consort(margin_h = 1, margin_v = 1)
```
