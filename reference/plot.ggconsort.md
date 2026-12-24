# Plot a ggconsort object

Printing or plotting a `ggconsort` object draws it with
[`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md)
and
[`theme_consort()`](https://tgerke.github.io/ggconsort/reference/theme_consort.md).
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) returns the
ggplot, so it can be customized further or passed to
[`ggplot2::ggsave()`](https://ggplot2.tidyverse.org/reference/ggsave.html).

## Usage

``` r
# S3 method for class 'ggconsort'
plot(x, y = NULL, ..., margin_h = 0, margin_v = 0)
```

## Arguments

- x:

  A `ggconsort` object.

- y:

  Unused.

- ...:

  Arguments passed to
  [`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md),
  such as `style` or `label_size`.

- margin_h, margin_v:

  Plot margins, passed to
  [`theme_consort()`](https://tgerke.github.io/ggconsort/reference/theme_consort.md).

## Value

A ggplot.

## Examples

``` r
consort <- trial_data |>
  cohort_start("Assessed for eligibility", id = id) |>
  cohort_define(randomized = .full |> dplyr::filter(!is.na(treatment))) |>
  cohort_label(randomized = "Randomized") |>
  consort_box_add(".full", row = 1) |>
  consort_box_add("randomized", row = 2) |>
  consort_arrow_add(start = ".full", end = "randomized")

plot(consort)

plot(consort, style = "classic")
```
