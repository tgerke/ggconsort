trial <- function(...) {
  consort_trial(
    trial_data,
    arm = treatment,
    id = id,
    excluded = c(
      declined == 1 ~ "Declined to participate",
      prior_chemo == 1 ~ "Prior chemotherapy",
      bone_mets == 1 ~ "Bone metastasis"
    ),
    not_received = not_received_reason,
    discontinued = discontinued_reason,
    lost = lost_to_followup_reason,
    not_analyzed = not_analyzed_reason,
    ...
  )
}

box_label <- function(consort, name) {
  boxes <- consort_spec(consort)$boxes
  boxes$label[boxes$name == name]
}

test_that("consort_trial() defines a cohort for every count in the diagram", {
  study <- trial()

  expect_s3_class(study, "ggconsort")
  per_arm <- c(
    "allocated", "received", "not_received", "discontinued", "lost",
    "analyzed", "not_analyzed"
  )
  expect_named(
    study$data,
    c(
      ".full", "randomized", "not_randomized",
      paste0(per_arm, ".drug_a"), paste0(per_arm, ".drug_b")
    )
  )
  expect_equal(study$id, "id")
  expect_equal(study$labels$allocated.drug_b, "Allocated to Drug B")
})

test_that("the counts match cohorts defined independently with dplyr", {
  study <- trial()
  randomized <- dplyr::filter(trial_data, !is.na(treatment))
  arm_a <- dplyr::filter(randomized, treatment == "Drug A")
  count <- cohort_count_int(study)

  expect_equal(count[[".full"]], nrow(trial_data))
  expect_equal(count[["randomized"]], nrow(randomized))
  expect_equal(count[["not_randomized"]], nrow(trial_data) - nrow(randomized))
  expect_equal(count[["allocated.drug_a"]], nrow(arm_a))
  expect_equal(count[["received.drug_a"]], sum(arm_a$not_received == 0))
  expect_equal(count[["not_received.drug_a"]], sum(arm_a$not_received == 1))
  expect_equal(count[["discontinued.drug_a"]], sum(arm_a$discontinued == 1))
  expect_equal(count[["lost.drug_a"]], sum(arm_a$lost_to_followup == 1))
  expect_equal(count[["analyzed.drug_a"]], sum(arm_a$not_analyzed == 0))
  expect_equal(count[["not_analyzed.drug_a"]], sum(arm_a$not_analyzed == 1))

  # and every split adds up
  expect_no_error(
    study |>
      cohort_check(.full, randomized, not_randomized) |>
      cohort_check(randomized, allocated.drug_a, allocated.drug_b) |>
      cohort_check(allocated.drug_a, received.drug_a, not_received.drug_a) |>
      cohort_check(allocated.drug_b, analyzed.drug_b, not_analyzed.drug_b)
  )
  expect_identical(
    cohort_pull(study, analyzed.drug_a)$id,
    arm_a$id[arm_a$not_analyzed == 0]
  )
})

test_that("the boxes carry the CONSORT 2025 lines, with reasons", {
  study <- trial()

  expect_equal(box_label(study, ".full"), "Assessed for eligibility (n = 1,200)")
  expect_equal(
    box_label(study, "not_randomized"),
    paste(
      "Excluded (n = 262)",
      "\u2022 Declined to participate (n = 59)",
      "\u2022 Prior chemotherapy (n = 113)",
      "\u2022 Bone metastasis (n = 90)",
      sep = "\n"
    )
  )
  expect_equal(box_label(study, "randomized"), "Randomized (n = 938)")
  expect_equal(
    box_label(study, "allocated.drug_a"),
    paste(
      "Allocated to Drug A (n = 469)",
      "Received allocated intervention (n = 463)",
      "Did not receive allocated intervention (n = 6)",
      "\u2022 No longer eligible (n = 2)",
      "\u2022 Withdrew consent (n = 4)",
      sep = "\n"
    )
  )
  expect_equal(
    box_label(study, "followup.drug_b"),
    paste(
      "Discontinued intervention (n = 19)",
      "\u2022 Adverse event (n = 9)",
      "\u2022 Disease progression (n = 6)",
      "\u2022 Patient decision (n = 4)",
      "Lost to follow-up for primary outcome (n = 17)",
      "\u2022 Could not be contacted (n = 7)",
      "\u2022 Withdrew from follow-up (n = 6)",
      "\u2022 Moved away (n = 4)",
      sep = "\n"
    )
  )
  expect_equal(
    box_label(study, "analyzed.drug_a"),
    paste(
      "Analyzed for primary outcome (n = 457)",
      "Excluded from analysis (n = 12)",
      "\u2022 No outcome data (n = 10)",
      "\u2022 Randomized in error (n = 2)",
      sep = "\n"
    )
  )
})

