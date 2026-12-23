#' Describe a CONSORT diagram in words
#'
#' Builds a text alternative for a diagram from the same labels and counts
#' that are drawn, so the description can't drift from the figure. Boxes are
#' read row by row and left to right, under the stage label that covers
#' them.
#'
#' [ggplot2::ggplot()] sets this text as the plot's alt text for `ggconsort`
#' objects, where [ggplot2::get_alt_text()] and Shiny find it. In Quarto or
#' R Markdown, pass it to the chunk yourself with
#' `fig-alt: !expr consort_alt_text(x)`.
#'
#' @param x A `ggconsort` object.
#'
#' @return A single string.
#'
#' @examples
#' consort <- trial_data |>
#'   cohort_start("Assessed for eligibility", id = id) |>
#'   cohort_define(
#'     randomized = .full |> dplyr::filter(!is.na(treatment)),
#'     excluded = dplyr::anti_join(.full, randomized, by = "id")
#'   ) |>
#'   cohort_label(randomized = "Randomized", excluded = "Excluded") |>
#'   consort_box_add(".full", row = 1) |>
#'   consort_box_add("excluded", row = 2, col = "side") |>
#'   consort_box_add("randomized", row = 3) |>
#'   consort_arrow_add(start = ".full", end = "randomized") |>
#'   consort_arrow_add(start = ".full", end = "excluded") |>
#'   consort_stage_add("Enrollment", row = c(1, 3))
#'
#' consort_alt_text(consort)
#' @export
consort_alt_text <- function(x) {
  spec <- consort_spec(x)
  boxes <- spec$boxes
  grid_mode <- identical(spec$mode, "grid")
  if (grid_mode) {
    boxes <- boxes[order(boxes$row, column_key(boxes$col, boxes$attach)), ]
  } else {
    boxes <- boxes[order(-boxes$y, boxes$x), ]
  }

  sentences <- vapply(boxes$label, label_sentence, character(1))

  # a margin stage label introduces the first box of the rows it covers
  stages <- spec$stages[is.infinite(spec$stages$col), , drop = FALSE]
  stages <- stages[order(stages$row), , drop = FALSE]
  for (i in seq_len(nrow(stages))) {
    covered <- which(
      boxes$row >= stages$row[[i]] & boxes$row <= stages$row2[[i]]
    )
    if (length(covered)) {
      first <- covered[[1]]
      stage <- gsub("\\s+", " ", stages$label[[i]])
      sentences[[first]] <- paste0(stage, ": ", sentences[[first]])
    }
  }

  paste(c("Flow diagram.", sentences), collapse = " ")
}

# one box as a sentence: lines are separated by semicolons, and a line
# followed by bullets introduces them with a colon
label_sentence <- function(label) {
  lines <- label_lines(label)
  text <- label_plain_text(label)
  keep <- nzchar(text)
  lines <- lines[keep]
  text <- text[keep]
  if (!length(text)) {
    return("")
  }

  bullet <- vapply(lines, function(ln) ln$bullet, logical(1))
  n <- length(text)
  separator <- rep("; ", n)
  separator[!bullet & c(bullet[-1], FALSE)] <- ": "
  separator[[n]] <- "."
  paste0(text, separator, collapse = "")
}
