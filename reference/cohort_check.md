# Check that cohorts add up

Asserts that some cohorts split another one exactly: nobody is in two of
the parts, and nobody in the whole is missing from all of them. Use it
in a pipeline that defines cohorts by hand, where a filter that drops
missing values or two overlapping conditions would otherwise put numbers
in the diagram that don't sum.

## Usage

``` r
cohort_check(.data, whole, ...)
```

## Arguments

- .data:

  A `ggconsort_cohort` object.

- whole:

  The cohort that is split, as an unquoted name.

- ...:

  The cohorts it is split into, as unquoted names or tidyselect helpers.

## Value

`.data`, invisibly, so the check can sit in the middle of a pipeline. An
error if the cohorts don't add up.

## Details

With an `id` column (see
[`cohort_start()`](https://tgerke.github.io/ggconsort/reference/cohort_start.md))
the check follows participants. Without one, only the counts can be
compared.

Cohorts made by
[`cohort_exclude()`](https://tgerke.github.io/ggconsort/reference/cohort_exclude.md)
and
[`consort_trial()`](https://tgerke.github.io/ggconsort/reference/consort_trial.md)
add up by construction and don't need this check.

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
  cohort_check(.full, randomized, excluded) |>
  cohort_check(randomized, arm_a, arm_b)

# overlapping reasons don't split the excluded patients
reasons <- cohorts |>
  cohort_define(
    declined = excluded |> dplyr::filter(declined == 1),
    prior_chemo = excluded |> dplyr::filter(prior_chemo == 1),
    bone_mets = excluded |> dplyr::filter(bone_mets == 1)
  )
try(cohort_check(reasons, excluded, declined, prior_chemo, bone_mets))
#> Error in cohort_check(reasons, excluded, declined, prior_chemo, bone_mets) : 
#>   Cohorts don't add up: excluded (262) vs declined (59) + prior_chemo
#> (117) + bone_mets (107).
#> ✖ 20 participants in more than one part (e.g. `id` 66836, 33938, 67260).
```
