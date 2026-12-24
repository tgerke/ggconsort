# Add boxes, arrows, lines, and stage labels to a CONSORT diagram

These functions add the visual elements of a CONSORT diagram to a
`ggconsort_cohort` object, converting it to a `ggconsort` object that
can be plotted with
[`ggplot2::ggplot()`](https://ggplot2.tidyverse.org/reference/ggplot.html)
and
[`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md).

## Usage

``` r
consort_arrow_add(
  .data,
  start = NA,
  start_side = NA,
  end = NA,
  end_side = NA,
  start_x = NA,
  start_y = NA,
  end_x = NA,
  end_y = NA
)

consort_box_add(
  .data,
  name,
  x = NULL,
  y = NULL,
  label = NULL,
  hjust = NULL,
  vjust = NULL,
  row = NULL,
  col = NULL,
  fill = NULL,
  color = NULL,
  text_color = NULL
)

consort_stage_add(.data, label, row, col = "margin", fill = NULL, angle = 0)

consort_line_add(
  .data,
  start = NA,
  start_side = NA,
  end = NA,
  end_side = NA,
  start_x = NA,
  start_y = NA,
  end_x = NA,
  end_y = NA
)
```

## Arguments

- .data:

  A `ggconsort_cohort` object, or a `ggconsort` object returned by a
  previous `consort_*_add()` call.

- start, end:

  Names of the boxes where the arrow or line starts and ends. Either one
  may be a vector of names: several `end` boxes make a T-split from
  `start`, and several `start` boxes merge into `end`.

- start_side, end_side:

  The side of the box (`"left"`, `"right"`, `"top"`, or `"bottom"`) that
  the arrow or line leaves from or points to. Give both to draw a
  straight line between those two sides instead of the default route.

- name:

  A unique name for the box, used to connect arrows and lines to it.

- x, y, hjust, vjust, start_x, start_y, end_x, end_y:

  **\[deprecated\]** See "Coordinate layouts".

- label:

  Text displayed in the box; see "Labels". When `name` matches a cohort
  defined with
  [`cohort_define()`](https://tgerke.github.io/ggconsort/reference/cohort_define.md)
  (or is `".full"`), `label` may be omitted: the box shows the cohort's
  label and count, as formatted by
  [`cohort_count_adorn()`](https://tgerke.github.io/ggconsort/reference/cohort_count.md).

- row, col:

  Grid position of the box or stage label; see "Rows and columns". For
  `consort_stage_add()`, `row` and `col` may be length-2 vectors to span
  rows or columns: `row = c(1, 3)` centers the label on rows 1 to 3, and
  `col = c("main", "side")` makes a header bar across those columns.

- fill:

  For `consort_box_add()`, an optional fill color for this box,
  overriding the
  [`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md)
  `fill`. For `consort_stage_add()`, a fill color, which turns the label
  into a filled badge whatever the style.

- color, text_color:

  Optional border and text colors for this box, overriding the
  [`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md)
  `box_color` and `label_color`.

- angle:

  Rotation of the stage label, in degrees (e.g. `90` for the vertical
  labels of a PRISMA diagram).

## Value

A `ggconsort` object.

## Details

- `consort_box_add()` adds a text box at a (`row`, `col`) grid position.

- `consort_arrow_add()` adds an arrow between two boxes, referenced by
  `name`.

- `consort_line_add()` adds a line without an arrow head, with the same
  interface as `consort_arrow_add()`.

- `consort_stage_add()` adds a stage label such as "Allocation".

## Rows and columns

Boxes declare a grid position with `row` and `col`. Rows count from 1 at
the top. `col` is one of:

- `"main"`, the central column (column 0), where the flow runs down the
  page.

- A number, for other columns in which boxes are centered. Study arms
  usually sit either side of the main column, at -1 and 1.

- `"side"`, for a box that hangs off the right of the main column, with
  its left edge a fixed gap from the flow. This is where exclusions go.
  `"left"` is its mirror image.

Stage labels may also use `"margin"` (their default), which places them
left of everything else, as in the official CONSORT and PRISMA
templates.

The positions are relative: when the diagram is drawn, ggconsort
measures every box and spaces the rows and columns so that nothing
overlaps. See "Layout" in
[`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md).

## Arrows

Arrows need only `start` and `end` names:

- boxes in the same column are connected vertically,

- boxes in the same row are connected horizontally,

- a box in another column and row is reached by an elbow that leaves the
  start box vertically and enters the end box from the side (or by a
  straight vertical arrow, if the end box is wide enough to lie under
  the start box), and

- a vector `end` (e.g. `end = c("arm_a", "arm_b")`) draws a T-split: one
  drop from the start box, a crossbar, and an arrow down into each end
  box. A vector `start` draws the reverse, several boxes merging into
  one.

Every name must belong to a box in the diagram by the time it is
plotted.

## Labels

A label is plain text with a small amount of markup:

- `<br>` or a newline starts a new line.

- A line starting with a bullet character or `"- "` is a bullet. Wrapped
  bullet text lines up under the text, not under the bullet.

- Two leading spaces indent a line one level.

- `**text**` is bold.

Lines longer than the `box_width` of
[`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md)
wrap. A single line is centered in its box and anything longer is set
flush left.
[`cohort_count_adorn()`](https://tgerke.github.io/ggconsort/reference/cohort_count.md)
and
[`cohort_count_bullets()`](https://tgerke.github.io/ggconsort/reference/cohort_count.md)
build labels in this format from cohort counts.

## Coordinate layouts

**\[deprecated\]**

Boxes can also be placed at explicit `x` and `y` coordinates, with
`hjust`/`vjust` to justify them and `start_x`, `start_y`, `end_x`, and
`end_y` to start or end an arrow at a point. This is deprecated: a
row/column layout needs no coordinates, has a natural size, and adapts
to the device. A diagram can't mix the two.

## Examples

``` r
cohorts <- trial_data |>
  cohort_start("Assessed for eligibility", id = id) |>
  cohort_define(
    randomized = .full |> dplyr::filter(!is.na(treatment)),
    excluded = dplyr::anti_join(.full, randomized, by = "id"),
    arm_a = randomized |> dplyr::filter(treatment == "Drug A"),
    arm_b = randomized |> dplyr::filter(treatment == "Drug B")
  ) |>
  cohort_label(
    randomized = "Randomized",
    excluded = "Excluded",
    arm_a = "Allocated to Drug A",
    arm_b = "Allocated to Drug B"
  )

# boxes named after a cohort are labeled with its count
consort <- cohorts |>
  consort_box_add(".full", row = 1) |>
  consort_box_add("excluded", row = 2, col = "side") |>
  consort_box_add("randomized", row = 3) |>
  consort_box_add("arm_a", row = 4, col = -1) |>
  consort_box_add("arm_b", row = 4, col = 1) |>
  consort_arrow_add(start = ".full", end = "randomized") |>
  consort_arrow_add(start = ".full", end = "excluded") |>
  consort_arrow_add(start = "randomized", end = c("arm_a", "arm_b")) |>
  consort_stage_add("Enrollment", row = c(1, 3)) |>
  consort_stage_add("Allocation", row = 4)

library(ggplot2)
ggplot(consort) +
  geom_consort() +
  theme_consort()
```
