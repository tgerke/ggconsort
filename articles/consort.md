# A CONSORT 2025 diagram

The [CONSORT 2025 statement](https://doi.org/10.1136/bmj-2024-081123)
replaces CONSORT 2010. It asks every report of a randomized trial to
account for the flow of participants, and strongly recommends doing so
in a diagram. For each group, the diagram gives the numbers randomly
assigned, receiving the intended intervention, and analyzed for the
primary outcome (item 22a), along with losses and exclusions after
randomization and the reasons for them (item 22b).

[`consort_trial()`](https://tgerke.github.io/ggconsort/reference/consort_trial.md)
builds that diagram from participant-level data.

## What the diagram has to show

The [explanation and elaboration
paper](https://doi.org/10.1136/bmj-2024-081124) lists the counts for
each stage. The last column is the
[`consort_trial()`](https://tgerke.github.io/ggconsort/reference/consort_trial.md)
argument that supplies them.

| Stage | Participants counted | Losses to report, with reasons | Argument |
|----|----|----|----|
| Enrollment | Assessed for eligibility | Did not meet the criteria, or declined | `excluded` |
| Randomization | Randomly assigned |  | `arm` |
| Allocation | Received the intervention as allocated, by group | Did not receive it | `not_received` |
| Follow-up | Completed the intervention and follow-up, by group | Discontinued the intervention; lost to follow-up for the primary outcome | `discontinued`, `lost` |
| Analysis | Analyzed for the primary outcome, by group | Excluded from that analysis | `not_analyzed` |

Discontinuing the intervention and being lost to follow-up are separate
lines because they are different events. A participant can stop
treatment and still be followed for the outcome. The template reports
the Follow-up stage through these losses and has no line for those who
completed it.

The statement prescribes no format for the diagram, so the layout and
styling are yours to choose.

## One call

`trial_data` ships with ggconsort: 1,200 patients who were approached
about a trial comparing Drug A to Drug B, one row per patient.
`treatment` is missing for the patients who were not randomized, and
each `_reason` column is missing unless that loss happened to the
patient.

``` r

library(ggconsort)

study <- consort_trial(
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
  not_analyzed = not_analyzed_reason
)
```

``` r

study
```

![Flow diagram. Enrollment: Assessed for eligibility (n = 1,200).
Excluded (n = 262): Declined to participate (n = 59); Prior chemotherapy
(n = 113); Bone metastasis (n = 90). Randomized (n = 938). Allocation:
Allocated to Drug A (n = 469); Received allocated intervention (n =
463); Did not receive allocated intervention (n = 6): No longer eligible
(n = 2); Withdrew consent (n = 4). Allocated to Drug B (n = 469);
Received allocated intervention (n = 459); Did not receive allocated
intervention (n = 10): No longer eligible (n = 6); Withdrew consent (n =
4). Follow-up: Discontinued intervention (n = 23): Adverse event (n =
9); Disease progression (n = 8); Patient decision (n = 6); Lost to
follow-up for primary outcome (n = 16): Could not be contacted (n = 9);
Withdrew from follow-up (n = 4); Moved away (n = 3). Discontinued
intervention (n = 19): Adverse event (n = 9); Disease progression (n =
6); Patient decision (n = 4); Lost to follow-up for primary outcome (n =
17): Could not be contacted (n = 7); Withdrew from follow-up (n = 6);
Moved away (n = 4). Analysis: Analyzed for primary outcome (n = 457);
Excluded from analysis (n = 12): No outcome data (n = 10); Randomized in
error (n = 2). Analyzed for primary outcome (n = 462); Excluded from
analysis (n = 7): No outcome data (n = 5); Randomized in error (n =
2).](consort_files/figure-html/trial-plot-1.png)

## Describing a loss

Each loss can be described in three ways.

A column of reasons is the most direct. It holds text for the
participants affected and is missing or blank for everyone else. That is
how the last four arguments are given above.

An indicator, or an expression that gives one, says who was affected but
not why. The diagram then shows the count alone. CONSORT asks for
reasons, so this is for data that doesn’t have them.

``` r

consort_trial(trial_data, arm = treatment, not_analyzed = not_analyzed == 1)
```

Conditions with reasons, written as formulas, are tried in order, and
each participant gets the first reason that applies. `excluded` above
uses them because `trial_data` records screening as three separate
indicators. A patient who both declined and had prior chemotherapy is
counted once, under “Declined to participate”.

A condition must be `TRUE` or `FALSE` for every participant it is asked
about. If it is `NA`,
[`consort_trial()`](https://tgerke.github.io/ggconsort/reference/consort_trial.md)
stops and says for how many, because the data doesn’t say which side of
the split they belong on.

`excluded` describes the participants with no `arm`. One of them without
a reason is counted under “Other reasons”, and a reason for someone who
was randomized is an error.

## The cohorts behind the counts

The result holds the cohorts the diagram was counted from, each with its
label.

``` r

summary(study)
#> # A tibble: 17 × 3
#>    cohort              count label                                 
#>    <chr>               <int> <chr>                                 
#>  1 .full                1200 Assessed for eligibility              
#>  2 randomized            938 Randomized                            
#>  3 not_randomized        262 Excluded                              
#>  4 allocated.drug_a      469 Allocated to Drug A                   
#>  5 received.drug_a       463 Received allocated intervention       
#>  6 not_received.drug_a     6 Did not receive allocated intervention
#>  7 discontinued.drug_a    23 Discontinued intervention             
#>  8 lost.drug_a            16 Lost to follow-up for primary outcome 
#>  9 analyzed.drug_a       457 Analyzed for primary outcome          
#> 10 not_analyzed.drug_a    12 Excluded from analysis                
#> 11 allocated.drug_b      469 Allocated to Drug B                   
#> 12 received.drug_b       459 Received allocated intervention       
#> 13 not_received.drug_b    10 Did not receive allocated intervention
#> 14 discontinued.drug_b    19 Discontinued intervention             
#> 15 lost.drug_b            17 Lost to follow-up for primary outcome 
#> 16 analyzed.drug_b       462 Analyzed for primary outcome          
#> 17 not_analyzed.drug_b     7 Excluded from analysis
```

They are ordinary data frames. The population analyzed for the primary
outcome in the Drug A arm is the same object the diagram counted:

``` r

cohort_pull(study, analyzed.drug_a)
#> # A tibble: 457 × 13
#>       id declined prior_chemo bone_mets treatment not_received
#>    <int>    <int>       <int>     <int> <chr>            <int>
#>  1 65464        0           0         0 Drug A               0
#>  2 92586        0           0         0 Drug A               0
#>  3 89052        0           0         0 Drug A               0
#>  4 80724        0           0         0 Drug A               0
#>  5 48837        0           0         0 Drug A               0
#>  6 57285        0           0         0 Drug A               0
#>  7 65239        0           0         0 Drug A               0
#>  8 84443        0           0         0 Drug A               0
#>  9 27997        0           0         0 Drug A               0
#> 10 58752        0           0         0 Drug A               0
#> # ℹ 447 more rows
#> # ℹ 7 more variables: not_received_reason <chr>, discontinued <int>,
#> #   discontinued_reason <chr>, lost_to_followup <int>,
#> #   lost_to_followup_reason <chr>, not_analyzed <int>,
#> #   not_analyzed_reason <chr>
```

Cohorts of losses carry the reason in a `.reason` column, which is where
the counts of reasons come from.

## Adapting the diagram

The statement expects the diagram to be adapted to the trial. Leave an
argument out and its lines are left out. If nobody in the data lacks an
`arm`, the diagram starts at randomization, which suits a trial whose
screening numbers are not known.

Any number of arms is laid out symmetrically. Here the Drug B arm is
split in two to make a three-arm trial, without follow-up detail:

``` r

three_arm <- trial_data |>
  dplyr::mutate(
    treatment = dplyr::case_when(
      is.na(treatment) ~ NA_character_,
      treatment == "Drug A" ~ "Drug A",
      id %% 2 == 0 ~ "Drug B, low dose",
      TRUE ~ "Drug B, high dose"
    )
  ) |>
  consort_trial(
    arm = treatment,
    id = id,
    not_analyzed = not_analyzed_reason
  )
```

``` r

three_arm
```

![Flow diagram. Enrollment: Assessed for eligibility (n = 1,200).
Excluded (n = 262). Randomized (n = 938). Allocation: Allocated to Drug
A (n = 469). Allocated to Drug B, high dose (n = 228). Allocated to Drug
B, low dose (n = 241). Analysis: Analyzed for primary outcome (n = 457);
Excluded from analysis (n = 12): No outcome data (n = 10); Randomized in
error (n = 2). Analyzed for primary outcome (n = 224); Excluded from
analysis (n = 4): No outcome data (n = 4); Randomized in error (n = 0).
Analyzed for primary outcome (n = 238); Excluded from analysis (n = 3):
No outcome data (n = 1); Randomized in error (n =
2).](consort_files/figure-html/three-arms-plot-1.png)

Arms appear in alphabetical order, or in the order of the levels if
`arm` is a factor.

### Wording

[`consort_labels()`](https://tgerke.github.io/ggconsort/reference/consort_labels.md)
holds the text of every box and stage label. The official template uses
British spellings, which `spelling = "UK"` provides, and any label can
be replaced by name.

``` r

uk <- consort_trial(
  trial_data,
  arm = treatment,
  id = id,
  not_analyzed = not_analyzed_reason,
  labels = consort_labels(
    spelling = "UK",
    allocated = "Randomised to {arm}"
  )
)
```

### Styling, size, and alt text

The result is a `ggconsort` object. Printing it draws it in the default
style. [`plot()`](https://rdrr.io/r/graphics/plot.default.html) passes
arguments on to
[`geom_consort()`](https://tgerke.github.io/ggconsort/reference/geom_consort.md),
and `style = "classic"` gives the look of the official template.

``` r

plot(uk, style = "classic")
```

![Flow diagram. Enrolment: Assessed for eligibility (n = 1,200).
Excluded (n = 262). Randomised (n = 938). Allocation: Randomised to Drug
A (n = 469). Randomised to Drug B (n = 469). Analysis: Analysed for
primary outcome (n = 457); Excluded from analysis (n = 12): No outcome
data (n = 10); Randomized in error (n = 2). Analysed for primary outcome
(n = 462); Excluded from analysis (n = 7): No outcome data (n = 5);
Randomized in error (n = 2).](consort_files/figure-html/classic-1.png)

The figures in this article are sized with
[`consort_size()`](https://tgerke.github.io/ggconsort/reference/consort_size.md),
which reports the width and height a diagram needs, and described with
[`consort_alt_text()`](https://tgerke.github.io/ggconsort/reference/consort_alt_text.md),
which writes alt text from the labels that are drawn. In a Quarto or R
Markdown chunk:

```` markdown
```{r}
#| fig-width: !expr consort_size(study)[["width"]]
#| fig-height: !expr consort_size(study)[["height"]]
#| fig-alt: !expr consort_alt_text(study)
study
```
````

`consort_save("figure-1.pdf", study)` saves a diagram at that size.

A trial that doesn’t fit the template (a run-in period, a second
randomization, arms that are pooled for analysis) can be laid out box by
box. See [Laying out a diagram by
hand](https://tgerke.github.io/ggconsort/articles/custom.md).

## Other reporting guidance

Trial reports written for regulators follow ICH E3, the guideline on the
structure and content of clinical study reports. Its section 10.1 asks
for a clear accounting of every patient who entered the study: the
numbers randomized and completing each phase, and the reasons for all
discontinuations after randomization, by treatment group. It notes that
a flow chart is often helpful and prescribes no format. It also asks the
report to make clear whether patients were followed after stopping the
drug, which is the distinction the two follow-up lines of the CONSORT
diagram draw.

ICH E9(R1) makes the same distinction for analysis. Discontinuing the
assigned treatment is an intercurrent event, to be handled in the
definition of the estimand. Withdrawing from the study produces missing
data. CONSORT 2025 does not require estimands, and its explanation paper
describes the framework for trials that use it.

ClinicalTrials.gov asks for the same information as a table, in the
[Participant
Flow](https://clinicaltrials.gov/policy/results-definitions) section of
a results record: for each arm and period, the number who started and
completed, and the reasons the others did not. The cohorts of a
[`consort_trial()`](https://tgerke.github.io/ggconsort/reference/consort_trial.md)
result are a starting point for it:
[`summary()`](https://rdrr.io/r/base/summary.html) gives the number
allocated to each arm and the number with each loss, and the `.reason`
columns give the reasons.
