# inconsistent data is reported

    Code
      consort_trial(trial_data, arm = treatment, id = id, excluded = c(prior_chemo ==
        0 ~ "No prior chemotherapy"))
    Condition
      Error in `consort_trial()`:
      ! 938 participants have both an `arm` and a reason for exclusion.
      i `excluded` describes participants who were not randomized.
    Code
      consort_trial(dplyr::tibble(id = 1:4, arm = c("A", "B", "A", "B"), gone = c(1,
        NA, 0, NA)), arm = arm, id = id, lost = gone)
    Condition
      Error in `consort_trial()`:
      ! `lost` is `NA` for 2 participants, so the data doesn't say whether it applies to them.
    Code
      consort_trial(dplyr::tibble(id = 1:4, arm = c("A", "B", "A", "B"), gone = c(1,
        NA, 0, 0)), arm = arm, id = id, lost = c(gone == 1 ~ "Gone"))
    Condition
      Error in `consort_trial()`:
      ! `gone == 1` is `NA` for 1 participant, so the data doesn't say whether `lost` applies to them.
      i Decide what happens to them in the condition, e.g. with `is.na()` or `%in%`.
    Code
      consort_trial(dplyr::tibble(id = c(1, 1, 2), arm = c("A", "B", "A")), arm = arm,
      id = id)
    Condition
      Error in `consort_trial()`:
      ! `arm` must give one value per participant.
      x 1 value of `id` has rows that disagree.

# screening conditions only have to be known for those screened out

    Code
      consort_trial(data, arm = arm, id = id, excluded = c(fail == "age" ~
      "Too young"))
    Condition
      Error in `consort_trial()`:
      ! `fail == "age"` is `NA` for 1 participant, so the data doesn't say whether `excluded` applies to them.
      i Decide what happens to them in the condition, e.g. with `is.na()` or `%in%`.

# not receiving and discontinuing the intervention together is flagged

    Code
      study <- consort_trial(data, arm = arm, id = id, not_received = never,
        discontinued = stopped)
    Condition
      Warning:
      1 participant is recorded both as not receiving the intervention and as discontinuing it.
      i The diagram counts them in both lines.

# consort_trial() checks its arguments

    Code
      consort_trial(1:10, arm = treatment)
    Condition
      Error in `consort_trial()`:
      ! `.data` must be a data frame, not an integer vector.
    Code
      consort_trial(trial_data, arm = c(treatment, declined))
    Condition
      Error in `consort_trial()`:
      ! `arm` must select exactly one column, not 2.
    Code
      consort_trial(trial_data, arm = nope)
    Condition
      Error in `consort_trial()`:
      ! Can't select columns that don't exist.
      x Column `nope` doesn't exist.
    Code
      consort_trial(dplyr::tibble(arm = c(NA, NA)), arm = arm)
    Condition
      Error in `consort_trial()`:
      ! Nobody has a value of `arm`, so there is nobody to allocate.
    Code
      consort_trial(dplyr::tibble(arm = c("Drug A", "drug-a")), arm = arm)
    Condition
      Error in `consort_trial()`:
      ! Can't make distinct cohort names from the values of `arm`.
      x "Drug A" and "drug-a" become "drug_a" and "drug_a".
    Code
      consort_trial(trial_data, arm = treatment, labels = list(randomized = "R"))
    Condition
      Error in `consort_trial()`:
      ! `labels` must come from `consort_labels()`.
    Code
      consort_trial(trial_data, arm = treatment, stages = "yes")
    Condition
      Error in `consort_trial()`:
      ! `stages` must be `TRUE` or `FALSE`.
    Code
      consort_trial(trial_data, arm = treatment, lost = "lost_to_followup_reason")
    Condition
      Error in `consort_trial()`:
      ! `lost` must give one value per row, not 1.
      i To use the column `lost_to_followup_reason`, give its name without quotes.
    Code
      consort_trial(trial_data, arm = treatment, lost = id)
    Condition
      Error in `consort_trial()`:
      ! A numeric `lost` must be an indicator of 0s and 1s.
    Code
      consort_trial(trial_data, arm = treatment, lost = Sys.Date())
    Condition
      Error in `consort_trial()`:
      ! `lost` must give one value per row, not 1.

# consort_labels() starts from a spelling and takes replacements

    Code
      consort_labels("AU")
    Condition
      Error in `consort_labels()`:
      ! `spelling` must be one of "US" or "UK", not "AU".
    Code
      consort_labels(randomized = c("A", "B"))
    Condition
      Error in `consort_labels()`:
      ! `randomized` must be a single string.
    Code
      consort_labels(stages = c("One", "Two"))
    Condition
      Error in `consort_labels()`:
      ! `stages` must be four strings, one per stage.