test_that("the diagram is laid out as the CONSORT template", {
  spec <- consort_spec(trial())

  expect_equal(spec$boxes$row, c(1, 2, 3, 4, 5, 6, 4, 5, 6))
  expect_equal(spec$boxes$col, c(0, 0, 0, -1, -1, -1, 1, 1, 1))
  expect_equal(spec$boxes$attach[[2]], "right")

  expect_equal(spec$stages$label, c("Enrollment", "Allocation", "Follow-up", "Analysis"))
  expect_equal(spec$stages$row, c(1, 4, 5, 6))
  expect_equal(spec$stages$row2, c(3, 4, 5, 6))

  tee <- spec$edges[!is.na(spec$edges$tee), ]
  expect_equal(tee$start, c("randomized", "randomized"))
  expect_equal(tee$end, c("allocated.drug_a", "allocated.drug_b"))
  expect_equal(nrow(spec$edges), 8)
})

test_that("every arm lists the same reasons, zero counts included", {
  data <- dplyr::tibble(
    id = 1:6,
    arm = rep(c("A", "B"), each = 3),
    why = c("Died", "Moved", NA, "Moved", NA, NA)
  )
  study <- consort_trial(data, arm = arm, id = id, lost = why)

  expect_equal(
    box_label(study, "followup.b"),
    paste(
      "Lost to follow-up for primary outcome (n = 1)",
      "\u2022 Moved (n = 1)",
      "\u2022 Died (n = 0)",
      sep = "\n"
    )
  )
})

test_that("arguments that are left out leave their lines out", {
  randomized_only <- dplyr::filter(trial_data, !is.na(treatment))
  study <- consort_trial(randomized_only, arm = treatment, id = id)
  spec <- consort_spec(study)

  # nobody was excluded, so the diagram starts at randomization
  expect_named(
    study$data,
    c(".full", "randomized", "allocated.drug_a", "allocated.drug_b")
  )
  expect_equal(spec$boxes$name, c("randomized", "allocated.drug_a", "allocated.drug_b"))
  expect_equal(spec$boxes$label[[2]], "Allocated to Drug A (n = 469)")
  expect_equal(spec$stages$label, c("Enrollment", "Allocation"))

  analysis_only <- consort_trial(
    randomized_only, arm = treatment, id = id,
    not_analyzed = not_analyzed_reason
  )
  expect_equal(
    consort_spec(analysis_only)$stages$label,
    c("Enrollment", "Allocation", "Analysis")
  )
  expect_equal(consort_spec(analysis_only)$boxes$row, c(1, 2, 3, 2, 3))
})

test_that("participants without an arm are excluded even with no reasons", {
  study <- consort_trial(trial_data, arm = treatment, id = id)

  expect_equal(box_label(study, "not_randomized"), "Excluded (n = 262)")
  expect_false(".reason" %in% names(study$data$not_randomized))
})

test_that("an excluded participant without a reason falls under other reasons", {
  study <- consort_trial(
    trial_data, arm = treatment, id = id,
    excluded = c(declined == 1 ~ "Declined to participate")
  )

  expect_equal(
    box_label(study, "not_randomized"),
    paste(
      "Excluded (n = 262)",
      "\u2022 Declined to participate (n = 59)",
      "\u2022 Other reasons (n = 203)",
      sep = "\n"
    )
  )
})

test_that("an indicator or an expression gives a count without reasons", {
  study <- consort_trial(
    trial_data, arm = treatment, id = id,
    not_received = not_received,
    not_analyzed = not_analyzed == 1
  )

  expect_equal(
    box_label(study, "allocated.drug_a"),
    paste(
      "Allocated to Drug A (n = 469)",
      "Received allocated intervention (n = 463)",
      "Did not receive allocated intervention (n = 6)",
      sep = "\n"
    )
  )
  expect_equal(
    box_label(study, "analyzed.drug_b"),
    "Analyzed for primary outcome (n = 462)\nExcluded from analysis (n = 7)"
  )
})

