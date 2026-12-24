# ggconsort

## Overview

ggconsort draws participant flow diagrams with ggplot2: the
[CONSORT](https://www.consort-spirit.org/) diagram of a randomized
trial, the attrition diagram of a cohort study, or a PRISMA diagram.

Every number in a diagram is counted from a cohort, a data frame that
ggconsort keeps with the diagram. The counts are computed from your
data, and the same data frames are there for the analysis.

There are three ways to work, from least to most control:

- [`consort_trial()`](https://tgerke.github.io/ggconsort/reference/consort_trial.md)
  builds the CONSORT 2025 diagram of a randomized trial in one call.
- [`cohort_exclude()`](https://tgerke.github.io/ggconsort/reference/cohort_exclude.md)
  records one step of an attrition flow, and
  [`consort_flow()`](https://tgerke.github.io/ggconsort/reference/consort_flow.md)
  draws the steps.
- [`cohort_define()`](https://tgerke.github.io/ggconsort/reference/cohort_define.md)
  defines any cohort with dplyr code, and
  [`consort_box_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md)
  and
  [`consort_arrow_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md)
  place boxes and arrows on a grid.

All three make the same kind of object, so a diagram started one way can
be finished another.

## Installation

Install ggconsort from [GitHub](https://github.com/tgerke/ggconsort)
with:

``` r

# install.packages("pak")
pak::pak("tgerke/ggconsort")
```

## A randomized trial

`trial_data` is a simulated dataset that ships with ggconsort: 1,200
patients who were approached about a trial comparing Drug A to Drug B,
with one row per patient.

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

[`consort_trial()`](https://tgerke.github.io/ggconsort/reference/consort_trial.md)
takes the column holding the allocated arm and a description of each
kind of loss. Below, `excluded` is a set of conditions tried in order,
and the others are columns that hold a reason for the patients affected
and are missing for everyone else.

``` r

study <- consort_trial(
  trial_data,
  arm = treatment,
  id = id,
  excluded = c(
    declined == 1 ~ "Declined to participate",
    prior_chemo == 1 ~ "Prior chemotherapy",
    bone_mets == 1 ~ "Bone metastasis"
  ),
  not_received = not_received_reason,
  discontinued = discontinued_reason,
  lost = lost_to_followup_reason,
  not_analyzed = not_analyzed_reason
)
```

Printing the result draws the diagram.

``` r

study
```

![Flow diagram. Enrollment: Assessed for eligibility (n = 1,200).
Excluded (n = 262): Declined to participate (n = 59); Prior chemotherapy
(n = 113); Bone metastasis (n = 90). Randomized (n = 938). Allocation:
Allocated to Drug A (n = 469); Received allocated intervention (n =
463); Did not receive allocated intervention (n = 6): No longer eligible
(n = 2); Withdrew consent (n = 4). Allocated to Drug B (n = 469);
Received allocated intervention (n = 459); Did not receive allocated
intervention (n = 10): No longer eligible (n = 6); Withdrew consent (n =
4). Follow-up: Discontinued intervention (n = 23): Adverse event (n =
9); Disease progression (n = 8); Patient decision (n = 6); Lost to
follow-up for primary outcome (n = 16): Could not be contacted (n = 9);
Withdrew from follow-up (n = 4); Moved away (n = 3). Discontinued
intervention (n = 19): Adverse event (n = 9); Disease progression (n =
6); Patient decision (n = 4); Lost to follow-up for primary outcome (n =
17): Could not be contacted (n = 7); Withdrew from follow-up (n = 6);
Moved away (n = 4). Analysis: Analyzed for primary outcome (n = 457);
Excluded from analysis (n = 12): No outcome data (n = 10); Randomized in
error (n = 2). Analyzed for primary outcome (n = 462); Excluded from
analysis (n = 7): No outcome data (n = 5); Randomized in error (n =
2).](reference/figures/README-trial-plot-1.png)

The diagram has a natural size, which
[`consort_size()`](https://tgerke.github.io/ggconsort/reference/consort_size.md)
reports. This figure uses it for its width and height, and
[`consort_alt_text()`](https://tgerke.github.io/ggconsort/reference/consort_alt_text.md)
for its alt text, so neither can fall out of step with the data.
[`consort_save()`](https://tgerke.github.io/ggconsort/reference/consort_size.md)
writes a diagram to a file at that size.

The result also holds the cohorts behind the counts, each with its
label:

``` r

summary(study)
#> # A tibble: 17 × 3
#>    cohort              count label                                 
#>    <chr>               <int> <chr>                                 
#>  1 .full                1200 Assessed for eligibility              
#>  2 randomized            938 Randomized                            
#>  3 not_randomized        262 Excluded                              
#>  4 allocated.drug_a      469 Allocated to Drug A                   
#>  5 received.drug_a       463 Received allocated intervention       
#>  6 not_received.drug_a     6 Did not receive allocated intervention
#>  7 discontinued.drug_a    23 Discontinued intervention             
#>  8 lost.drug_a            16 Lost to follow-up for primary outcome 
#>  9 analyzed.drug_a       457 Analyzed for primary outcome          
#> 10 not_analyzed.drug_a    12 Excluded from analysis                
#> 11 allocated.drug_b      469 Allocated to Drug B                   
#> 12 received.drug_b       459 Received allocated intervention       
#> 13 not_received.drug_b    10 Did not receive allocated intervention
#> 14 discontinued.drug_b    19 Discontinued intervention             
#> 15 lost.drug_b            17 Lost to follow-up for primary outcome 
#> 16 analyzed.drug_b       462 Analyzed for primary outcome          
#> 17 not_analyzed.drug_b     7 Excluded from analysis
```

Any of them can be pulled out for analysis. This is the population
analyzed for the primary outcome in the Drug A arm:

``` r

cohort_pull(study, analyzed.drug_a)
#> # A tibble: 457 × 13
#>       id declined prior_chemo bone_mets treatment not_received
#>    <int>    <int>       <int>     <int> <chr>            <int>
#>  1 65464        0           0         0 Drug A               0
#>  2 92586        0           0         0 Drug A               0
#>  3 89052        0           0         0 Drug A               0
#>  4 80724        0           0         0 Drug A               0
#>  5 48837        0           0         0 Drug A               0
#>  6 57285        0           0         0 Drug A               0
#>  7 65239        0           0         0 Drug A               0
#>  8 84443        0           0         0 Drug A               0
#>  9 27997        0           0         0 Drug A               0
#> 10 58752        0           0         0 Drug A               0
#> # ℹ 447 more rows
#> # ℹ 7 more variables: not_received_reason <chr>, discontinued <int>,
#> #   discontinued_reason <chr>, lost_to_followup <int>,
#> #   lost_to_followup_reason <chr>, not_analyzed <int>,
#> #   not_analyzed_reason <chr>
```

## Other flows

For a flow that is not a randomized trial,
[`cohort_exclude()`](https://tgerke.github.io/ggconsort/reference/cohort_exclude.md)
takes one step at a time. Each step names the cohort that remains and
gives the reasons for excluding the rest.

``` r

screening <- trial_data |>
  cohort_start("Assessed for eligibility", id = id) |>
  cohort_exclude(
    consented = "Consented",
    declined == 1 ~ "Declined to participate"
  ) |>
  cohort_exclude(
    eligible = "Eligible",
    prior_chemo == 1 ~ "Prior chemotherapy",
    bone_mets == 1 ~ "Bone metastasis",
    .excluded = "Not eligible"
  ) |>
  consort_flow()
```

``` r

screening
```

![Flow diagram. Assessed for eligibility (n = 1,200). Declined to
participate (n = 59). Consented (n = 1,141). Not eligible (n = 203):
Prior chemotherapy (n = 113); Bone metastasis (n = 90). Eligible (n =
938).](reference/figures/README-flow-plot-1.png)

The two parts of a step always add up to the cohort they came from. A
condition that is `NA` for a participant who has not already been
excluded is an error, where
[`dplyr::filter()`](https://dplyr.tidyverse.org/reference/filter.html)
would drop them from the diagram without a word.

## Full control

Underneath both of these are verbs for defining cohorts with any dplyr
code and for placing each box on a grid of rows and columns. The [layout
article](https://tgerke.github.io/ggconsort/articles/custom.html) builds
a diagram with them, and the [PRISMA
article](https://tgerke.github.io/ggconsort/articles/prisma.html) uses
them for a PRISMA 2020 diagram.

## Styling

[`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md)
sets fonts, colors, corner radius, and spacing, and
[`consort_box_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md)
can override the colors of a single box. The `style` argument of
[`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md)
switches between the default look and `"classic"`, which follows the
official CONSORT template.

``` r

plot(screening, style = "classic")
```

![Flow diagram. Assessed for eligibility (n = 1,200). Declined to
participate (n = 59). Consented (n = 1,141). Not eligible (n = 203):
Prior chemotherapy (n = 113); Bone metastasis (n = 90). Eligible (n =
938).](reference/figures/README-classic-1.png)

## Learn more

- [A CONSORT 2025
  diagram](https://tgerke.github.io/ggconsort/articles/consort.html):
  what the statement asks for and how
  [`consort_trial()`](https://tgerke.github.io/ggconsort/reference/consort_trial.md)
  provides it
- [Attrition diagrams for cohort
  studies](https://tgerke.github.io/ggconsort/articles/cohort.html)
- [From ADSL to a CONSORT
  diagram](https://tgerke.github.io/ggconsort/articles/adsl.html)
- [Laying out a diagram by
  hand](https://tgerke.github.io/ggconsort/articles/custom.html)
- [PRISMA flow
  diagrams](https://tgerke.github.io/ggconsort/articles/prisma.html)
