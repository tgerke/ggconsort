# PRISMA flow diagrams with ggconsort

[PRISMA flow
diagrams](https://www.prisma-statement.org/prisma-2020-flow-diagram)
document the flow of records through a systematic review, from
identification through screening to the final set of included studies.
They are built like CONSORT diagrams, so the same two-step ggconsort
workflow applies: count cohorts while you wrangle the citation data,
then lay out boxes and arrows.

This article builds the PRISMA 2020 diagram for a made-up new review
that searched databases and registers only.

## Citation data

In a real review, you would start from a data frame of citation records
exported from your reference manager, with one row per record and
columns that track each record’s fate. Here we simulate one.

``` r

library(ggconsort)
library(dplyr)

citations <- tibble(id = 1:500) |>
  mutate(
    source = if_else(id <= 412, "Databases", "Registers"),
    duplicate = id <= 102,
    passed_screen = !duplicate & id > 353,
    retrieved = passed_screen & id > 362,
    exclusion_reason = case_when(
      retrieved & id <= 409 ~ "Wrong population",
      retrieved & id <= 448 ~ "Wrong outcome",
      retrieved & id <= 469 ~ "Wrong study design",
      TRUE ~ NA_character_
    )
  )

head(citations)
#> # A tibble: 6 × 6
#>      id source    duplicate passed_screen retrieved exclusion_reason
#>   <int> <chr>     <lgl>     <lgl>         <lgl>     <chr>           
#> 1     1 Databases TRUE      FALSE         FALSE     NA              
#> 2     2 Databases TRUE      FALSE         FALSE     NA              
#> 3     3 Databases TRUE      FALSE         FALSE     NA              
#> 4     4 Databases TRUE      FALSE         FALSE     NA              
#> 5     5 Databases TRUE      FALSE         FALSE     NA              
#> 6     6 Databases TRUE      FALSE         FALSE     NA
```

## Step 1: count the cohorts

Each PRISMA box is a cohort. As in a CONSORT workflow,
[`cohort_define()`](https://tgerke.github.io/ggconsort/reference/cohort_define.md)
derives each cohort from the full set of records or from a previously
defined cohort, and
[`anti_join()`](https://dplyr.tidyverse.org/reference/filter-joins.html)
is a convenient way to count the records that drop out at each step.

``` r

review_cohorts <-
  citations |>
  cohort_start("Records identified", id = id) |>
  cohort_define(
    from_databases = .full |> filter(source == "Databases"),
    from_registers = .full |> filter(source == "Registers"),
    screened = .full |> filter(!duplicate),
    duplicates = anti_join(.full, screened, by = "id"),
    sought = screened |> filter(passed_screen),
    screened_out = anti_join(screened, sought, by = "id"),
    assessed = sought |> filter(retrieved),
    not_retrieved = anti_join(sought, assessed, by = "id"),
    included = assessed |> filter(is.na(exclusion_reason)),
    excluded = anti_join(assessed, included, by = "id")
  ) |>
  cohort_label(
    from_databases = "Databases",
    from_registers = "Registers",
    screened = "Records screened",
    duplicates = "Duplicate records removed",
    sought = "Reports sought for retrieval",
    screened_out = "Records excluded",
    assessed = "Reports assessed for eligibility",
    not_retrieved = "Reports not retrieved",
    included = "Studies included in review",
    excluded = "Reports excluded"
  )

review_cohorts
#> A ggconsort cohort of 500 unique id values with 10 cohorts:
#>   - from_databases (412)
#>   - from_registers (88)
#>   - screened (398)
#>   - duplicates (102)
#>   - sought (147)
#>   - screened_out (251)
#>   - assessed (138)
#>   - not_retrieved (9)
#>   ...and 2 more.
```

## Step 2: lay out the diagram

The main flow runs down the `"main"` column, and the records that drop
out at each step sit beside it in the `"side"` column. A box named after
a cohort labels itself with that cohort’s label and count. Two labels
are written out line by line, with
[`cohort_count_adorn()`](https://tgerke.github.io/ggconsort/reference/cohort_count.md)
supplying the counts, and the reasons for excluding reports are counted
from the `exclusion_reason` column by
[`cohort_count_bullets()`](https://tgerke.github.io/ggconsort/reference/cohort_count.md).
Boxes in the same row are joined by a horizontal arrow.

The rest of the official template is two kinds of stage label. The
vertical labels in the left margin are the default placement with
`angle = 90`, and `row = c(2, 4)` centers “Screening” on rows 2 to 4.
The header bar is a stage label that spans both columns and has a fill.

``` r

count <- function(...) cohort_count_adorn(review_cohorts, ...)

review_prisma <- review_cohorts |>
  consort_box_add(
    "identified", row = 1,
    label = paste(
      "Records identified from:",
      count(from_databases),
      count(from_registers),
      sep = "\n"
    )
  ) |>
  consort_box_add(
    "duplicates", row = 1, col = "side",
    label = paste(
      "Records removed before screening:", count(duplicates), sep = "\n"
    )
  ) |>
  consort_box_add("screened", row = 2) |>
  consort_box_add("screened_out", row = 2, col = "side") |>
  consort_box_add("sought", row = 3) |>
  consort_box_add("not_retrieved", row = 3, col = "side") |>
  consort_box_add("assessed", row = 4) |>
  consort_box_add(
    "excluded", row = 4, col = "side",
    label = cohort_count_bullets(
      review_cohorts, excluded, .by = exclusion_reason
    )
  ) |>
  consort_box_add("included", row = 5) |>
  consort_arrow_add(start = "identified", end = "screened") |>
  consort_arrow_add(start = "screened", end = "sought") |>
  consort_arrow_add(start = "sought", end = "assessed") |>
  consort_arrow_add(start = "assessed", end = "included") |>
  consort_arrow_add(start = "identified", end = "duplicates") |>
  consort_arrow_add(start = "screened", end = "screened_out") |>
  consort_arrow_add(start = "sought", end = "not_retrieved") |>
  consort_arrow_add(start = "assessed", end = "excluded") |>
  consort_stage_add(
    "Identification of studies via databases and registers",
    row = 0, col = c("main", "side"), fill = "#ffc000"
  ) |>
  consort_stage_add("Identification", row = 1, angle = 90) |>
  consort_stage_add("Screening", row = c(2, 4), angle = 90) |>
  consort_stage_add("Included", row = 5, angle = 90)
```

The `"classic"` style follows the official template: square black boxes
and blue stage labels that stretch over the rows they cover. The figure
is sized with
[`consort_size()`](https://tgerke.github.io/ggconsort/reference/consort_size.md)
and described with
[`consort_alt_text()`](https://tgerke.github.io/ggconsort/reference/consort_alt_text.md).

``` r

plot(review_prisma, style = "classic")
```

![Flow diagram. Identification of studies via databases and registers.
Identification: Records identified from:; Databases (n = 412); Registers
(n = 88). Records removed before screening:; Duplicate records removed
(n = 102). Screening: Records screened (n = 398). Records excluded (n =
251). Reports sought for retrieval (n = 147). Reports not retrieved (n =
9). Reports assessed for eligibility (n = 138). Reports excluded (n =
107): Wrong population (n = 47); Wrong outcome (n = 39); Wrong study
design (n = 21). Included: Studies included in review (n =
31).](prisma_files/figure-html/prisma-plot-1.png)

The default style draws the same diagram with lighter rules and plain
text labels:

``` r

review_prisma
```

![Flow diagram. Identification of studies via databases and registers.
Identification: Records identified from:; Databases (n = 412); Registers
(n = 88). Records removed before screening:; Duplicate records removed
(n = 102). Screening: Records screened (n = 398). Records excluded (n =
251). Reports sought for retrieval (n = 147). Reports not retrieved (n =
9). Reports assessed for eligibility (n = 138). Reports excluded (n =
107): Wrong population (n = 47); Wrong outcome (n = 39); Wrong study
design (n = 21). Included: Studies included in review (n =
31).](prisma_files/figure-html/prisma-plot-minimal-1.png)

The included studies are the `included` cohort:

``` r

review_cohorts |>
  cohort_pull(included)
#> # A tibble: 31 × 6
#>       id source    duplicate passed_screen retrieved exclusion_reason
#>    <int> <chr>     <lgl>     <lgl>         <lgl>     <chr>           
#>  1   470 Registers FALSE     TRUE          TRUE      NA              
#>  2   471 Registers FALSE     TRUE          TRUE      NA              
#>  3   472 Registers FALSE     TRUE          TRUE      NA              
#>  4   473 Registers FALSE     TRUE          TRUE      NA              
#>  5   474 Registers FALSE     TRUE          TRUE      NA              
#>  6   475 Registers FALSE     TRUE          TRUE      NA              
#>  7   476 Registers FALSE     TRUE          TRUE      NA              
#>  8   477 Registers FALSE     TRUE          TRUE      NA              
#>  9   478 Registers FALSE     TRUE          TRUE      NA              
#> 10   479 Registers FALSE     TRUE          TRUE      NA              
#> # ℹ 21 more rows
```
