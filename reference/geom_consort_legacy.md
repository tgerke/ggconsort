# Legacy CONSORT layers

**\[deprecated\]**

These layers predate
[`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md),
which draws boxes, arrows, and lines in one layer. They draw from
explicit `x`/`y` coordinates only, anchor arrows at box centers, and
shift each box by its text justification. For a line in a diagram, use
[`consort_line_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md).

## Usage

``` r
geom_consort_arrow(...)

geom_consort_box(label_color = "black", label_size = 11, label_height = 1, ...)

geom_consort_line(x, xend, y, yend, ...)
```

## Arguments

- ...:

  For `geom_consort_box()`, additional arguments passed to
  [`ggtext::geom_richtext()`](https://wilkelab.org/ggtext/reference/geom_richtext.html).
  Otherwise ignored.

- label_color, label_size, label_height:

  Color, size (in points), and line height of the box labels.

- x, xend, y, yend:

  Coordinates of the line segment drawn by `geom_consort_line()`.

## Value

A ggplot2 layer or list of layers.
