# Count the participants in each ggconsort cohort

Counts are distinct values of the `id` column declared in
[`cohort_start()`](https://tgerke.github.io/ggconsort/reference/cohort_start.md),
or rows when no `id` was given.

## Usage

``` r
cohort_count(.data, ...)

cohort_count_int(.data, ...)

cohort_count_adorn(.data, ..., .label_fn = NULL)

cohort_count_bullets(
  .data,
  ...,
  .label_fn = NULL,
  .by = NULL,
  .missing = "Not reported"
)
```

## Arguments

- .data:

  A `ggconsort_cohort` object

- ...:

  Cohorts to include in the output, can be quoted or unquoted cohort
  names, or tidyselect helpers such as
  [`tidyselect::starts_with()`](https://tidyselect.r-lib.org/reference/starts_with.html).

- .label_fn:

  An optional custom function for formatting cohort counts. It is called
  once per cohort with the arguments `label`, `count`, and `cohort`, and
  should return a single string.

- .by:

  A column of the header cohort holding one reason per participant, as
  an unquoted name. The bullets are then its values with their counts,
  most frequent first (or in level order, for a factor), and they always
  sum to the header count.

- .missing:

  The bullet text for participants whose `.by` value is missing.

## Value

A `tibble` with cohort name, count, and label.

## Functions

- `cohort_count()`: Returns a tibble with cohort name, count and label.

- `cohort_count_int()`: Returns a named vector with cohort counts.

- `cohort_count_adorn()`: Returns a cohort count in "(n = )" or other
  custom format. By default, counts are formatted with comma separators,
  e.g. "Randomized (n = 5,932,291)". A cohort without a label is shown
  under its name.

- `cohort_count_bullets()`: Returns a multi-line box label: the first
  selected cohort becomes the header line and the rest become bullet
  points, e.g. for the "Excluded" box of a CONSORT diagram: "Excluded (n
  = 262)" followed by one bulleted line per reason. Each line is
  formatted as by `cohort_count_adorn()`. With `.by`, the bullets are
  instead the values of a column in the header cohort, so a box can give
  reasons without one cohort per reason.

## Examples

``` r
cohorts <- trial_data |>
  cohort_start("Assessed for eligibility", id = id) |>
    cohort_define(
      consented = .full |> dplyr::filter(declined != 1),
      consented_chemonaive = consented |> dplyr::filter(prior_chemo != 1)
    ) |>
    cohort_label(
      consented = "Consented",
      consented_chemonaive = "Chemotherapy naive"
    )

cohorts |>
  cohort_count()
#> # A tibble: 3 × 3
#>   cohort               count label                   
#>   <chr>                <int> <chr>                   
#> 1 .full                 1200 Assessed for eligibility
#> 2 consented             1141 Consented               
#> 3 consented_chemonaive  1028 Chemotherapy naive      

cohorts |>
  cohort_count_adorn()
#> [1] "Assessed for eligibility (n = 1,200)"
#> [2] "Consented (n = 1,141)"               
#> [3] "Chemotherapy naive (n = 1,028)"      

cohorts |>
  cohort_count_adorn(
    starts_with("consented"),
    .label_fn = function(cohort, label, count, ...) {
      glue::glue("{count} {label} ({cohort})")
    }
  )
#> [1] "1141 Consented (consented)"                    
#> [2] "1028 Chemotherapy naive (consented_chemonaive)"

cohorts |>
  cohort_count_bullets(consented, consented_chemonaive)
#> [1] "Consented (n = 1,141)<br>• Chemotherapy naive (n = 1,028)"

# reasons taken from a column
trial_data |>
  cohort_start("Assessed for eligibility", id = id) |>
  cohort_define(discontinued = .full |> dplyr::filter(discontinued == 1)) |>
  cohort_label(discontinued = "Discontinued intervention") |>
  cohort_count_bullets(discontinued, .by = discontinued_reason)
#> [1] "Discontinued intervention (n = 42)<br>• Adverse event (n = 18)<br>• Disease progression (n = 14)<br>• Patient decision (n = 10)"
```
