# Decision log

Non-obvious choices, with the reasoning, newest first. Each entry says what
was decided and why, and what was given up where there was a cost.

## 2026-12-23: the 0.5.0 update

These were made together, in a review of the package against CONSORT 2025.

### Follow CONSORT 2025, not 2010

The CONSORT 2025 statement (Hopewell et al., BMJ 2025;389:e081123) says it
supersedes CONSORT 2010, "which should no longer be used". Its flow diagram
reports, per group, receipt of the allocated intervention, discontinuation,
loss to follow-up for the primary outcome, and the number analyzed for the
primary outcome, with reasons (items 22a and 22b; Table 7 of the
explanation and elaboration paper).

The explanation paper also says no format is prescribed for the diagram.
The content is specified and the look is not, which is why the default
style can depart from the official template.

Sources read on 2026-12-23: the statement in its PLOS Medicine
co-publication (PMC11996237) and the BMJ explanation paper (PMC11995452) on
PubMed Central, the extensions list on consort-spirit.org, ICH E3 section
10.1, and ICH E9(R1) section A.1. Only the extension for children has been
re-based on CONSORT 2025. The design extensions (cluster, crossover,
multi-arm, and others) are still based on 2010, so no design-specific
templates were built.

### American spelling in examples

The official template uses British spellings ("Randomised", "Analysed",
"Enrolment"). The package examples use American ones, for consistency with
the rest of the documentation. The CONSORT article notes the template's
spellings, and `consort_labels(spelling = "UK")` provides them.

### Count participants by id

`cohort_start(id = )` makes every count a number of distinct ids. Without
it counts are rows, as before, because the package cannot tell which column
identifies a participant. Requiring `id` would have broken every existing
script, so it is optional and recommended.

### Redefining a cohort is an error

`cohort_define()` used to overwrite a cohort of the same name. The count in
the diagram would change with nothing in the diagram code to show it, so
this is now an error. The cost is that an interactive pipeline can't be
re-run on the same object with a changed definition; start again from
`cohort_start()`.

### Reasons come from a column

`cohort_count_bullets(.by = )` tabulates a reason column inside a cohort.
The alternative, one cohort per reason, needed about twenty extra cohort
definitions for a two-arm CONSORT 2025 diagram. Bullets counted this way
add up to their header by construction, and missing reasons get their own
bullet so the sum still holds.

### Replace gridtext with a built-in text layout

Labels were rendered by `gridtext::richtext_grob()`. It could not wrap text
or hang-indent bullets, which is what a box of reasons needs, and it
brought in ten packages. Dropping it, ggtext (used only by a legacy layer),
and purrr (used once) takes the package from 44 recursive dependencies to
25, counted against CRAN on 2026-12-23.

marquee was considered. Its documentation says it is built on the glyph
rendering added in R 4.3.0, and that on a device without it the text falls
back to polygons and rasters, which is slower and looks worse. It also adds
compiled dependencies. A label here is a few lines of plain text, which
grid can place directly.

Given up: arbitrary HTML and Markdown in labels. Line breaks, bullets,
indentation, and bold remain. Footnote markers have to be typed as Unicode
superscripts or symbols.

### Bullets are drawn as circles

A bullet used to be the bullet character, U+2022. R's `pdf()` device can
only draw the characters in its encoding, and outside Windows none of its
default encodings has a bullet, so a saved PDF showed a period for each one,
with a warning. PNG and SVG devices drew the character, which is how the
README figures and the visual tests missed it. 0.4.1 did the same.

A bullet is now a filled circle that the layout places at the middle of the
capitals. It is a quarter of the font size across, about the size of the
bullet in Arial. Setting the encoding in `consort_save()` was the smaller
change, but `ggsave()` and knitr open the device themselves and would still
have drawn periods. A test now draws a bulleted diagram on `pdf()` and
fails on any warning.

Given up: the bullet is no longer text, so text copied out of a PDF or SVG
has the reasons without bullet characters. The deprecated
`geom_consort_box()` layer is not changed. It passes the label to ggtext,
bullet character included, and still shows a period on `pdf()`.

