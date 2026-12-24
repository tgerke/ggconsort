# The CONSORT flow diagram of a randomized trial, in one call

Builds the participant flow diagram of the CONSORT 2025 statement from
participant-level data: enrollment, allocation to each arm, follow-up,
and analysis, with the reasons for each loss where the data records
them. It defines the cohorts, labels them, and lays out the boxes,
arrows, and stage labels, for any number of arms.

## Usage

``` r
consort_trial(
  .data,
  arm,
  id = NULL,
  excluded = NULL,
  not_received = NULL,
  discontinued = NULL,
  lost = NULL,
  not_analyzed = NULL,
  labels = consort_labels(),
  stages = TRUE
)
```

## Arguments

- .data:

  A data frame with one row per participant, or with several rows per
  participant and an `id`.

- arm:

  The column holding the allocated arm, as an unquoted name. It is
  missing for participants who were not randomized.

- id:

  The column that identifies a participant, as an unquoted name. See
  [`cohort_start()`](https://tgerke.github.io/ggconsort/reference/cohort_start.md).

- excluded:

  Reasons for exclusion before randomization. See "Describing a loss".

- not_received:

  Who did not receive the allocated intervention.

- discontinued:

  Who discontinued the intervention.

- lost:

  Who was lost to follow-up for the primary outcome.

- not_analyzed:

  Who was excluded from the analysis of the primary outcome.

- labels:

  The wording of the diagram, from
  [`consort_labels()`](https://tgerke.github.io/ggconsort/reference/consort_labels.md).

- stages:

  Should the stage labels (Enrollment, Allocation, Follow-up, Analysis)
  be drawn?

## Value

A `ggconsort` object. Print it to draw the diagram, or style it with
[`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md).

## What goes where

Each argument fills one part of the CONSORT 2025 template.

|  |  |  |
|----|----|----|
| Argument | Stage | Line in the diagram |
| `excluded` | Enrollment | Excluded, with reasons |
| `arm` | Allocation | Allocated to each arm |
| `not_received` | Allocation | Received, and did not receive, the allocated intervention |
| `discontinued` | Follow-up | Discontinued intervention |
| `lost` | Follow-up | Lost to follow-up for primary outcome |
| `not_analyzed` | Analysis | Analyzed for primary outcome, and excluded from analysis |

Leave an argument out and its lines are left out. The statement expects
a diagram to be adapted to the trial: a surgical trial may have no
discontinuations, and the number assessed for eligibility is not always
known. If nobody in `.data` lacks an `arm` and `excluded` is not given,
the diagram starts at randomization.

## Describing a loss

`excluded`, `not_received`, `discontinued`, `lost`, and `not_analyzed`
each say which participants were affected and, ideally, why. Each can
be:

- a column of reasons, which is missing or blank for participants who
  were not affected;

- a logical or 0/1 indicator, or an expression that gives one, such as
  `FASFL != "Y"` (the diagram then shows the count without reasons);

- a vector of `condition ~ "reason"` formulas, tried in order as in
  [`dplyr::case_when()`](https://dplyr.tidyverse.org/reference/case-and-replace-when.html).

Reasons from a factor are listed in the order of its levels, reasons
from formulas in the order written, and others from most to least
frequent.

`not_received`, `discontinued`, `lost`, and `not_analyzed` are read for
randomized participants only. `excluded` covers the participants with no
`arm`: one of them without a reason is counted under "Other reasons",
and a reason for someone who has an `arm` is an error.

## The cohorts

The result holds the cohorts behind the diagram, so an analysis can use
the same data frames the diagram counted. `randomized` and
`not_randomized` cover enrollment. For each arm there are `allocated`,
`received`, `not_received`, `discontinued`, `lost`, `analyzed`, and
`not_analyzed`, named with the arm in lower snake case after a dot:
`analyzed.drug_a`, for example. Pull one with
[`cohort_pull()`](https://tgerke.github.io/ggconsort/reference/cohort_pull.md).
Cohorts of losses carry the reason in a `.reason` column.

## References

Hopewell S, Chan A-W, Collins GS, et al. CONSORT 2025 statement: updated
guideline for reporting randomised trials. BMJ 2025;389:e081123.
[doi:10.1136/bmj-2024-081123](https://doi.org/10.1136/bmj-2024-081123)

## See also

[`cohort_exclude()`](https://tgerke.github.io/ggconsort/reference/cohort_exclude.md)
and
[`consort_flow()`](https://tgerke.github.io/ggconsort/reference/consort_flow.md)
for flows that are not randomized trials, and
[`consort_box_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md)
to lay a diagram out by hand.

## Examples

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

study


# the population analyzed in one arm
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

# the wording of the official template, in its classic look
consort_trial(
  trial_data,
  arm = treatment,
  id = id,
  not_analyzed = not_analyzed == 1,
  labels = consort_labels(spelling = "UK")
) |>
  plot(style = "classic")
```
