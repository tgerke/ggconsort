library(dplyr)

set.seed(8675309)

n <- 1200

screen_data <- tibble(
  id = sample(10000:99999, size = n, replace = FALSE),
  declined = sample(0:1, n, replace = TRUE, prob = c(.95, .05)),
  prior_chemo = sample(0:1, n, replace = TRUE, prob = c(.90, .10)),
  bone_mets = sample(0:1, n, replace = TRUE, prob = c(.90, .10)),
) |>
  mutate(
    excluded = if_else(declined | prior_chemo | bone_mets, 1, 0)
  )

randomized <- screen_data |>
  filter(excluded == 0) |>
  mutate(
    treatment = if_else(row_number() %% 2 == 1, "Drug A", "Drug B")
  )

trial_data <- screen_data |>
  select(-excluded) |>
  left_join(
    randomized |>
      select(id, treatment),
    by = "id"
  )

# follow-up and analysis outcomes for randomized patients (NA otherwise);
# drawn after all earlier sampling so the original columns are unchanged
followup <- randomized |>
  transmute(
    id,
    lost_to_followup = sample(0:1, n(), replace = TRUE, prob = c(.96, .04)),
    discontinued = sample(0:1, n(), replace = TRUE, prob = c(.95, .05)),
    not_analyzed = sample(0:1, n(), replace = TRUE, prob = c(.98, .02))
  )

# CONSORT 2025 asks whether the allocated intervention was received and for a
# reason behind every loss. Again drawn last, so nothing above changes.
pick_reason <- function(flag, reasons, prob) {
  if_else(
    flag == 1,
    sample(reasons, length(flag), replace = TRUE, prob = prob),
    NA_character_
  )
}

detail <- followup |>
  mutate(
    # a patient who discontinued the intervention must have started it
    not_received = if_else(
      discontinued == 0,
      sample(0:1, n(), replace = TRUE, prob = c(.985, .015)),
      0L
    ),
    not_received_reason = pick_reason(
      not_received,
      c("Withdrew consent", "No longer eligible"),
      c(.6, .4)
    ),
    discontinued_reason = pick_reason(
      discontinued,
      c("Adverse event", "Disease progression", "Patient decision"),
      c(.4, .35, .25)
    ),
    lost_to_followup_reason = pick_reason(
      lost_to_followup,
      c("Could not be contacted", "Moved away", "Withdrew from follow-up"),
      c(.5, .2, .3)
    ),
    not_analyzed_reason = pick_reason(
      not_analyzed,
      c("No outcome data", "Randomized in error"),
      c(.75, .25)
    )
  )

trial_data <- trial_data |>
  left_join(detail, by = "id") |>
  select(
    id, declined, prior_chemo, bone_mets, treatment,
    not_received, not_received_reason,
    discontinued, discontinued_reason,
    lost_to_followup, lost_to_followup_reason,
    not_analyzed, not_analyzed_reason
  )

# usethis::use_data(trial_data, overwrite = TRUE)
