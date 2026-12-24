# Changelog

## ggconsort 0.5.0

This release follows the CONSORT 2025 statement, checks the counts it
draws, and replaces the rendering engine. Several defaults change, so
diagrams made with 0.4.1 will look different.

### Breaking changes

- Diagrams have a new default look: thin dark gray rules, slightly
  rounded boxes, more padding, and stage labels as bold text in the
  margin. Use `geom_consort(style = "classic")` for the look of the
  official CONSORT and PRISMA templates, with black square boxes and
  blue stage badges.

- A row/column diagram is now laid out at a natural size, with fixed
  gaps, and centered in the plot, where it used to stretch to fill the
  device. On a device smaller than that size the whole diagram is scaled
  down, text included. `row_gap` no longer has an automatic mode, and it
  and the other lengths in
  [`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md)
  (`box_r`, `box_padding`) are multiples of `label_size`, not lines of
  the plot’s base font.

- `col = "side"` and `col = "left"` now hang a box off the main column,
  with its near edge a fixed gap from the flow. They used to be aliases
  for columns 1 and -1, which centered an exclusion box over a study
  arm.

- `equal_columns` defaults to `TRUE`, and columns mirrored about the
  main column (study arms) share a width. Boxes side by side in grid
  columns share a height.

- Box labels are laid out by ggconsort and no longer by gridtext. Labels
  support line breaks (`<br>` or a newline), bullets, indentation, and
  bold (`**bold**` or `<b>`). Other HTML tags are removed with a
  warning, and other Markdown is left as typed.

- [`consort_stage_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md)
  takes its look from the style. Its `fill` defaults to `NULL`; give a
  fill to force a filled badge.