test_that("formulas work for any loss", {
  study <- consort_trial(
    trial_data, arm = treatment, id = id,
    discontinued = c(
      discontinued_reason %in% "Adverse event" ~ "Toxicity",
      discontinued == 1 ~ "Other"
    )
  )

  expect_equal(
    box_label(study, "followup.drug_a"),
    paste(
      "Discontinued intervention (n = 23)",
      "\u2022 Toxicity (n = 9)",
      "\u2022 Other (n = 14)",
      sep = "\n"
    )
  )
})

test_that("arms are placed symmetrically, however many there are", {
  expect_equal(arm_columns(1), 0)
  expect_equal(arm_columns(2), c(-1, 1))
  expect_equal(arm_columns(3), c(-1, 0, 1))
  expect_equal(arm_columns(4), c(-2, -1, 1, 2))
  expect_equal(arm_columns(5), c(-2, -1, 0, 1, 2))

  three <- dplyr::tibble(id = 1:9, arm = factor(rep(c("Low", "High", "Placebo"), 3), levels = c("Placebo", "Low", "High")))
  study <- consort_trial(three, arm = arm, id = id)
  spec <- consort_spec(study)

  # arms follow the factor's levels
  expect_equal(spec$boxes$name, c("randomized", "allocated.placebo", "allocated.low", "allocated.high"))
  expect_equal(spec$boxes$col, c(0, -1, 0, 1))
  expect_equal(spec$edges$tee, rep("randomized-tee", 3))
})

test_that("a single arm gets a plain arrow and the main column", {
  one <- dplyr::tibble(id = 1:5, arm = "Treatment", gone = c(1, 0, 0, 0, 0))
  study <- consort_trial(
    one, arm = arm, id = id, lost = gone,
    labels = consort_labels(randomized = "Enrolled", allocated = "Started {arm}")
  )
  spec <- consort_spec(study)

  expect_equal(spec$boxes$col, c(0, 0, 0))
  expect_equal(spec$boxes$label[1:2], c("Enrolled (n = 5)", "Started Treatment (n = 5)"))
  expect_true(all(is.na(spec$edges$tee)))
})

test_that("labels can use the official British wording, and stages can go", {
  study <- trial(labels = consort_labels(spelling = "UK"), stages = FALSE)
  spec <- consort_spec(study)

  expect_equal(spec$boxes$label[[3]], "Randomised (n = 938)")
  expect_match(box_label(study, "analyzed.drug_a"), "^Analysed for primary outcome")
  expect_equal(nrow(spec$stages), 0)

  with_stages <- trial(labels = consort_labels(spelling = "UK"))
  expect_equal(consort_spec(with_stages)$stages$label[[1]], "Enrolment")
})

test_that("several rows per participant are counted once", {
  visits <- trial_data[rep(seq_len(nrow(trial_data)), each = 2), ]
  study <- consort_trial(
    visits, arm = treatment, id = id, not_analyzed = not_analyzed_reason
  )

  expect_equal(cohort_count_int(study)[["randomized"]], 938L)
  expect_equal(cohort_count_int(study)[["analyzed.drug_a"]], 457L)
  expect_equal(nrow(study$data$randomized), 2 * 938)
})

test_that("the alt text reads the whole diagram", {
  small <- dplyr::tibble(
    id = 1:8,
    arm = c("A", "A", "A", "B", "B", "B", NA, NA),
    out = c("Withdrew", NA, NA, NA, NA, NA, NA, NA)
  )
  study <- consort_trial(small, arm = arm, id = id, not_analyzed = out)

  expect_equal(
    consort_alt_text(study),
    paste(
      "Flow diagram.",
      "Enrollment: Assessed for eligibility (n = 8).",
      "Excluded (n = 2).",
      "Randomized (n = 6).",
      "Allocation: Allocated to A (n = 3).",
      "Allocated to B (n = 3).",
      "Analysis: Analyzed for primary outcome (n = 2);",
      "Excluded from analysis (n = 1): Withdrew (n = 1).",
      "Analyzed for primary outcome (n = 3);",
      "Excluded from analysis (n = 0): Withdrew (n = 0)."
    )
  )
})

