# Extract a cohort data frame

Pull a single tibble from a `ggconsort_cohort` object, often for
downstream analysis or deeper inspection.

## Usage

``` r
cohort_pull(.data, ...)
```

## Arguments

- .data:

  A `ggconsort_cohort` object

- ...:

  The cohort to pull as an unquoted expression

## Value

A tibble for a single cohort, or a named list of tibbles when several
are selected.

## Examples

``` r
cohorts <- trial_data |>
  cohort_start("Assessed for eligibility", id = id) |>
    cohort_define(
      consented = .full |> dplyr::filter(declined != 1),
      consented_chemonaive = consented |> dplyr::filter(prior_chemo != 1)
    )

cohorts |> cohort_pull(consented_chemonaive)
#> # A tibble: 1,028 × 13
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
#> # ℹ 1,018 more rows
#> # ℹ 7 more variables: not_received_reason <chr>, discontinued <int>,
#> #   discontinued_reason <chr>, lost_to_followup <int>,
#> #   lost_to_followup_reason <chr>, not_analyzed <int>,
#> #   not_analyzed_reason <chr>
```