- [`cohort_define()`](https://tgerke.github.io/ggconsort/reference/cohort_define.md)
  errors when a definition reuses the name of an existing cohort.
  Redefining used to replace the cohort, and its count, without a
  message.

- Plotting errors when an arrow or line names a box that does not exist.
  The edge used to be left out of the figure without a message.
  Duplicate box names and edges with no start or end are errors too.

- [`consort_box_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md)
  errors when a box named after a cohort has neither a `label` argument
  nor a cohort label, instead of drawing ” (n = 938)“.

- gridtext, ggtext, and purrr are no longer imported. ggconsort now has
  25 recursive dependencies, down from 44.

### Deprecated

- Placing boxes at explicit `x`/`y` coordinates, with `hjust`/`vjust`,
  and starting or ending arrows at `start_x`, `start_y`, `end_x`,
  `end_y`. Use a `row`/`col` layout, which needs no coordinates.

- [`geom_consort_box()`](https://tgerke.github.io/ggconsort/reference/geom_consort_legacy.md),
  [`geom_consort_arrow()`](https://tgerke.github.io/ggconsort/reference/geom_consort_legacy.md),
  and
  [`geom_consort_line()`](https://tgerke.github.io/ggconsort/reference/geom_consort_legacy.md),
  the layers that predate
  [`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md).
  [`geom_consort_box()`](https://tgerke.github.io/ggconsort/reference/geom_consort_legacy.md)
  now needs ggtext to be installed.

### New features

- New
  [`consort_trial()`](https://tgerke.github.io/ggconsort/reference/consort_trial.md)
  builds the CONSORT 2025 flow diagram of a randomized trial in one
  call, from participant-level data: enrollment, allocation to any
  number of arms, follow-up, and analysis, with the reasons for each
  loss where the data has them. It defines and labels the cohorts behind
  the diagram (for example `analyzed.drug_a`), so an analysis can use
  the data frames the diagram counted.
  [`consort_labels()`](https://tgerke.github.io/ggconsort/reference/consort_labels.md)
  sets the wording, including the British spelling of the official
  template.

- New
  [`cohort_exclude()`](https://tgerke.github.io/ggconsort/reference/cohort_exclude.md)
  is one step of an attrition flow: it splits a cohort into those who
  remain and those excluded, with reasons given as
  `condition ~ "reason"` formulas or a reason column. A condition that
  is `NA` for a participant still in the cohort is an error, where a
  [`filter()`](https://dplyr.tidyverse.org/reference/filter.html) would
  drop them from the diagram. New
  [`consort_flow()`](https://tgerke.github.io/ggconsort/reference/consort_flow.md)
  draws a chain of these steps.

- New
  [`cohort_check()`](https://tgerke.github.io/ggconsort/reference/cohort_check.md)
  asserts that cohorts defined by hand add up: nobody in two parts of a
  split, and nobody missing from all of them.

- [`cohort_start()`](https://tgerke.github.io/ggconsort/reference/cohort_start.md)
  gains an `id` argument naming the column that identifies a
  participant. With it, every count is a number of distinct ids, so data
  with several rows per participant is counted correctly, and
  [`cohort_define()`](https://tgerke.github.io/ggconsort/reference/cohort_define.md)
  checks that each cohort keeps the id column and stays within the
  source data.

- [`cohort_count_bullets()`](https://tgerke.github.io/ggconsort/reference/cohort_count.md)
  gains `.by`, which takes the bullets from a reason column in the
  header cohort (“Adverse event (n = 9)”, …) so a box can give reasons
  without one cohort per reason. The bullets always add up to the
  header; missing reasons are shown as `.missing`.

- New
  [`consort_size()`](https://tgerke.github.io/ggconsort/reference/consort_size.md)
  reports the size a diagram needs, and
  [`consort_save()`](https://tgerke.github.io/ggconsort/reference/consort_size.md)
  saves it at that size, so figures no longer have to be sized by trial
  and error.

- New
  [`consort_alt_text()`](https://tgerke.github.io/ggconsort/reference/consort_alt_text.md)
  describes a diagram in words, from the same labels and counts that are
  drawn.
  [`ggplot()`](https://ggplot2.tidyverse.org/reference/ggplot.html) sets
  it as the plot’s alt text.

- [`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md)
  gains `style`, `box_width` (labels wrap at this width, with wrapped
  bullet text aligned under the text), and `col_gap`.

- [`consort_arrow_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md)
  and
  [`consort_line_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md)
  accept a vector `start`, which merges several boxes into one: the
  reverse of the T-split drawn for a vector `end`.

- A stage label that spans columns stretches across them, as a header
  bar, and in the classic style a rotated badge stretches over the rows
  it spans, as in the PRISMA 2020 template.

- [`plot()`](https://rdrr.io/r/graphics/plot.default.html) and
  [`print()`](https://rdrr.io/r/base/print.html) for `ggconsort` objects
  pass `...` to
  [`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md),
  e.g. `plot(x, style = "classic")`.

- [`consort_box_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md)
  warns when a hand-written `label` on a box named after a cohort shows
  a count that differs from the cohort’s.

- `trial_data` gains `not_received` and a reason column for each loss
  (`not_received_reason`, `discontinued_reason`,
  `lost_to_followup_reason`, `not_analyzed_reason`), which is what the
  CONSORT 2025 flow diagram reports. The existing columns are unchanged.

- Errors are raised with cli and name the function and argument at
  fault.

### Bug fixes

- An arrow to a box in another column and row is drawn in full, as an
  elbow. It used to be only the horizontal part, which floated free
  unless another arrow happened to run down the same column.

- A grouped definition in
  [`cohort_define()`](https://tgerke.github.io/ggconsort/reference/cohort_define.md)
  names its per-group cohorts `<cohort>.<group>` (for example
  `arm.drug_a`), as intended. They were named `.Drug_A`.

- [`cohort_define()`](https://tgerke.github.io/ggconsort/reference/cohort_define.md)
  evaluates definitions in the calling environment, so they can use
  variables local to a function.

- [`cohort_count_adorn()`](https://tgerke.github.io/ggconsort/reference/cohort_count.md)
  shows a cohort without a label under its name instead of “NA” or an
  empty string.

- [`cohort_pull()`](https://tgerke.github.io/ggconsort/reference/cohort_pull.md)
  and
  [`cohort_select()`](https://tgerke.github.io/ggconsort/reference/cohort_select.md)
  check that they were given a ggconsort cohort.

- [`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md)
  draws bullets as small filled circles and no longer as the bullet
  character. Outside Windows, the default encoding of R’s
  [`pdf()`](https://rdrr.io/r/grDevices/pdf.html) device has no bullet,
  so a diagram saved as a PDF showed a period in place of each one, with
  a warning.

### Documentation

- The package now follows the CONSORT 2025 statement (Hopewell et al.,
  2025), which replaces CONSORT 2010. The CONSORT article builds the
  2025 flow diagram: receipt of the allocated intervention,
  discontinuation and loss to follow-up for the primary outcome as
  separate lines, the number analyzed for the primary outcome, and a
  reason for every loss.

- README and article figures are sized with
  [`consort_size()`](https://tgerke.github.io/ggconsort/reference/consort_size.md)
  and described with
  [`consort_alt_text()`](https://tgerke.github.io/ggconsort/reference/consort_alt_text.md).

## ggconsort 0.4.1

- CRAN submission: polished `Description` field, fixed a dead CONSORT
  statement URL, and minor `DESCRIPTION`/documentation cleanup. No
  user-facing changes.

## ggconsort 0.4.0

### Breaking changes

- ggconsort now uses the base pipe `|>` throughout and no longer imports
  or re-exports magrittr’s `%>%`. Code that relied on ggconsort
  providing `%>%` should attach magrittr (or dplyr) itself. ggconsort
  now requires R \>= 4.1.

- In a row/column layout, row gaps are equalized but capped at 2 lines
  and the diagram is vertically centered, so large devices produce a
  compact CONSORT-style figure instead of a stretched one. Set
  `geom_consort(row_gap =)` for explicit control.

- [`consort_stage_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md)
  badges default to a new `"margin"` column, resolved at plot time to
  one column left of the leftmost box — stage labels sit in the margin
  as in the official CONSORT and PRISMA templates, and never collide
  with boxes. Pass an explicit `col` for the previous behavior.

### New features

- [`consort_box_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md)
  labels a box automatically when its `name` matches a cohort: the box
  text becomes the cohort’s label and count, as formatted by
  [`cohort_count_adorn()`](https://tgerke.github.io/ggconsort/reference/cohort_count.md),
  so most boxes need only a name and a grid position.

- New
  [`cohort_count_bullets()`](https://tgerke.github.io/ggconsort/reference/cohort_count.md)
  builds multi-line box labels — a header cohort followed by bulleted
  detail cohorts — replacing hand-written `glue()`/`<br>` blocks for
  CONSORT exclusion boxes and PRISMA reasons boxes.

- [`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md)
  gains styling parameters: `family` (font), `linewidth` (box borders,
  with arrows scaled in proportion), `box_r` (corner radius),
  `box_padding`, `arrow_length` (arrow head size), `row_gap`, and
  `equal_columns` (draw every box in a column at the width of the
  column’s widest box, matching the uniform boxes of the official
  templates).

- [`consort_box_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md)
  gains per-box `fill`, `color`, and `text_color` overrides for
  highlighting individual boxes.

- [`consort_stage_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md)
  accepts a length-2 `col` to span columns, e.g.
  `col = c("main", "side")` for a PRISMA 2020 header bar.

- `trial_data` gains follow-up and analysis indicators
  (`lost_to_followup`, `discontinued`, `not_analyzed`) so a complete
  four-stage CONSORT diagram can be built from the bundled data.

### Bug fixes

- [`cohort_label()`](https://tgerke.github.io/ggconsort/reference/cohort_label.md)
  now errors informatively when a label is not a single (non-NA) string,
  instead of accepting values that fail later at plot time.

### Documentation

- New pkgdown article building a complete four-stage CONSORT diagram
  (Enrollment, Allocation, Follow-up, Analysis) with margin stage
  labels.

- The PRISMA article now includes the official template’s spanning
  header bar and uniform column widths; README and reference examples
  use the automatic box labels and
  [`cohort_count_bullets()`](https://tgerke.github.io/ggconsort/reference/cohort_count.md).

## ggconsort 0.3.0

### New features

- [`consort_box_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md)
  gains a row/column layout: declare `row` and `col` (`"main"`,
  `"side"`, `"left"`, or a number) instead of `x`/`y` coordinates, and
  the diagram is laid out at draw time from the measured box sizes — row
  gaps are equalized, columns are spread so nothing overlaps or clips,
  and the layout adapts to the device size. Explicit coordinates remain
  fully supported.

- In a row/column layout,
  [`consort_arrow_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md)
  needs only `start` and `end` box names: boxes in the same column
  connect vertically, boxes in the same row horizontally, boxes
  elsewhere by a branch off the start box’s column. A vector `end`
  (e.g. `end = c("arm_a", "arm_b")`) draws the classic T-split into
  study arms in one call.

- New
  [`consort_stage_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md)
  adds stage badges (“Allocation”, “Identification”, …) to a row/column
  layout, vertically centered on a row or a span of rows, with optional
  rotation (`angle = 90`) for PRISMA-style margin labels.

- [`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md)
  is now a single layer that measures each box on the open graphics
  device at draw time. Boxes are placed exactly at their (`x`, `y`)
  coordinates (centered by default, or per user-supplied
  `hjust`/`vjust`), and arrows start and end precisely at the measured
  box edges instead of being anchored at box centers. Diagrams no longer
  depend on justification tricks to fake edge attachment, and
  connections stay correct at any device size. The previous layers
  remain available as
  [`geom_consort_box()`](https://tgerke.github.io/ggconsort/reference/geom_consort_legacy.md)
  and
  [`geom_consort_arrow()`](https://tgerke.github.io/ggconsort/reference/geom_consort_legacy.md).

- Boxes that receive an arrow are no longer shifted by inferred
  justification; a box entered from the left keeps its position and only
  left-aligns if you ask for `hjust = 0`. Set `hjust`/`vjust` explicitly
  where the old inference was load-bearing.

## ggconsort 0.2.0

### New features

- [`consort_box_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md)
  gains optional `hjust` and `vjust` arguments to set the text
  justification of an individual box, overriding the default inference
  from connected arrows
  ([\#24](https://github.com/tgerke/ggconsort/issues/24)).

- [`geom_consort_box()`](https://tgerke.github.io/ggconsort/reference/geom_consort_legacy.md)
  (and therefore
  [`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md))
  now applies its `label_size`, `label_color`, and `label_height`
  arguments, so box text can be resized and recolored, and forwards
  `...` to
  [`ggtext::geom_richtext()`](https://wilkelab.org/ggtext/reference/geom_richtext.html)
  ([\#18](https://github.com/tgerke/ggconsort/issues/18)).

- [`cohort_count_adorn()`](https://tgerke.github.io/ggconsort/reference/cohort_count.md)
  formats counts with comma separators by default,
  e.g. `"Randomized (n = 5,932,291)"`. Use the `.label_fn` argument for
  custom formats
  ([\#23](https://github.com/tgerke/ggconsort/issues/23)).

- [`ggsave()`](https://ggplot2.tidyverse.org/reference/ggsave.html) now
  works directly on a `ggconsort` object via a new `grid.draw()` method
  ([\#26](https://github.com/tgerke/ggconsort/issues/26)).

- New pkgdown article showing how to build a PRISMA 2020 flow diagram
  ([\#14](https://github.com/tgerke/ggconsort/issues/14)).

### Bug fixes

- [`create_consort_data()`](https://tgerke.github.io/ggconsort/reference/create_consort_data.md)
  no longer errors on a diagram with no arrows or no lines
  ([\#21](https://github.com/tgerke/ggconsort/issues/21),
  [\#22](https://github.com/tgerke/ggconsort/issues/22), thanks
  [@jrealgatius](https://github.com/jrealgatius)).

- Arrows and lines use `linewidth` instead of the `size` aesthetic
  deprecated in ggplot2 3.4.0; ggconsort now requires ggplot2 \>= 3.4.0
  ([\#28](https://github.com/tgerke/ggconsort/issues/28)).

- [`plot()`](https://rdrr.io/r/graphics/plot.default.html) on a
  `ggconsort` object now passes its `margin_h` and `margin_v` arguments
  through to
  [`theme_consort()`](https://tgerke.github.io/ggconsort/reference/theme_consort.md).

- A box with several incoming arrows is no longer drawn once per arrow;
  its text justification is inferred across all entry sides.
  [`create_consort_data()`](https://tgerke.github.io/ggconsort/reference/create_consort_data.md)
  also gives an informative error when called on anything other than a
  ggconsort object.

### Documentation

- All exported functions are now documented, including
  [`consort_box_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md),
  [`consort_arrow_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md),
  [`consort_line_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md),
  and the
  [`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md)
  family ([\#25](https://github.com/tgerke/ggconsort/issues/25)).

- README and reference examples consistently list arrow start arguments
  before end arguments
  ([\#15](https://github.com/tgerke/ggconsort/issues/15)).

## ggconsort 0.1.0

- Initial GitHub release.
