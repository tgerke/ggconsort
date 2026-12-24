# Laying out a diagram by hand

[`consort_trial()`](https://tgerke.github.io/ggconsort/reference/consort_trial.md)
and
[`consort_flow()`](https://tgerke.github.io/ggconsort/reference/consort_flow.md)
cover the common diagrams. For anything else, ggconsort has two sets of
verbs: the `cohort_*()` functions define and count cohorts, and the
`consort_*_add()` functions place boxes, arrows, and labels. This
article uses them to draw a trial whose two arms are pooled for the
analysis, which the trial template does not do.

## Step 1: count the cohorts

[`cohort_start()`](https://tgerke.github.io/ggconsort/reference/cohort_start.md)
wraps the source data and names the column that identifies a
participant.
[`cohort_define()`](https://tgerke.github.io/ggconsort/reference/cohort_define.md)
then defines each cohort with any dplyr code, drawing on `.full` (the
source data) or on cohorts defined before it.

``` r

library(ggconsort)
library(dplyr)

study_cohorts <-
  trial_data |>
  cohort_start("Assessed for eligibility", id = id) |>
  cohort_define(
    randomized = .full |> filter(!is.na(treatment)),
    excluded = anti_join(.full, randomized, by = "id"),
    arm_a = randomized |> filter(treatment == "Drug A"),
    arm_b = randomized |> filter(treatment == "Drug B"),
    analyzed = randomized |> filter(not_analyzed == 0),
    not_analyzed = randomized |> filter(not_analyzed == 1)
  ) |>
  cohort_label(
    randomized = "Randomized",
    excluded = "Excluded",
    arm_a = "Allocated to Drug A",
    arm_b = "Allocated to Drug B",
    analyzed = "Analyzed for primary outcome",
    not_analyzed = "Excluded from analysis"
  )

study_cohorts
#> A ggconsort cohort of 1200 unique id values with 6 cohorts:
#>   - randomized (938)
#>   - excluded (262)
#>   - arm_a (469)
#>   - arm_b (469)
#>   - analyzed (919)
#>   - not_analyzed (19)
```

### Check that they add up

Cohorts defined freely can go wrong in ways a diagram won’t show: a
filter that drops missing values, or two conditions that overlap.
[`cohort_check()`](https://tgerke.github.io/ggconsort/reference/cohort_check.md)
asserts that some cohorts split another exactly, and stops with the
participants at fault if they don’t.

``` r

study_cohorts <- study_cohorts |>
  cohort_check(.full, randomized, excluded) |>
  cohort_check(randomized, arm_a, arm_b) |>
  cohort_check(randomized, analyzed, not_analyzed)
```

Had `analyzed` been written as `filter(not_analyzed != 1)` on data where
`not_analyzed` was sometimes missing, the third check would have named
the patients who fell out of both cohorts.

## Step 2: lay out the diagram

Each box gets a `row` and a `col`. Rows are numbered from 1 at the top.
The default column, `"main"`, is where the flow runs; `"side"` hangs a
box off its right for exclusions; numbered columns hold boxes side by
side, such as study arms at -1 and 1.

A box named after a cohort labels itself with that cohort’s label and
count, so most boxes need only a name and a position.

``` r

study_consort <- study_cohorts |>
  consort_box_add(".full", row = 1) |>
  consort_box_add("excluded", row = 2, col = "side") |>
  consort_box_add("randomized", row = 3) |>
  consort_box_add("arm_a", row = 4, col = -1) |>
  consort_box_add("arm_b", row = 4, col = 1) |>
  consort_box_add(
    "analyzed", row = 5,
    label = paste(
      cohort_count_adorn(study_cohorts, analyzed),
      cohort_count_bullets(
        study_cohorts, not_analyzed, .by = not_analyzed_reason
      ),
      sep = "<br>"
    )
  )
```

The last box holds more than one count, so its label is put together
from two helpers.

### Labels

A label written by hand is plain text with a little markup: `<br>` or a
newline starts a new line, a line starting with `"- "` is a bullet, two
leading spaces indent a line, and `**text**` is bold. Lines longer than
the `box_width` of
[`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md)
wrap.

[`cohort_count_adorn()`](https://tgerke.github.io/ggconsort/reference/cohort_count.md)
returns one “label (n = count)” line per cohort.
[`cohort_count_bullets()`](https://tgerke.github.io/ggconsort/reference/cohort_count.md)
returns a header line with bullets under it, which are either further
cohorts or, with `.by`, the values of a reason column. Reasons counted
with `.by` always add up to their header.

If a hand-written label on a box named after a cohort shows a different
count from the cohort’s,
[`consort_box_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md)
warns.

### Arrows

Arrows connect boxes by name. Boxes in one column are joined vertically
and boxes in one row horizontally. An arrow to a box in another row and
column turns a corner. A vector `end` splits one arrow into several
boxes, and a vector `start` merges several boxes into one.

``` r

study_consort <- study_consort |>
  consort_arrow_add(start = ".full", end = "randomized") |>
  consort_arrow_add(start = ".full", end = "excluded") |>
  consort_arrow_add(start = "randomized", end = c("arm_a", "arm_b")) |>
  consort_arrow_add(start = c("arm_a", "arm_b"), end = "analyzed")
```

Every name has to belong to a box by the time the diagram is drawn. A
misspelled name is an error, not a missing arrow.

### Stage labels

[`consort_stage_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md)
puts a label in the left margin, centered on a row or on the span of
rows given.

``` r

study_consort <- study_consort |>
  consort_stage_add("Enrollment", row = c(1, 3)) |>
  consort_stage_add("Allocation", row = 4) |>
  consort_stage_add("Analysis", row = 5)
```

## Drawing

Printing the object draws it. For more control,
[`ggplot()`](https://ggplot2.tidyverse.org/reference/ggplot.html) it and
add
[`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md),
which takes the style arguments, and
[`theme_consort()`](https://tgerke.github.io/ggconsort/reference/theme_consort.md).
The result is a ggplot, so a title or caption can be added as usual.

``` r

library(ggplot2)

ggplot(study_consort) +
  geom_consort() +
  theme_consort()
```

![Flow diagram. Enrollment: Assessed for eligibility (n = 1,200).
Excluded (n = 262). Randomized (n = 938). Allocation: Allocated to Drug
A (n = 469). Allocated to Drug B (n = 469). Analysis: Analyzed for
primary outcome (n = 919); Excluded from analysis (n = 19): No outcome
data (n = 15); Randomized in error (n =
4).](custom_files/figure-html/plot-1.png)

[`consort_size()`](https://tgerke.github.io/ggconsort/reference/consort_size.md)
reports the width and height a diagram needs, and
[`consort_save()`](https://tgerke.github.io/ggconsort/reference/consort_size.md)
saves it at that size. Both accept the ggplot as well as the `ggconsort`
object, so a title or wider margins are counted.

A single box can be picked out with the `fill`, `color`, and
`text_color` arguments of
[`consort_box_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md),
and
[`consort_stage_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md)
takes a `fill` to turn a label into a filled badge.
