# Decision log

Non-obvious choices, with the reasoning, newest first. Each entry says what
was decided, why, and what was given up.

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

Sources read on 2026-12-23: the statement and explanation paper on PubMed
Central (PMC11996237, PMC11995452), the extensions list on
consort-spirit.org, and ICH E3 section 10.1 and ICH E9(R1) section A.1 in
the local clinical standards mirror. Only the extension for children has
been re-based on CONSORT 2025. The design extensions (cluster, crossover,
multi-arm, and others) are still based on 2010, so no design-specific
templates were built.

### American spelling in examples

The official template uses British spellings ("Randomised", "Analysed",
"Enrolment"). The package examples use American ones, for consistency with
the rest of the documentation. The CONSORT article says so.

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
brought in ten packages (with ggtext, used only by a legacy layer, and
purrr, used once: 44 recursive dependencies down to 25).

marquee was considered. It needs a device that can draw glyphs, which rules
out the default PNG device on macOS and Windows, and so the default knitr
setup of many users.

Given up: arbitrary HTML and Markdown in labels. Line breaks, bullets,
indentation, and bold remain. Footnote markers have to be typed as Unicode
superscripts or symbols.

### Natural size, fixed gaps, scale to fit

The old engine stretched a diagram to fill the device, so the figure size
had to be found by trial and error and the result looked sparse on a wide
device. Gaps are now fixed, which gives each diagram one natural size that
`consort_size()` can report. A device smaller than that scales the whole
diagram down. The alternative, clipping, is never what the user wants.

### Side boxes hang off the main column

`col = "side"` used to mean column 1, the same column as the right-hand
arm, so an exclusion box was centered over that arm and a wide one pushed
the arms apart. It now attaches the box to the main column: left-aligned, a
fixed gap from the flow. Existing diagrams change appearance.

### Two styles, the new one as default

"Looks dated" traced back to the official template itself (blue rounded
badges, heavy black rules). The default is now a plainer style, and
`style = "classic"` keeps the template look for people who want the
diagram to match it. Styles are not named after journals because no
journal's house style was checked.

### Deprecate x/y layouts and the legacy layers

The row/column layout does everything the coordinate layout did without
coordinates, and only it has a natural size. The coordinate layout and the
three legacy layers warn but still work. The package is not on CRAN, so
they can be removed in a later release without a long cycle.

### cli for errors, lifecycle for deprecations

Both were already installed as dependencies of dplyr and ggplot2, so they
add nothing to the dependency count.