test_that("inconsistent data is reported", {
  expect_snapshot(error = TRUE, {
    # a reason for exclusion for someone who was randomized
    consort_trial(
      trial_data, arm = treatment, id = id,
      excluded = c(prior_chemo == 0 ~ "No prior chemotherapy")
    )
    # an indicator that is missing for randomized participants
    consort_trial(
      dplyr::tibble(id = 1:4, arm = c("A", "B", "A", "B"), gone = c(1, NA, 0, NA)),
      arm = arm, id = id, lost = gone
    )
    # a condition that is missing for randomized participants
    consort_trial(
      dplyr::tibble(id = 1:4, arm = c("A", "B", "A", "B"), gone = c(1, NA, 0, 0)),
      arm = arm, id = id, lost = c(gone == 1 ~ "Gone")
    )
    # one participant in two arms
    consort_trial(
      dplyr::tibble(id = c(1, 1, 2), arm = c("A", "B", "A")),
      arm = arm, id = id
    )
  })
})

test_that("screening conditions only have to be known for those screened out", {
  data <- dplyr::tibble(
    id = 1:7,
    arm = c("A", "B", "A", "B", NA, NA, NA),
    fail = c(NA, NA, NA, NA, "age", "consent", NA)
  )

  # `fail` is missing for everyone who was randomized
  study <- consort_trial(
    data[1:6, ], arm = arm, id = id,
    excluded = c(fail == "age" ~ "Too young", fail == "consent" ~ "No consent")
  )
  expect_equal(
    box_label(study, "not_randomized"),
    "Excluded (n = 2)\n\u2022 Too young (n = 1)\n\u2022 No consent (n = 1)"
  )

  # but a screened-out participant with a missing condition is still an error
  expect_snapshot(
    error = TRUE,
    consort_trial(
      data, arm = arm, id = id, excluded = c(fail == "age" ~ "Too young")
    )
  )
})

test_that("values for participants who were not randomized are ignored", {
  data <- dplyr::tibble(
    id = 1:5,
    arm = c("A", "B", "A", "B", NA),
    gone = c(1, 0, 0, 0, NA)
  )

  expect_no_error(
    study <- consort_trial(data, arm = arm, id = id, lost = c(gone == 1 ~ "Gone"))
  )
  expect_equal(cohort_count_int(study)[["lost.a"]], 1L)
  expect_no_error(consort_trial(data, arm = arm, id = id, lost = gone))
})

test_that("not receiving and discontinuing the intervention together is flagged", {
  data <- dplyr::tibble(
    id = 1:4, arm = c("A", "B", "A", "B"),
    never = c(1, 0, 0, 0), stopped = c(1, 1, 0, 0)
  )

  expect_snapshot(
    study <- consort_trial(
      data, arm = arm, id = id, not_received = never, discontinued = stopped
    )
  )
  expect_s3_class(study, "ggconsort")
})

test_that("consort_trial() checks its arguments", {
  expect_snapshot(error = TRUE, {
    consort_trial(1:10, arm = treatment)
    consort_trial(trial_data, arm = c(treatment, declined))
    consort_trial(trial_data, arm = nope)
    consort_trial(dplyr::tibble(arm = c(NA, NA)), arm = arm)
    consort_trial(dplyr::tibble(arm = c("Drug A", "drug-a")), arm = arm)
    consort_trial(trial_data, arm = treatment, labels = list(randomized = "R"))
    consort_trial(trial_data, arm = treatment, stages = "yes")
    consort_trial(trial_data, arm = treatment, lost = "lost_to_followup_reason")
    consort_trial(trial_data, arm = treatment, lost = id)
    consort_trial(trial_data, arm = treatment, lost = Sys.Date())
  })
})

test_that("consort_labels() starts from a spelling and takes replacements", {
  us <- consort_labels()
  uk <- consort_labels("UK", lost = "Withdrew")

  expect_s3_class(us, "consort_labels")
  expect_equal(us$randomized, "Randomized")
  expect_equal(us$stages, c("Enrollment", "Allocation", "Follow-up", "Analysis"))
  expect_equal(uk$randomized, "Randomised")
  expect_equal(uk$analyzed, "Analysed for primary outcome")
  expect_equal(uk$stages[[1]], "Enrolment")
  expect_equal(uk$lost, "Withdrew")
  expect_equal(
    consort_labels(stages = c("One", "Two", "Three", "Four"))$stages,
    c("One", "Two", "Three", "Four")
  )

  expect_snapshot(error = TRUE, {
    consort_labels("AU")
    consort_labels(randomized = c("A", "B"))
    consort_labels(stages = c("One", "Two"))
  })
})

test_that("a trial diagram renders consistently", {
  skip_if_not_installed("vdiffr")

  vdiffr::expect_doppelganger("consort-trial", plot(trial()))
})
