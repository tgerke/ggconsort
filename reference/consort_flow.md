# Draw a chain of exclusions as a flow diagram

Lays out the steps recorded by
[`cohort_exclude()`](https://tgerke.github.io/ggconsort/reference/cohort_exclude.md):
the starting cohort and each cohort that remains run down the main
column, and beside each step is a box with the participants excluded
there and the reasons. The result is an ordinary `ggconsort` object, so
stage labels and further boxes can be added to it with
[`consort_stage_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md)
and
[`consort_box_add()`](https://tgerke.github.io/ggconsort/reference/consort_box_add.md).

## Usage

``` r
consort_flow(.data)
```

## Arguments

- .data:

  A `ggconsort_cohort` object with one or more
  [`cohort_exclude()`](https://tgerke.github.io/ggconsort/reference/cohort_exclude.md)
  steps, each starting from the cohort the previous one left.

## Value

A `ggconsort` object.

## Details

A step with a single reason is labeled with that reason. A step with
several is labeled with the excluded cohort's label, and the reasons are
listed under it.

Step `k` of the chain puts its side box on row `2k` and the cohort that
remains on row `2k + 1`. The starting cohort is on row 1.

## See also

[`consort_trial()`](https://tgerke.github.io/ggconsort/reference/consort_trial.md)
for a randomized trial.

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
    bone_mets == 1 ~ "Bone metastasis",
    .excluded = "Not eligible"
  ) |>
  consort_flow()

flow


# stage labels span the rows they describe
flow |>
  consort_stage_add("Screening", row = c(1, 5))
```
