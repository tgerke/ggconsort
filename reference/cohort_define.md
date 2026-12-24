# Define ggconsort cohorts

Following a call to `cohort_start`, use `cohort_define` to construct
cohorts from the full source data which are appended to the
`ggconsort_cohort` object.

## Usage

``` r
cohort_define(.data, ...)
```

## Arguments

- .data:

  A `ggconsort_cohort` object

- ...:

  A series of named expressions which define the cohorts. Each must
  return a data frame, and each name must be new: a cohort can't be
  redefined.

## Value

The modified `ggconsort_cohort` object which now includes additional
`$data` items according to provided cohort definitions

## Grouped cohorts

A definition that returns a grouped data frame defines one cohort for
the whole result plus one per group, named `<cohort>.<group>` with the
group value in lower snake case. For example,
`arm = randomized |> dplyr::group_by(treatment)` defines `arm`,
`arm.drug_a`, and `arm.drug_b`.

## Examples

``` r
# cohorts draw on `.full` (the source data) or any earlier cohort;
# dplyr::anti_join() is a convenient way to count exclusions
trial_data |>
  cohort_start("Assessed for eligibility", id = id) |>
  cohort_define(
    consented = .full |> dplyr::filter(declined != 1),
    excluded = dplyr::anti_join(.full, consented, by = "id")
  )
#> A ggconsort cohort of 1200 unique id values with 2 cohorts:
#>   - consented (1141)
#>   - excluded (59)

# a grouped definition also defines one cohort per group
trial_data |>
  cohort_start("Assessed for eligibility", id = id) |>
  cohort_define(
    arm = .full |>
      dplyr::filter(!is.na(treatment)) |>
      dplyr::group_by(treatment)
  )
#> A ggconsort cohort of 1200 unique id values with 3 cohorts:
#>   - arm (938)
#>   - arm.drug_a (469)
#>   - arm.drug_b (469)
```
