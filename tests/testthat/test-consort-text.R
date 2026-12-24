line_text <- function(lines) {
  vapply(
    lines,
    function(ln) {
      paste(vapply(ln$words, function(w) paste(w$text, collapse = ""), ""), collapse = " ")
    },
    character(1)
  )
}

test_that("labels break at <br> or at newlines", {
  expect_equal(line_text(label_lines("One<br>Two<br/>Three")), c("One", "Two", "Three"))
  expect_equal(line_text(label_lines("One\nTwo")), c("One", "Two"))
  expect_equal(line_text(label_lines("")), "")
})

test_that("with <br>, newlines are only how the label was typed", {
  label <- "Records identified from:<br>
      Databases (n = 412)<br>
      Registers (n = 88)"

  lines <- label_lines(label)
  expect_equal(
    line_text(lines),
    c("Records identified from:", "Databases (n = 412)", "Registers (n = 88)")
  )
  expect_equal(vapply(lines, function(ln) ln$level, 0L), c(0L, 0L, 0L))
})

test_that("a newline away from a <br> is still a line break", {
  # cohort_count_bullets() joins its lines with <br>
  label <- paste("Assessed (n = 10)", "Excluded (n = 3)<br>\u2022 Declined (n = 3)", sep = "\n")

  expect_equal(
    line_text(label_lines(label)),
    c("Assessed (n = 10)", "Excluded (n = 3)", "Declined (n = 3)")
  )
  expect_equal(line_text(label_lines("One\n<br>Two")), c("One", "Two"))
})

test_that("spaces after a <br> indent the next line", {
  lines <- label_lines("Top<br>  - nested<br>    - deeper<br> flush")

  expect_equal(vapply(lines, function(ln) ln$level, 0L), c(0L, 1L, 2L, 0L))
  expect_equal(line_text(lines), c("Top", "nested", "deeper", "flush"))
})

test_that("bullets and indentation are read from the start of a line", {
  lines <- label_lines("Header\n\u2022 One\n- Two\n  - Nested\n    deeper")

  expect_equal(vapply(lines, function(ln) ln$bullet, NA), c(FALSE, TRUE, TRUE, TRUE, FALSE))
  expect_equal(vapply(lines, function(ln) ln$level, 0L), c(0L, 0L, 0L, 1L, 2L))
  expect_equal(line_text(lines), c("Header", "One", "Two", "Nested", "deeper"))
})

test_that("** marks bold text, also inside a word", {
  words <- label_lines("**Bold start** plain **n**=5")[[1]]$words

  expect_equal(words[[1]], list(text = "Bold", bold = TRUE))
  expect_equal(words[[2]], list(text = "start", bold = TRUE))
  expect_equal(words[[3]], list(text = "plain", bold = FALSE))
  expect_equal(words[[4]], list(text = c("n", "=5"), bold = c(TRUE, FALSE)))

  # an unpaired ** is left as text
  odd <- label_lines("5 ** 2")[[1]]$words
  expect_equal(vapply(odd, function(w) w$text, ""), c("5", "**", "2"))
  expect_false(any(vapply(odd, function(w) w$bold, NA)))
})

test_that("<b> is bold, and other HTML is removed with a warning", {
  bold <- label_lines("<b>Excluded</b> (n = 3)")[[1]]$words
  expect_equal(bold[[1]], list(text = "Excluded", bold = TRUE))

  rlang::reset_warning_verbosity("ggconsort_label_html")
  expect_snapshot(lines <- label_lines("Excluded<sup>a</sup> <i>(n = 3)</i>"))
  expect_equal(line_text(lines), "Excludeda (n = 3)")

  # a comparison is not a tag
  expect_no_warning(plain <- label_lines("Age < 18 or > 65"))
  expect_equal(line_text(plain), "Age < 18 or > 65")
})

test_that("label_plain_text() drops the markup", {
  expect_equal(
    label_plain_text("**Excluded** (n = 3)<br>\u2022 Declined (n = 3)"),
    c("Excluded (n = 3)", "Declined (n = 3)")
  )
})

test_that("wrap_words() breaks greedily and never mid-word", {
  # words of 0.6 and 0.4 in with a 0.1 in space
  expect_equal(wrap_words(c(0.6, 0.4), 0.1, 1.1), c(1L, 1L))
  expect_equal(wrap_words(c(0.6, 0.4), 0.1, 1.0), c(1L, 2L))
  # a word wider than the line still gets a line of its own
  expect_equal(wrap_words(c(2, 0.4, 0.4), 0.1, 1), c(1L, 2L, 2L))
  expect_equal(wrap_words(numeric(), 0.1, 1), integer())
})

test_that("layout_text() measures a block of lines", {
  block <- layout_text(
    label_lines("Header line\n\u2022 Item one"), 0.1, Inf, fake_measure
  )

  expect_equal(block$n_lines, 2L)
  expect_false(block$single)
  # "Header line" is 11 characters wide
  expect_equal(block$width, 1.1)
  # a bullet takes up 0.35 em, and its text starts one space after that
  expect_equal(block$runs$text, c("Header line", "Item one"))
  expect_equal(block$runs$x, c(0, 0.135))
  expect_equal(block$runs$line, c(1L, 2L))
  # the bullet itself is not text: it is placed by its center
  expect_equal(block$bullets, data.frame(line = 2L, x = 0.0175))
})

test_that("wrapped bullet text hangs under the text, not the bullet", {
  block <- layout_text(
    label_lines("\u2022 Item one two"), 0.1, 1, fake_measure
  )

  expect_equal(block$n_lines, 2L)
  expect_equal(block$runs$text, c("Item one", "two"))
  expect_equal(block$runs$x, c(0.135, 0.135))
  expect_equal(block$bullets$line, 1L)
  expect_equal(block$width, 0.935)
})

test_that("each indent level moves a line one em to the right", {
  block <- layout_text(label_lines("Top\n  Nested"), 0.1, Inf, fake_measure)

  expect_equal(block$runs$x, c(0, 0.1))
  expect_equal(nrow(block$bullets), 0L)

  nested <- layout_text(label_lines("- One\n  - Two"), 0.1, Inf, fake_measure)
  expect_equal(nested$bullets$x, c(0.0175, 0.1175))
  expect_equal(nested$runs$x, c(0.135, 0.235))
})

test_that("a change of font face starts a new run where the last one ends", {
  block <- layout_text(label_lines("**Bold** then plain"), 0.1, Inf, fake_measure)

  expect_equal(block$runs$text, c("Bold", "then plain"))
  expect_equal(block$runs$bold, c(TRUE, FALSE))
  # "Bold" is 0.4 in wide and a space follows it
  expect_equal(block$runs$x, c(0, 0.5))
  expect_equal(block$width, 1.5)
})

test_that("only a lone plain line counts as single", {
  expect_true(layout_text(label_lines("One line"), 0.1, Inf, fake_measure)$single)
  expect_false(layout_text(label_lines("One line that wraps"), 0.1, 1, fake_measure)$single)
  expect_false(layout_text(label_lines("\u2022 Bullet"), 0.1, Inf, fake_measure)$single)
})

test_that("text is measured on the open device and bold is wider", {
  widths <- with_measuring_device({
    measure <- text_measurer(consort_style())
    c(measure("Randomized"), measure("Randomized", bold = TRUE), measure(""))
  })

  expect_gt(widths[[1]], 0.3)
  expect_gt(widths[[2]], widths[[1]])
  expect_equal(widths[[3]], 0)
})
