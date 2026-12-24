# Box labels are laid out by ggconsort itself rather than by a rich-text
# package: a label is a few lines of text, and placing them directly gives
# word wrapping and hanging indents for bullets on any graphics device.
#
# The markup is deliberately small. Lines are separated by "\n" or <br>, a
# line starting with a bullet character or "- " is a bullet, two leading
# spaces indent a line one level, and **text** is bold.

# A bullet is drawn as a filled circle and not as the bullet character:
# outside Windows, the default encoding of pdf() has no bullet, and the
# device prints a period in its place. These are the width a bullet takes up
# and its diameter, as fractions of the font size, taken from Arial.
bullet_advance <- 0.35
bullet_diameter <- 0.25

label_lines <- function(label) {
  # A newline right next to a <br> is only how the label was typed across
  # lines of code. Any other newline is a line break, and whitespace after a
  # <br> is indentation.
  br <- "<br\\s*/?>"
  label <- gsub(
    paste0("(", br, ")[ \t]*\n[ \t]*"), "\\1", label,
    ignore.case = TRUE, perl = TRUE
  )
  label <- gsub(
    paste0("[ \t]*\n[ \t]*(", br, ")"), "\\1", label,
    ignore.case = TRUE, perl = TRUE
  )
  label <- gsub(paste0("[ \t]*", br), "\n", label, ignore.case = TRUE, perl = TRUE)
  label <- gsub("</?(b|strong)>", "**", label, ignore.case = TRUE)
  other_tags <- "</?(i|em|u|p|span|sup|sub|small|font|div|img)(\\s[^>]*)?/?>"
  if (grepl(other_tags, label, ignore.case = TRUE)) {
    warn_label_html()
    label <- gsub(other_tags, "", label, ignore.case = TRUE)
  }

  lines <- strsplit(label, "\n", fixed = TRUE)[[1]]
  if (!length(lines)) {
    lines <- ""
  }
  lapply(lines, parse_label_line)
}

warn_label_html <- function() {
  cli::cli_warn(
    c(
      "HTML tags in box labels are no longer rendered, apart from
      {.code <br>} and {.code <b>}.",
      i = "The other tags were removed. Labels support line breaks, bullets,
           indentation, and {.code **bold**}."
    ),
    .frequency = "regularly",
    .frequency_id = "ggconsort_label_html"
  )
}

parse_label_line <- function(line) {
  lead <- regmatches(line, regexpr("^[ \t]*", line))
  level <- nchar(gsub("\t", "  ", lead, fixed = TRUE)) %/% 2L
  line <- substring(line, nchar(lead) + 1L)

  marker <- "^(\u2022\\s*|[-*]\\s+)"
  bullet <- grepl(marker, line)
  if (bullet) {
    line <- sub(marker, "", line)
  }

  list(level = level, bullet = bullet, words = label_words(line))
}

# words are the units that wrapping keeps whole; a word is one or more pieces
# because bold can start or stop inside it
label_words <- function(line) {
  words <- strsplit(trimws(line), "[ \t]+")[[1]]
  words <- words[nzchar(words)]

  n_marks <- lengths(regmatches(line, gregexpr("**", line, fixed = TRUE)))
  if (n_marks %% 2L == 1L) {
    # an unpaired ** is text, not markup
    return(lapply(words, function(w) list(text = w, bold = FALSE)))
  }

  bold <- FALSE
  out <- vector("list", length(words))
  for (i in seq_along(words)) {
    # the sentinel keeps a trailing empty piece, which strsplit() would drop
    pieces <- strsplit(paste0(words[[i]], "\u0001"), "**", fixed = TRUE)[[1]]
    pieces[length(pieces)] <- sub("\u0001$", "", pieces[length(pieces)])
    flags <- logical(length(pieces))
    for (j in seq_along(pieces)) {
      if (j > 1L) {
        bold <- !bold
      }
      flags[j] <- bold
    }
    keep <- nzchar(pieces)
    out[[i]] <- list(text = pieces[keep], bold = flags[keep])
  }
  out[vapply(out, function(w) length(w$text) > 0L, logical(1))]
}

label_plain_text <- function(label) {
  lines <- label_lines(label)
  vapply(
    lines,
    function(ln) {
      paste(
        vapply(ln$words, function(w) paste(w$text, collapse = ""), ""),
        collapse = " "
      )
    },
    character(1)
  )
}

