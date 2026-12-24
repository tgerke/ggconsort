# Wording for a CONSORT diagram

The labels
[`consort_trial()`](https://tgerke.github.io/ggconsort/reference/consort_trial.md)
puts in its boxes and stage labels. Start from American or British
spelling and replace any label by name.

## Usage

``` r
consort_labels(
  spelling = c("US", "UK"),
  assessed = NULL,
  excluded = NULL,
  other_reasons = NULL,
  randomized = NULL,
  allocated = NULL,
  received = NULL,
  not_received = NULL,
  discontinued = NULL,
  lost = NULL,
  analyzed = NULL,
  not_analyzed = NULL,
  stages = NULL
)
```

## Arguments

- spelling:

  `"US"` (the default) or `"UK"`.

- assessed:

  The starting box.

- excluded:

  The box of participants excluded before randomization.

- other_reasons:

  The reason shown for excluded participants who have none.

- randomized:

  The box of randomized participants.

- allocated:

  The first line of each arm. `{arm}` is replaced with the name of the
  arm.

- received, not_received:

  The lines on receipt of the allocated intervention.

- discontinued, lost:

  The lines of the follow-up box.

- analyzed, not_analyzed:

  The lines of the analysis box.

- stages:

  The four stage labels, in order.

## Value

A list of labels, for the `labels` argument of
[`consort_trial()`](https://tgerke.github.io/ggconsort/reference/consort_trial.md).

## Details

`spelling = "UK"` gives the wording of the official CONSORT 2025
template ("Randomised", "Analysed for primary outcome", "Enrolment").

## Examples

``` r
consort_labels(spelling = "UK")$randomized
#> [1] "Randomised"

# a single-arm study with its own wording
consort_labels(
  randomized = "Enrolled",
  allocated = "Treated with {arm}",
  lost = "Withdrew from the study"
)$allocated
#> [1] "Treated with {arm}"
```
