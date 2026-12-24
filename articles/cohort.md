# Attrition diagrams for cohort studies

A cohort study reaches its analysis population by a series of
exclusions, and readers need to see them.
[STROBE](https://www.strobe-statement.org/) asks for the number of
individuals at each stage of a study, from those potentially eligible to
those analyzed, and suggests a flow diagram (item 13).

[`cohort_exclude()`](https://tgerke.github.io/ggconsort/reference/cohort_exclude.md)
records one exclusion step at a time, and
[`consort_flow()`](https://tgerke.github.io/ggconsort/reference/consort_flow.md)
draws the steps.

## A registry cohort

Here is a made-up registry extract with one row per patient: 500
patients, some too young, some missing the exposure or a covariate, and
some with no follow-up.

``` r

library(ggconsort)
library(dplyr)

set.seed(2026)
registry <- tibble(
  patient = 1:500,
  age = sample(12:90, 500, replace = TRUE),
  exposure = sample(c("Exposed", "Unexposed", NA), 500, replace = TRUE, prob = c(.45, .5, .05)),
  bmi = if_else(runif(500) < .08, NA_real_, rnorm(500, 27, 4)),
  followup_days = if_else(runif(500) < .06, 0L, sample(30:2000, 500, replace = TRUE))
)
```

## One step at a time

Each
[`cohort_exclude()`](https://tgerke.github.io/ggconsort/reference/cohort_exclude.md)
names the cohort that remains, with its label, and gives the reasons for
excluding everyone else as `condition ~ "reason"` formulas. The next
step starts from those who remained.

``` r

cohort <- registry |>
  cohort_start("Patients in the registry", id = patient) |>
  cohort_exclude(
    adults = "Adults",
    age < 18 ~ "Under 18"
  ) |>
  cohort_exclude(
    complete = "Complete baseline data",
    is.na(exposure) ~ "Exposure not recorded",
    is.na(bmi) ~ "BMI not recorded",
    .excluded = "Missing data"
  ) |>
  cohort_exclude(
    analysis = "Included in the analysis",
    followup_days == 0 ~ "No follow-up"
  )

cohort
#> A ggconsort cohort of 500 unique patient values with 6 cohorts:
#>   - adults (464)
#>   - not_adults (36)
#>   - complete (404)
#>   - not_complete (60)
#>   - analysis (383)
#>   - not_analysis (21)
```

Reasons are tried in order, as in
[`dplyr::case_when()`](https://dplyr.tidyverse.org/reference/case-and-replace-when.html),
so each patient is excluded for exactly one reason and the reasons add
up to the number excluded. A patient missing both the exposure and BMI
is counted under “Exposure not recorded”.

``` r

diagram <- consort_flow(cohort)
```

``` r

diagram
```

![Flow diagram. Patients in the registry (n = 500). Under 18 (n = 36).
Adults (n = 464). Missing data (n = 60): Exposure not recorded (n = 28);
BMI not recorded (n = 32). Complete baseline data (n = 404). No
follow-up (n = 21). Included in the analysis (n =
383).](cohort_files/figure-html/diagram-plot-1.png)

A step with one reason is labeled with that reason. A step with several
shows the label of the excluded cohort, set with `.excluded`, and lists
the reasons under it.

## Missing values are not dropped

Suppose the next exclusion is a BMI of 40 or more, written before the
step that deals with missing BMI:

``` r

registry |>
  cohort_start("Patients in the registry", id = patient) |>
  cohort_exclude(
    eligible = "BMI under 40",
    bmi >= 40 ~ "BMI of 40 or more"
  )
#> Error in `cohort_exclude()`:
#> ! `bmi >= 40` is `NA` for 36 participants, so the data doesn't say
#>   whether they are excluded.
#> ℹ Decide what happens to them in the condition, e.g. with `is.na()` or `%in%`.
```

`bmi >= 40` is `NA` for the patients with no BMI, so the data doesn’t
say whether they belong in the cohort. `dplyr::filter(bmi < 40)` would
drop them without a message, and the boxes of the diagram would no
longer add up.
[`cohort_exclude()`](https://tgerke.github.io/ggconsort/reference/cohort_exclude.md)
stops instead. Decide what should happen to them in the conditions:

``` r

registry |>
  cohort_start("Patients in the registry", id = patient) |>
  cohort_exclude(
    eligible = "BMI under 40",
    is.na(bmi) ~ "BMI not recorded",
    bmi >= 40 ~ "BMI of 40 or more"
  )
#> A ggconsort cohort of 500 unique patient values with 2 cohorts:
#>   - eligible (464)
#>   - not_eligible (36)
```

## Several rows per patient

Counts are numbers of patients because
[`cohort_start()`](https://tgerke.github.io/ggconsort/reference/cohort_start.md)
was given `id`. With one row per visit instead of one per patient, the
same code counts the same patients. An exclusion then has to be a
property of the patient: if a condition is true for some of a patient’s
rows and false for others,
[`cohort_exclude()`](https://tgerke.github.io/ggconsort/reference/cohort_exclude.md)
stops and says so.

## Reasons that are already in the data

When the data has a column that holds the reason for excluded patients
and is missing for the rest, pass it as `.by` in place of formulas.

``` r

cohort_exclude(analysis = "Included in the analysis", .by = exclusion_reason)
```

## Stage labels and the analysis data

[`consort_flow()`](https://tgerke.github.io/ggconsort/reference/consort_flow.md)
returns a `ggconsort` object, so it takes stage labels and any other
element. The starting cohort is on row 1, and step `k` puts its
exclusions on row `2k` and the cohort that remains on row `2k + 1`.

``` r

staged <- diagram |>
  consort_stage_add("Eligibility", row = c(1, 5)) |>
  consort_stage_add("Analysis", row = c(6, 7))
```

``` r

staged
```

![Flow diagram. Eligibility: Patients in the registry (n = 500). Under
18 (n = 36). Adults (n = 464). Missing data (n = 60): Exposure not
recorded (n = 28); BMI not recorded (n = 32). Complete baseline data (n
= 404). Analysis: No follow-up (n = 21). Included in the analysis (n =
383).](cohort_files/figure-html/stages-plot-1.png)

The analysis population is the cohort the last box counted:

``` r

cohort_pull(cohort, analysis)
#> # A tibble: 383 × 5
#>    patient   age exposure    bmi followup_days
#>      <int> <int> <chr>     <dbl>         <int>
#>  1       1    49 Exposed    27.0           689
#>  2       2    56 Exposed    25.7          1062
#>  3       3    47 Unexposed  28.0           353
#>  4       8    69 Exposed    29.8           879
#>  5       9    30 Unexposed  26.9           576
#>  6      10    90 Exposed    30.3           348
#>  7      11    21 Unexposed  20.8           472
#>  8      12    65 Exposed    21.6          1003
#>  9      13    29 Unexposed  31.7          1451
#> 10      14    45 Exposed    25.2           215
#> # ℹ 373 more rows
```
