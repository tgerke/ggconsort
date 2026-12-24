# Screened and randomized patients

A simulated dataset with everything a CONSORT 2025 flow diagram reports:
three screening exclusions, a treatment allocation and, for the
randomized patients, whether the allocated intervention was received,
whether it was discontinued, loss to follow-up, and exclusion from the
primary analysis, each with a reason.

## Usage

``` r
trial_data
```

## Format

A tibble with 1200 rows and 13 variables:

- id:

  patient ID

- declined:

  indicator for declining to participate

- prior_chemo:

  indicator for prior chemotherapy, a trial exclusion

- bone_mets:

  indicator for bone metastases, a trial exclusion

- treatment:

  treatment assignment (`NA` for patients who were not randomized)

- not_received:

  indicator for not receiving the allocated intervention

- not_received_reason:

  why the allocated intervention was not received

- discontinued:

  indicator for discontinuing the intervention

- discontinued_reason:

  why the intervention was discontinued

- lost_to_followup:

  indicator for loss to follow-up for the primary outcome

- lost_to_followup_reason:

  why the patient was lost to follow-up

- not_analyzed:

  indicator for exclusion from the primary analysis

- not_analyzed_reason:

  why the patient was excluded from the primary analysis

## Source

Simulated; see `dev/sim-data.R` in the package repository.

## Details

The indicators from `not_received` on are `NA` for patients who were not
randomized, and each reason is `NA` unless its indicator is 1.
