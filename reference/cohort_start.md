# Initialize a new ggconsort cohort

Creates an object with an optional label which stores the originating
source data for downstream ggconsort cohorts

## Usage

``` r
cohort_start(.data, label = NULL, id = NULL)
```

## Arguments

- .data:

  A data frame or tibble

- label:

  A label for the source data, such as `"Assessed for eligibility"`. It
  is the text of a diagram's first box.

- id:

  The column that identifies a participant (or a record, for a PRISMA
  diagram), as an unquoted name. Optional but recommended: see "Counting
  participants".

## Value

Returns a `ggconsort_cohort` object with `$data` and `$labels` items

## Counting participants

Without `id`, every count in the diagram is a number of rows, which is
only the number of participants when the data has one row per
participant. Supply `id` and ggconsort counts distinct values of that
column instead, so data with several rows per participant (one per
visit, say) is still counted correctly. It also checks, as cohorts are
defined, that each one keeps the id column and stays a subset of the
source data.

## Examples

``` r
trial_data |>
  cohort_start("Assessed for eligibility", id = id)
#> A ggconsort cohort of 1200 unique id values with 0 cohorts.
```
