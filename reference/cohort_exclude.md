# Exclude participants from a cohort, with reasons

`cohort_exclude()` is one step of an attrition flow. It splits a cohort
into the participants who remain and those who are excluded, and records
a reason for each exclusion. The two parts always add up to the cohort
they came from.

## Usage

``` r
cohort_exclude(.data, ..., .from = NULL, .by = NULL, .excluded = "Excluded")
```

## Arguments

- .data:

  A `ggconsort_cohort` object.

- ...:

  One named string, the name and label of the cohort that remains (e.g.
  `randomized = "Randomized"`), and any number of `condition ~ "reason"`
  formulas.

- .from:

  The cohort to exclude from. By default, the cohort that remained after
  the previous `cohort_exclude()`, or the source data.

- .by:

  A column of reasons, as an unquoted name, used instead of formulas.

- .excluded:

  The label of the excluded cohort.

## Value

The `ggconsort_cohort` object, with the two new cohorts.

## Details

Give the reasons in one of two ways:

- As `condition ~ "reason"` formulas, tried in order as in
  [`dplyr::case_when()`](https://dplyr.tidyverse.org/reference/case-and-replace-when.html):
  a participant is excluded for the first reason whose condition is
  true. A condition that is `NA` for a participant who is still in the
  running is an error, because the data doesn't say whether they should
  be excluded.

- With `.by`, a column that holds the reason for each excluded
  participant and is missing (or blank) for everyone else.

The step defines two cohorts: the one named in `...`, for those who
remain, and `not_<name>` for those excluded. The excluded cohort has a
`.reason` column, which
[`cohort_count_bullets()`](https://tgerke.github.io/ggconsort/reference/cohort_count.md)
can tabulate with `.by = .reason`. The next `cohort_exclude()` starts
from those who remain, and
[`consort_flow()`](https://tgerke.github.io/ggconsort/reference/consort_flow.md)
draws the whole chain.

## See also

[`consort_flow()`](https://tgerke.github.io/ggconsort/reference/consort_flow.md)
to draw the steps, and
[`consort_trial()`](https://tgerke.github.io/ggconsort/reference/consort_trial.md)
for the standard diagram of a randomized trial.

## Examples

``` r
flow <- trial_data |>
  cohort_start("Assessed for eligibility", id = id) |>
  cohort_exclude(
    consented = "Consented",
    declined == 1 ~ "Declined to participate"
  ) |>
  cohort_exclude(
    randomized = "Randomized",
    prior_chemo == 1 ~ "Prior chemotherapy",
    bone_mets == 1 ~ "Bone metastasis"
  )

flow
#> A ggconsort cohort of 1200 unique id values with 4 cohorts:
#>   - consented (1141)
#>   - not_consented (59)
#>   - randomized (938)
#>   - not_randomized (203)

cohort_count_bullets(flow, not_randomized, .by = .reason)
#> [1] "Excluded (n = 203)<br>• Prior chemotherapy (n = 113)<br>• Bone metastasis (n = 90)"

# reasons that are already in a column
trial_data |>
  dplyr::filter(!is.na(treatment)) |>
  cohort_start("Randomized", id = id) |>
  cohort_exclude(
    analyzed = "Analyzed for primary outcome",
    .by = not_analyzed_reason
  )
#> A ggconsort cohort of 938 unique id values with 2 cohorts:
#>   - analyzed (919)
#>   - not_analyzed (19)
```