# Returns a function measuring strings in inches on the current device.
# Measurements are cached: a diagram repeats the same words many times.
text_measurer <- function(style, scale = 1) {
  cache <- new.env(parent = emptyenv())
  function(text, bold = FALSE) {
    bold <- rep_len(bold, length(text))
    vapply(
      seq_along(text),
      function(i) {
        key <- paste0(if (bold[[i]]) "b" else "p", text[[i]])
        width <- cache[[key]]
        if (is.null(width)) {
          grob <- grid::textGrob(
            text[[i]],
            gp = grid::gpar(
              fontsize = style$label_size * scale,
              fontfamily = style$family,
              fontface = if (bold[[i]]) "bold" else "plain"
            )
          )
          width <- grid::convertWidth(
            grid::grobWidth(grob), "inches", valueOnly = TRUE
          )
          cache[[key]] <- width
        }
        width
      },
      numeric(1)
    )
  }
}

# Lays out parsed lines within `max_width` (inches). Returns the runs of
# text to draw, each with the visual line it sits on and its offset from the
# left of the text block, the centers of the bullets in the same terms, and
# the block's width and number of lines.
layout_text <- function(lines, em, max_width, measure) {
  space <- measure("a a") - measure("aa")
  bullet_width <- bullet_advance * em + space

  runs <- list()
  bullets <- list()
  line_no <- 0L
  width <- 0

  for (ln in lines) {
    indent <- ln$level * em
    text_x <- indent + if (ln$bullet) bullet_width else 0
    # however narrow the box, leave room for a few characters per line
    available <- max(max_width - text_x, 4 * em)

    word_widths <- vapply(
      ln$words,
      function(w) sum(measure(w$text, w$bold)),
      numeric(1)
    )
    breaks <- wrap_words(word_widths, space, available)

    for (k in seq_len(max(breaks, 1L))) {
      line_no <- line_no + 1L
      if (k == 1L && ln$bullet) {
        bullets[[length(bullets) + 1L]] <- list(
          line = line_no, x = indent + bullet_advance * em / 2
        )
      }
      placed <- place_runs(
        ln$words[breaks == k], text_x, space, measure
      )
      for (run in placed$runs) {
        run$line <- line_no
        runs[[length(runs) + 1L]] <- run
      }
      width <- max(width, placed$right)
    }
  }

  list(
    runs = data.frame(
      line = vapply(runs, function(r) r$line, integer(1)),
      x = vapply(runs, function(r) r$x, numeric(1)),
      text = vapply(runs, function(r) r$text, character(1)),
      bold = vapply(runs, function(r) r$bold, logical(1))
    ),
    bullets = data.frame(
      line = vapply(bullets, function(b) b$line, integer(1)),
      x = vapply(bullets, function(b) b$x, numeric(1))
    ),
    n_lines = line_no,
    width = width,
    # a single plain line is centered in its box; anything else reads better
    # flush left
    single = length(lines) == 1L && line_no == 1L && !lines[[1]]$bullet
  )
}

# greedy line breaking: the visual line (1, 2, ...) each word falls on
wrap_words <- function(widths, space, available) {
  breaks <- integer(length(widths))
  line <- 1L
  used <- 0
  for (i in seq_along(widths)) {
    needed <- widths[[i]] + if (used > 0) space else 0
    if (used > 0 && used + needed > available) {
      line <- line + 1L
      used <- widths[[i]]
    } else {
      used <- used + needed
    }
    breaks[[i]] <- line
  }
  breaks
}

# joins the words of one visual line into runs of a single font face, so
# each run is drawn (and kerned) as one string
place_runs <- function(words, x, space, measure) {
  runs <- list()
  current <- NULL
  start <- x

  for (i in seq_along(words)) {
    word <- words[[i]]
    for (j in seq_along(word$text)) {
      new_word <- j == 1L && i > 1L
      if (!is.null(current) && identical(word$bold[[j]], current$bold)) {
        current$text <- paste0(
          current$text, if (new_word) " " else "", word$text[[j]]
        )
      } else {
        if (!is.null(current)) {
          runs[[length(runs) + 1L]] <- c(list(x = start), current)
          start <- start + measure(current$text, current$bold) +
            if (new_word) space else 0
        }
        current <- list(text = word$text[[j]], bold = word$bold[[j]])
      }
    }
  }

  right <- x
  if (!is.null(current)) {
    runs[[length(runs) + 1L]] <- c(list(x = start), current)
    right <- start + measure(current$text, current$bold)
  }
  list(runs = runs, right = right)
}
