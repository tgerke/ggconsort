# The size a CONSORT diagram needs

A row/column diagram has a natural size: the width and height at which
its text is drawn at `label_size`, with every gap as specified.
`consort_size()` reports it, so a figure can be made exactly as large as
its content instead of by trial and error. `consort_save()` saves a
diagram at that size.

## Usage

``` r
consort_size(x, ...)

consort_save(filename, x, width = NULL, height = NULL, ...)
```

## Arguments

- x:

  A `ggconsort` object, or a ggplot made from one with
  [`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md).
  Give the ggplot when it has a title, a caption, plot margins, or
  styling: they all count toward the size.

- ...:

  For a `ggconsort` object, arguments passed to
  [`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md),
  such as `style` or `label_size`. For `consort_save()`, arguments
  passed to
  [`ggplot2::ggsave()`](https://ggplot2.tidyverse.org/reference/ggsave.html).

- filename:

  File to create. The extension picks the device, as in
  [`ggplot2::ggsave()`](https://ggplot2.tidyverse.org/reference/ggsave.html).

- width, height:

  Size of the figure, in inches. Whichever is left out comes from
  `consort_size()`.

## Value

`consort_size()` returns a named numeric vector with `width` and
`height`, in inches. `consort_save()` returns the file name, invisibly.

## Details

A diagram drawn smaller than its natural size is scaled down to fit, and
one drawn larger is centered in the extra space.

Text is measured on a PDF device. Other devices measure the same text
slightly differently, so the diagram can be scaled down a percent or two
there.

## Examples

``` r
consort <- trial_data |>
  cohort_start("Assessed for eligibility", id = id) |>
  cohort_define(randomized = .full |> dplyr::filter(!is.na(treatment))) |>
  cohort_label(randomized = "Randomized") |>
  consort_box_add(".full", row = 1) |>
  consort_box_add("randomized", row = 2) |>
  consort_arrow_add(start = ".full", end = "randomized")

consort_size(consort)
#>  width height 
#>   2.34   1.10 
consort_size(consort, label_size = 14)
#>  width height 
#>   3.24   1.50 

# in Quarto or R Markdown, size the chunk to the diagram:
# ```{r}
# #| fig-width: !expr consort_size(consort)[["width"]]
# #| fig-height: !expr consort_size(consort)[["height"]]
# consort
# ```

file <- tempfile(fileext = ".pdf")
consort_save(file, consort)
unlink(file)
```
