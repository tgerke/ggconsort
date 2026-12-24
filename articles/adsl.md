# From ADSL to a CONSORT diagram

A trial analyzed to CDISC standards has a subject-level analysis
dataset, ADSL, with one record per subject. Most of what a CONSORT
diagram reports is already in it, in variables the ADaM Implementation
Guide defines. This article maps those variables onto
[`consort_trial()`](https://tgerke.github.io/ggconsort/reference/consort_trial.md).

## The variables

| Variable | ADaMIG label | Use in the diagram |
|----|----|----|
| `USUBJID` | Unique Subject Identifier | `id` |
| `ARM` | Description of Planned Arm | `arm` |
| `TRTSDT` | Date of First Exposure to Treatment | missing for a subject who was never treated |
| `EOTSTT`, `DCTREAS` | End of Treatment Status, Reason for Discontinuation of Treatment | `discontinued` |
| `EOSSTT`, `DCSREAS` | End of Study Status, Reason for Discontinuation from Study | `lost` |
| `FASFL` | Full Analysis Set Population Flag | `not_analyzed` |

Population flags such as `FASFL` are defined in each study’s statistical
analysis plan, so check that the one you use is the population of the
primary analysis.

`DCSREAS` records why a subject left the study, which is broader than
the CONSORT line “Lost to follow-up for primary outcome”. The example
below relabels that line to say what the variable holds.

## An example ADSL

No ADSL ships with ggconsort. This one is made from the randomized
patients of `trial_data`, with reasons in upper case as controlled
terminology has them.

``` r

library(ggconsort)
library(dplyr)

adsl <- trial_data |>
  filter(!is.na(treatment)) |>
  transmute(
    USUBJID = paste0("GGC-001-", id),
    ARM = treatment,
    TRTSDT = if_else(not_received == 1, as.Date(NA), as.Date("2026-01-15")),
    EOTSTT = if_else(discontinued == 1, "DISCONTINUED", "COMPLETED"),
    DCTREAS = toupper(discontinued_reason),
    EOSSTT = if_else(lost_to_followup == 1, "DISCONTINUED", "COMPLETED"),
    DCSREAS = toupper(lost_to_followup_reason),
    FASFL = if_else(not_analyzed == 1, "N", "Y")
  )

head(adsl)
#> # A tibble: 6 × 8
#>   USUBJID       ARM    TRTSDT     EOTSTT    DCTREAS EOSSTT    DCSREAS FASFL
#>   <chr>         <chr>  <date>     <chr>     <chr>   <chr>     <chr>   <chr>
#> 1 GGC-001-65464 Drug A 2026-01-15 COMPLETED NA      COMPLETED NA      Y    
#> 2 GGC-001-48228 Drug B 2026-01-15 COMPLETED NA      COMPLETED NA      Y    
#> 3 GGC-001-92586 Drug A 2026-01-15 COMPLETED NA      COMPLETED NA      Y    
#> 4 GGC-001-70176 Drug B 2026-01-15 COMPLETED NA      COMPLETED NA      Y    
#> 5 GGC-001-89052 Drug A 2026-01-15 COMPLETED NA      COMPLETED NA      Y    
#> 6 GGC-001-97333 Drug B 2026-01-15 COMPLETED NA      COMPLETED NA      Y
```

## The diagram

Reason columns go in as they are, after a helper puts them in sentence
case. The other two losses are expressions that give an indicator.

``` r

sentence_case <- function(x) {
  # missing values must stay missing: they mean the loss didn't happen
  if_else(is.na(x), NA_character_, paste0(substr(x, 1, 1), tolower(substring(x, 2))))
}

study <- adsl |>
  mutate(across(c(DCTREAS, DCSREAS), sentence_case)) |>
  consort_trial(
    arm = ARM,
    id = USUBJID,
    not_received = is.na(TRTSDT),
    discontinued = DCTREAS,
    lost = DCSREAS,
    not_analyzed = FASFL != "Y",
    labels = consort_labels(
      lost = "Discontinued study",
      analyzed = "Included in full analysis set",
      not_analyzed = "Excluded from full analysis set"
    )
  )
```

``` r

study
```

![Flow diagram. Enrollment: Randomized (n = 938). Allocation: Allocated
to Drug A (n = 469); Received allocated intervention (n = 463); Did not
receive allocated intervention (n = 6). Allocated to Drug B (n = 469);
Received allocated intervention (n = 459); Did not receive allocated
intervention (n = 10). Follow-up: Discontinued intervention (n = 23):
Adverse event (n = 9); Disease progression (n = 8); Patient decision (n
= 6); Discontinued study (n = 16): Could not be contacted (n = 9);
Withdrew from follow-up (n = 4); Moved away (n = 3). Discontinued
intervention (n = 19): Adverse event (n = 9); Disease progression (n =
6); Patient decision (n = 4); Discontinued study (n = 17): Could not be
contacted (n = 7); Withdrew from follow-up (n = 6); Moved away (n = 4).
Analysis: Included in full analysis set (n = 457); Excluded from full
analysis set (n = 12). Included in full analysis set (n = 462); Excluded
from full analysis set (n =
7).](adsl_files/figure-html/trial-plot-1.png)

Every subject in this ADSL was randomized, so the diagram starts at
randomization. Screening numbers usually live outside ADSL. If you have
them in the same data frame, with `ARM` missing for subjects who were
not randomized, the screening boxes are drawn too, and `excluded` gives
the reasons for exclusion.

An indicator gives a count without reasons. CONSORT asks for a reason
for every exclusion from the analysis, so if your data records why a
subject is outside the full analysis set, pass that column as
`not_analyzed` in place of the flag.

## Checking against the tables

Because the cohorts behind the diagram are data frames, its numbers can
be checked against an independently programmed disposition table.

``` r

summary(study)
#> # A tibble: 16 × 3
#>    cohort              count label                                 
#>    <chr>               <int> <chr>                                 
#>  1 .full                 938 Assessed for eligibility              
#>  2 randomized            938 Randomized                            
#>  3 allocated.drug_a      469 Allocated to Drug A                   
#>  4 received.drug_a       463 Received allocated intervention       
#>  5 not_received.drug_a     6 Did not receive allocated intervention
#>  6 discontinued.drug_a    23 Discontinued intervention             
#>  7 lost.drug_a            16 Discontinued study                    
#>  8 analyzed.drug_a       457 Included in full analysis set         
#>  9 not_analyzed.drug_a    12 Excluded from full analysis set       
#> 10 allocated.drug_b      469 Allocated to Drug B                   
#> 11 received.drug_b       459 Received allocated intervention       
#> 12 not_received.drug_b    10 Did not receive allocated intervention
#> 13 discontinued.drug_b    19 Discontinued intervention             
#> 14 lost.drug_b            17 Discontinued study                    
#> 15 analyzed.drug_b       462 Included in full analysis set         
#> 16 not_analyzed.drug_b     7 Excluded from full analysis set
```
