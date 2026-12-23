# Layout engine design notes

How `geom_consort()` turns a `ggconsort` object into a drawing, for future
maintainers. Rewritten for the engine introduced in 0.5.0 (2026-12). The
decisions behind it are in `decisions.md`.

## The pipeline

1. `consort_spec()` (`R/consort-spec.R`) checks the elements added by the
   `consort_*_add()` functions and splits them into three data frames:
   boxes, edges, and stages.
2. `ggplot.ggconsort()` puts that spec in a list-column of the plot data.
   `geom_consort()` maps it, and `GeomConsortDiagram$draw_panel()` wraps it
   in a `gTree` of class `consort_diagram_grob`.
3. `makeContent.consort_diagram_grob()` (`R/consort-grob.R`) runs when the
   plot is drawn. It measures the panel, calls the layout, and creates the
   child grobs.
4. `consort_layout_grid()` (`R/consort-layout.R`) does the layout, using
   `R/consort-text.R` to parse, wrap, and measure labels.

Layout has to wait for step 3 because text can only be measured on an open
graphics device. Resizing a device re-runs `makeContent()`.

## Units

The layout works in inches from the top-left corner of the diagram. Style
lengths (`box_padding`, `row_gap`, `col_gap`, `box_r`, `box_width`) are
multiples of `label_size`, called `em` in the code, so a diagram keeps its
proportions when the font size changes.

## Natural size and fitting

Gaps are fixed, so a diagram has one natural width and height. The grob
draws it at that size, centered in the panel. If the panel is smaller,
`consort_fit()` lays the diagram out again with every length multiplied by
a scale factor below 1. It loops because text width is not proportional to
font size: hinting bends it slightly, and `pdf()` draws text only at
whole-point sizes, so on that device the width is a step function of the
scale.

`consort_size()` computes the natural size on a throwaway PDF device and
adds the fixed-size parts of the plot (title, caption, margins) from its
gtable.

## Labels

`label_lines()` parses a label into lines of words. A word is the unit that
wrapping keeps whole, and it can have several pieces because bold can start
or stop inside it. `layout_text()` wraps greedily to `box_width`, then joins
the words of each visual line into runs of one font face. Each run is drawn
as a single string so the device kerns it normally. Bullets get a hanging
indent: wrapped text lines up under the text.

A single unwrapped line is centered in its box. Anything else is set flush
left with the same padding in every box.

## Rows

A row is as tall as its tallest box or single-row stage label. Rows are
stacked with `row_gap` between them, and boxes are centered vertically in
their row. Boxes that share a row in grid columns (study arms) are given
the same height.

## Columns

Every box has a numeric `col` and an `attach`: `"center"` (centered on the
column's line), `"right"` (left edge on the line, the `"side"` column), or
`"left"`. `column_key()` orders columns left to right, with a side column
0.25 past the column it hangs off.

`solve_columns()` positions the column lines:

- Two columns need a separation only in rows they share. In such a row the
  requirement is the right extent of the left column's box, minus the left
  extent of the right column's box, plus `col_gap`.
- A column whose line carries a vertical arrow through a row counts as
  occupying that row with zero width (`edge_corridors()`). This keeps boxes
  off the arrows that pass them, and it is what places a side box one
  `col_gap` from the main line.
- Constraints are relaxed outward from the main column (key 0). Columns
  mirrored about it, such as arms at -1 and 1, are kept at equal distances.

Because separations come only from shared rows, a wide exclusion box does
not push the arms apart, and the arms sit one `col_gap` from each other.

With `equal_columns`, boxes in a column share a width, and so do mirrored
columns.

## Edges

`route_edges()` returns each edge as a path of points:

- same column: vertical, from edge to facing edge;
- same row: horizontal;
- otherwise an elbow, down the start box's center line and into the side of
  the end box (or straight down, if the end box is wide enough to lie under
  the start box's center line);
- a vector `end` is a T-split: a drop to a crossbar half a `row_gap` above
  the end boxes, then an arrow into each;
- a vector `start` is the mirror image, a merge.

Edges are drawn before boxes, so a line never shows on top of a box.

## Stage labels

A stage is a text label (default style) or a filled badge (classic style,
or any stage given a `fill`). Margin stages go left of the leftmost box and
are centered on the rows they span. A stage spanning columns stretches over
them. A rotated classic badge spanning rows stretches over those rows.

## The deprecated x/y mode

`consort_layout_coord()` places boxes at data coordinates that the geom has
transformed to npc, and draws edges as straight segments between box sides
or explicit points. It has no natural size and is never scaled. The plot
data still carries `x`, `y`, `xend`, and `yend` so the scales train for
this mode. The `geom_consort_box()`, `geom_consort_arrow()`, and
`geom_consort_line()` layers exist only for it, and `create_consort_data()`
builds the plot data they read. `ggplot.ggconsort()` still calls
`create_consort_data()` for every diagram, so that call has to change before
the function can go with the mode.

## Known limitations

- Extra ggplot layers added to a diagram are positioned by data
  coordinates, which are nominal in a row/column layout. Use
  `consort_stage_add()` for annotations.
- Labels support only the markup listed in `?consort_box_add`. There is no
  italic, superscript, or inline color.
- `consort_size()` measures on a PDF device. Another device can measure the
  same text a percent or two wider, in which case the diagram is scaled
  down slightly to fit.
