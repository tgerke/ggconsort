# Describe a CONSORT diagram in words

Builds a text alternative for a diagram from the same labels and counts
that are drawn, so the description can't drift from the figure. Boxes
are read row by row and left to right. A stage label in the margin
introduces the rows it covers, and one placed among the boxes, such as a
header bar, is read in its place.

## Usage

``` r
consort_alt_text(x)
```

## Arguments

- x:

  A `ggconsort` object.

## Value

A single string.

## Details

[`ggplot2::ggplot()`](https://ggplot2.tidyverse.org/reference/ggplot.html)
sets this text as the plot's alt text for `ggconsort` objects, where
[`ggplot2::get_alt_text()`](https://ggplot2.tidyverse.org/reference/get_alt_text.html)
and Shiny find it. In Quarto or R Markdown, pass it to the chunk
yourself with `fig-alt: !expr consort_alt_text(x)`.

## Examples

``` r
consort <- trial_data |>
  cohort_start("Assessed for eligibility", id = id) |>
  cohort_define(
    randomized = .full |> dplyr::filter(!is.na(treatment)),
    excluded = dplyr::anti_join(.full, randomized, by = "id")
  ) |>
  cohort_label(randomized = "Randomized", excluded = "Excluded") |>
  consort_box_add(".full", row = 1) |>
  consort_box_add("excluded", row = 2, col = "side") |>
  consort_box_add("randomized", row = 3) |>
  consort_arrow_add(start = ".full", end = "randomized") |>
  consort_arrow_add(start = ".full", end = "excluded") |>
  consort_stage_add("Enrollment", row = c(1, 3))

consort_alt_text(consort)
#> [1] "Flow diagram. Enrollment: Assessed for eligibility (n = 1,200). Excluded (n = 262). Randomized (n = 938)."
```