Still decided by the device: every character a user types in a label.
`pdf()` replaces the ones outside its encoding and warns (the
greater-than-or-equal sign becomes ">="), and it draws a hyphen as the wider
minus sign, which its help page documents. On macOS, `quartz(type = "pdf")`
drew both as typed when it was tried. The help for `cairo_pdf()` says
that device can include a much wider range of characters.

### Natural size, fixed gaps, scale to fit

The old engine stretched a diagram to fill the device, so the figure size
had to be found by trial and error and the result looked sparse on a wide
device. Gaps are now fixed, which gives each diagram one natural size that
`consort_size()` can report. A device smaller than that scales the whole
diagram down. The alternative, clipping, cuts off part of the diagram.

### Side boxes hang off the main column

`col = "side"` used to mean column 1, the same column as the right-hand
arm, so an exclusion box was centered over that arm and a wide one pushed
the arms apart. It now attaches the box to the main column: left-aligned, a
fixed gap from the flow. Existing diagrams change appearance.

### Two styles, the new one as default

The maintainer's sense that the figures looked dated traced back to the
official template itself (blue rounded badges, heavy black rules). The
default is now a plainer style, and
`style = "classic"` keeps the template look for people who want the
diagram to match it. Styles are not named after journals because no
journal's house style was checked.

### Deprecate x/y layouts and the legacy layers

The row/column layout needs no coordinates, and only it has a natural
size. The coordinate layout and the three legacy layers warn but still
work. The package is not on CRAN, so they can be removed in a later release
without a long cycle.

Given up, once the coordinate layout is removed: an arrow or line that
starts or ends at a free point and not at a box.

### cli for errors, lifecycle for deprecations

Both were already installed as dependencies of dplyr and ggplot2, so they
add nothing to the dependency count.

### One call for a trial, steps for other flows

A two-arm CONSORT 2025 diagram took about 130 lines with the cohort and
layout verbs. `consort_trial()` builds it from one call whose arguments are
the slots of the template: `excluded`, `arm`, `not_received`,
`discontinued`, `lost`, `not_analyzed`. A general grammar of flow verbs was
considered and set aside. The template covers the parallel-group design
that the statement itself focuses on, the existing verbs cover other
designs, and a grammar would have needed four or five new verbs with hidden
state.

`cohort_exclude()` is the one new verb that defines cohorts, because
sequential exclusion with reasons is what an attrition diagram is made of.
`consort_flow()` draws a chain of those steps.

### How a loss is described

Each loss is a reason column (missing means it did not happen), an
indicator, or `condition ~ "reason"` formulas tried in order. Formulas
follow `dplyr::case_when()` because users know it and because "first match
wins" makes the reasons add up to the total.

A condition that is `NA` is an error. `dplyr::filter()` drops such rows,
which is how a diagram ends up with boxes that don't sum. The exception is a
screening condition for a participant who was randomized: they are not a
candidate for exclusion, so a missing value there is ignored.

### Names of the cohorts that are made

`cohort_exclude(x = "Label", ...)` makes `x` and `not_x`. `consort_trial()`
makes `randomized`, `not_randomized`, and per arm `allocated.<arm>`,
`received.<arm>`, and so on, with the arm in lower snake case. The dot
follows the naming of grouped cohorts in `cohort_define()`.

### Every arm lists the same reasons

In `consort_trial()` each arm lists the same reasons in one order, with a
count of zero where it applies: every reason that occurs in any arm for a
reason column, and every reason written for formulas. Arms are read side by
side, and boxes whose lines don't correspond are hard to compare. Side boxes
drawn by `consort_flow()` list only the reasons that occur.

### Checks are explicit for hand-built cohorts

Cohorts from `cohort_exclude()` and `consort_trial()` add up by
construction. Cohorts from `cohort_define()` are arbitrary dplyr code, so
the package can't know which of them are meant to add up.
`cohort_check(whole, part, ...)` lets the user say so.

### Left out

Percentages in labels were left out. In a hand-built label, `.label_fn` can
add them.
