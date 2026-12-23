
<!-- README.md is generated from README.Rmd. Please edit that file -->

# ggconsort <img src="man/figures/logo.png" align="right" height="139" />

<!-- badges: start -->

[![R-CMD-check](https://github.com/tgerke/ggconsort/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/tgerke/ggconsort/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

## Overview

ggconsort draws [CONSORT](https://www.consort-spirit.org/) participant
flow diagrams, and other flow charts such as PRISMA diagrams, with
ggplot2. It splits the job into two stages: (1) counting, done while you
wrangle the data, and (2) layout. Stage 1 happens inside a dplyr chain
that builds a `ggconsort_cohort` object:

- `cohort_start()` wraps the source data and names the column that
  identifies a participant
- `cohort_define()` defines cohorts as subsets of the source data or of
  other cohorts
- `cohort_label()` gives each cohort the label it will carry in the
  diagram

Every number in the diagram is then the size of a cohort, and the same
cohorts are available as data frames for the analysis.

Stage 2 adds the diagram’s elements:

- `consort_box_add()` adds a box at a row and column of a grid
- `consort_arrow_add()` and `consort_line_add()` connect boxes by name
- `consort_stage_add()` adds a stage label such as “Allocation”

Printing the result draws it. For more control, `ggplot()` it and add
`geom_consort()` and `theme_consort()`.

## Installation

Install ggconsort from [GitHub](https://github.com/tgerke/ggconsort)
with:

``` r
# install.packages("pak")
pak::pak("tgerke/ggconsort")
```

## Usage

`trial_data` is a simulated dataset that ships with ggconsort: 1200
patients who were approached about a randomized trial comparing Drug A
to Drug B.

``` r
library(ggconsort)

head(trial_data)
#> # A tibble: 6 × 13
#>      id declined prior_chemo bone_mets treatment not_received
#>   <int>    <int>       <int>     <int> <chr>            <int>
#> 1 65464        0           0         0 Drug A               0
#> 2 48228        0           0         0 Drug B               0
#> 3 92586        0           0         0 Drug A               0
#> 4 70176        0           0         0 Drug B               0
#> 5 89052        0           0         0 Drug A               0
#> 6 97333        0           0         0 Drug B               0
#> # ℹ 7 more variables: not_received_reason <chr>, discontinued <int>,
#> #   discontinued_reason <chr>, lost_to_followup <int>,
#> #   lost_to_followup_reason <chr>, not_analyzed <int>,
#> #   not_analyzed_reason <chr>
```

Only some of the 1200 were randomized. Others declined to participate or
were ineligible because of prior chemotherapy or bone metastasis. We
first count that flow in a dplyr chain.

``` r
library(dplyr)

study_cohorts <-
  trial_data |>
  cohort_start("Assessed for eligibility", id = id) |>
  # Define cohorts using named expressions --------------------
  # Notice that you can use previously defined cohorts in subsequent steps
  cohort_define(
    consented = .full |> filter(declined != 1),
    consented_chemonaive = consented |> filter(prior_chemo != 1),
    randomized = consented_chemonaive |> filter(bone_mets != 1),
    treatment_a = randomized |> filter(treatment == "Drug A"),
    treatment_b = randomized |> filter(treatment == "Drug B"),
    # anti_join is useful for counting exclusions -------------
    excluded = anti_join(.full, randomized, by = "id"),
    excluded_declined = anti_join(.full, consented, by = "id"),
    excluded_chemo = anti_join(consented, consented_chemonaive, by = "id"),
    excluded_mets = anti_join(consented_chemonaive, randomized, by = "id")
  ) |>
  # Provide text labels for cohorts ---------------------------
  cohort_label(
    consented = "Consented",
    consented_chemonaive = "Chemotherapy naive",
    randomized = "Randomized",
    treatment_a = "Allocated to arm A",
    treatment_b = "Allocated to arm B",
    excluded = "Excluded",
    excluded_declined = "Declined to participate",
    excluded_chemo = "Prior chemotherapy",
    excluded_mets = "Bone metastasis"
  )
```

Naming the `id` column makes every count a number of patients, even if
the data had several rows per patient. The print and summary methods
show what was counted:

``` r
study_cohorts
#> A ggconsort cohort of 1200 unique id values with 9 cohorts:
#>   - consented (1141)
#>   - consented_chemonaive (1028)
#>   - randomized (938)
#>   - treatment_a (469)
#>   - treatment_b (469)
#>   - excluded (262)
#>   - excluded_declined (59)
#>   - excluded_chemo (113)
#>   ...and 1 more.

summary(study_cohorts)
#> # A tibble: 10 × 3
#>    cohort               count label                   
#>    <chr>                <int> <chr>                   
#>  1 .full                 1200 Assessed for eligibility
#>  2 consented             1141 Consented               
#>  3 consented_chemonaive  1028 Chemotherapy naive      
#>  4 randomized             938 Randomized              
#>  5 treatment_a            469 Allocated to arm A      
#>  6 treatment_b            469 Allocated to arm B      
#>  7 excluded               262 Excluded                
#>  8 excluded_declined       59 Declined to participate 
#>  9 excluded_chemo         113 Prior chemotherapy      
#> 10 excluded_mets           90 Bone metastasis
```

Next, we lay out the diagram. Each box gets a `row` and a `col`. The
default column, `"main"`, is where the flow runs down the page, `"side"`
hangs a box off its right for exclusions, and numbered columns hold the
study arms (-1 and 1 below). A box named after a cohort labels itself
with that cohort’s label and count, and `cohort_count_bullets()` builds
the list of exclusion reasons. Arrows connect boxes by name, and
`end = c("treatment_a", "treatment_b")` splits one arrow into the two
arms.

``` r
study_consort <- study_cohorts |>
  consort_box_add(".full", row = 1) |>
  consort_box_add(
    "exclusions", row = 2, col = "side",
    label = cohort_count_bullets(
      study_cohorts, excluded,
      excluded_declined, excluded_chemo, excluded_mets
    )
  ) |>
  consort_box_add("randomized", row = 3) |>
  consort_box_add("treatment_a", row = 4, col = -1) |>
  consort_box_add("treatment_b", row = 4, col = 1) |>
  consort_arrow_add(start = ".full", end = "randomized") |>
  consort_arrow_add(start = ".full", end = "exclusions") |>
  consort_arrow_add(start = "randomized", end = c("treatment_a", "treatment_b")) |>
  consort_stage_add("Enrollment", row = c(1, 3)) |>
  consort_stage_add("Allocation", row = 4)
```

There are no coordinates anywhere. ggconsort measures the text when the
plot is drawn, sizes the boxes to fit, and spaces the rows and columns.
That gives the diagram a natural size, which `consort_size()` reports.
This figure uses it for its width and height, and `consort_alt_text()`
for its alt text, so neither can fall out of step with the data.

``` r
study_consort
```

<img src="man/figures/README-example-consort-plot-1.png" alt="Flow diagram. Enrollment: Assessed for eligibility (n = 1,200). Excluded (n = 262): Declined to participate (n = 59); Prior chemotherapy (n = 113); Bone metastasis (n = 90). Randomized (n = 938). Allocation: Allocated to arm A (n = 469). Allocated to arm B (n = 469)." width="100%" />

`consort_save()` writes a diagram to a file at its natural size. Styling
lives in `geom_consort()`: fonts, colors, corner radius, and spacing,
with per-box overrides in `consort_box_add()`. Its `style` argument
switches between the default look and `"classic"`, which follows the
official CONSORT template.

``` r
library(ggplot2)

ggplot(study_consort) +
  geom_consort(style = "classic") +
  theme_consort()
```

<img src="man/figures/README-example-consort-classic-1.png" alt="Flow diagram. Enrollment: Assessed for eligibility (n = 1,200). Excluded (n = 262): Declined to participate (n = 59); Prior chemotherapy (n = 113); Bone metastasis (n = 90). Randomized (n = 938). Allocation: Allocated to arm A (n = 469). Allocated to arm B (n = 469)." width="100%" />

The [CONSORT 2025
article](https://tgerke.github.io/ggconsort/articles/consort.html)
continues this diagram through the Follow-up and Analysis stages, with a
reason for every loss, and the [PRISMA
article](https://tgerke.github.io/ggconsort/articles/prisma.html) builds
a PRISMA 2020 flow diagram with the same verbs.

The cohorts behind the diagram are ready for analysis. This is the data
frame of randomized patients:

``` r
study_cohorts |>
  cohort_pull(randomized)
#> # A tibble: 938 × 13
#>       id declined prior_chemo bone_mets treatment not_received
#>    <int>    <int>       <int>     <int> <chr>            <int>
#>  1 65464        0           0         0 Drug A               0
#>  2 48228        0           0         0 Drug B               0
#>  3 92586        0           0         0 Drug A               0
#>  4 70176        0           0         0 Drug B               0
#>  5 89052        0           0         0 Drug A               0
#>  6 97333        0           0         0 Drug B               0
#>  7 80724        0           0         0 Drug A               0
#>  8 65186        0           0         0 Drug B               0
#>  9 48837        0           0         0 Drug A               0
#> 10 99005        0           0         0 Drug B               0
#> # ℹ 928 more rows
#> # ℹ 7 more variables: not_received_reason <chr>, discontinued <int>,
#> #   discontinued_reason <chr>, lost_to_followup <int>,
#> #   lost_to_followup_reason <chr>, not_analyzed <int>,
#> #   not_analyzed_reason <chr>
```
