# The layout engine. Everything is computed in inches from the top-left
# corner of the diagram, at the diagram's natural size: text is measured on
# the open device, boxes are sized to their text, and rows and columns are
# spaced by fixed gaps. The caller decides where the finished diagram sits
# in the panel and whether it has to be scaled down to fit.

consort_layout_grid <- function(spec, style, scale = 1) {
  em <- style$label_size * scale / 72
  line_height <- em * style$label_height
  pad <- style$box_padding * em
  row_gap <- style$row_gap * em
  col_gap <- style$col_gap * em
  measure <- text_measurer(style, scale)

  # ---- measure ------------------------------------------------------------
  boxes <- spec$boxes
  text <- lapply(
    boxes$label,
    function(label) {
      layout_text(label_lines(label), em, style$box_width * em, measure)
    }
  )
  boxes$w <- vapply(text, function(t) t$width, numeric(1)) + 2 * pad
  boxes$h <- vapply(text, function(t) t$n_lines, numeric(1)) * line_height +
    2 * pad
  boxes$key <- column_key(boxes$col, boxes$attach)

  stages <- measure_stages(spec$stages, style, scale, measure)
  in_grid <- !stages$margin & !stages$col_span

  if (isTRUE(style$equal_columns)) {
    boxes$w <- equalize_widths(boxes)
    margin_badge <- stages$margin & stages$badge
    if (any(margin_badge)) {
      stages$w[margin_badge] <- max(stages$w[margin_badge])
    }
  }
  # arms side by side read as a set when they are the same height
  for (r in unique(boxes$row)) {
    siblings <- boxes$row == r & boxes$attach == "center"
    if (sum(siblings) > 1) {
      boxes$h[siblings] <- max(boxes$h[siblings])
    }
  }

  # ---- rows ---------------------------------------------------------------
  rows <- sort(unique(c(boxes$row, stages$row, stages$row2)))
  row_height <- vapply(
    rows,
    function(r) {
      max(
        0,
        boxes$h[boxes$row == r],
        stages$h[stages$row == r & !stages$row_span]
      )
    },
    numeric(1)
  )
  margin <- outer_margin(style, scale)
  row_top <- margin + cumsum(c(0, utils::head(row_height + row_gap, -1)))
  row_mid <- row_top + row_height / 2
  at_row <- function(r) match(r, rows)

  # ---- columns ------------------------------------------------------------
  elements <- rbind(
    boxes[c("row", "key", "attach", "w")],
    data.frame(
      row = stages$row[in_grid], key = stages$col[in_grid],
      attach = rep("center", sum(in_grid)), w = stages$w[in_grid]
    )
  )
  keys <- sort(unique(elements$key))
  corridors <- edge_corridors(spec$edges, boxes, keys, rows)
  line_x <- solve_columns(elements, keys, rows, corridors, col_gap)
  at_key <- function(k) match(k, keys)

  boxes$left <- line_x[at_key(boxes$key)] + attach_offset(boxes$attach, boxes$w)
  boxes$top <- row_mid[at_row(boxes$row)] - boxes$h / 2

  stages$left <- rep(NA_real_, nrow(stages))
  stages$top <- rep(NA_real_, nrow(stages))
  stages$left[in_grid] <- line_x[at_key(stages$col[in_grid])] -
    stages$w[in_grid] / 2

  # column-spanning stages (a header bar) stretch over the columns they span
  for (i in which(stages$col_span)) {
    spanned <- boxes[boxes$key >= stages$col[i] & boxes$key <= stages$col2[i], ]
    if (nrow(spanned)) {
      left <- min(spanned$left)
      right <- max(spanned$left + spanned$w)
      stages$w[i] <- max(stages$w[i], right - left)
      stages$left[i] <- (left + right) / 2 - stages$w[i] / 2
    } else {
      stages$left[i] <- -stages$w[i] / 2
    }
  }

  # margin stages sit left of everything else
  body_left <- min(boxes$left, stages$left, na.rm = TRUE)
  if (any(stages$margin)) {
    margin_w <- max(stages$w[stages$margin])
    margin_right <- body_left - style$stage_gap * em
    centered <- stages$margin & (stages$badge | stages$angle != 0)
    flush <- stages$margin & !centered
    stages$left[centered] <- margin_right - margin_w / 2 - stages$w[centered] / 2
    stages$left[flush] <- margin_right - margin_w
  }

  shift <- margin - min(boxes$left, stages$left, na.rm = TRUE)
  boxes$left <- boxes$left + shift
  stages$left <- stages$left + shift

  # vertical placement of stages: centered on the row or the rows spanned
  span_top <- row_top[at_row(stages$row)]
  span_bottom <- row_top[at_row(stages$row2)] + row_height[at_row(stages$row2)]
  stretch <- stages$row_span & stages$badge & stages$angle != 0
  stages$h[stretch] <- pmax(stages$h[stretch], (span_bottom - span_top)[stretch])
  stages$top <- (span_top + span_bottom) / 2 - stages$h / 2

  width <- max(boxes$left + boxes$w, stages$left + stages$w) + margin
  height <- max(row_top + row_height) + margin

  list(
    width = width,
    height = height,
    scale = scale,
    em = em,
    line_height = line_height,
    pad = pad,
    boxes = boxes,
    text = text,
    stages = stages,
    paths = route_edges(spec$edges, boxes, row_gap)
  )
}

column_key <- function(col, attach) {
  col + 0.25 * (attach == "right") - 0.25 * (attach == "left")
}

# where a box's left edge sits relative to its column line
attach_offset <- function(attach, w) {
  ifelse(attach == "center", -w / 2, ifelse(attach == "right", 0, -w))
}

outer_margin <- function(style, scale) {
  # half a border width plus a little air, so that a border at the edge of
  # the diagram is never clipped by the edge of the device
  (style$linewidth * ggplot2::.pt * scale / 2 + 3) / 72
}

equalize_widths <- function(boxes) {
  w <- stats::ave(boxes$w, boxes$key, FUN = max)
  # mirrored columns (arms either side of the spine) share a width too
  for (k in unique(boxes$key[boxes$key > 0])) {
    pair <- boxes$key %in% c(k, -k)
    if (any(boxes$key == -k)) {
      w[pair] <- max(w[pair])
    }
  }
  w
}

measure_stages <- function(stages, style, scale, measure) {
  em <- style$label_size * scale / 72
  line_height <- em * style$label_height

  stages$margin <- is.infinite(stages$col)
  stages$col_span <- !stages$margin & stages$col2 > stages$col
  stages$row_span <- stages$row2 > stages$row
  stages$badge <- !is.na(stages$fill) | identical(style$stage, "badge")
  stages$fill <- ifelse(is.na(stages$fill), style$stage_fill, stages$fill)

  n <- nrow(stages)
  stages$w <- numeric(n)
  stages$h <- numeric(n)
  for (i in seq_len(n)) {
    lines <- strsplit(stages$label[[i]], "\n", fixed = TRUE)[[1]]
    text_w <- max(measure(lines, bold = identical(style$stage_face, "bold")))
    text_h <- length(lines) * line_height
    pad <- if (stages$badge[[i]]) style$box_padding * em else 0
    angle <- stages$angle[[i]] * pi / 180
    stages$w[[i]] <- abs(cos(angle)) * text_w + abs(sin(angle)) * text_h +
      2 * pad
    stages$h[[i]] <- abs(sin(angle)) * text_w + abs(cos(angle)) * text_h +
      2 * pad
  }
  stages
}

# Rows in which a column's line carries a vertical arrow. Boxes in other
# columns have to keep clear of the line in those rows.
edge_corridors <- function(edges, boxes, keys, rows) {
  corridor <- matrix(FALSE, length(keys), length(rows))
  between <- function(a, b) rows > min(a, b) & rows < max(a, b)

  for (i in seq_len(nrow(edges))) {
    start <- boxes[match(edges$start[[i]], boxes$name), ]
    end <- boxes[match(edges$end[[i]], boxes$name), ]
    if (start$attach != "center") {
      next
    }
    spanned <- between(start$row, end$row)
    turns <- is.na(edges$tee[[i]]) && start$key != end$key &&
      start$row != end$row
    if (turns) {
      # an elbow runs down the start column as far as the end box's row
      spanned <- spanned | rows == end$row
    }
    k <- match(start$key, keys)
    corridor[k, ] <- corridor[k, ] | spanned
  }
  corridor
}

# Positions the column lines. Two columns are pushed apart only as far as
# their boxes (or a box and an arrow) need in the rows they share, working
# outward from the main column so the diagram stays symmetric about it.
solve_columns <- function(elements, keys, rows, corridors, gap) {
  n <- length(keys)
  x <- numeric(n)
  if (n < 2) {
    return(x)
  }

  lo <- hi <- matrix(NA_real_, n, length(rows))
  offset <- attach_offset(elements$attach, elements$w)
  for (i in seq_len(nrow(elements))) {
    k <- match(elements$key[[i]], keys)
    r <- match(elements$row[[i]], rows)
    lo[k, r] <- min(lo[k, r], offset[[i]], na.rm = TRUE)
    hi[k, r] <- max(hi[k, r], offset[[i]] + elements$w[[i]], na.rm = TRUE)
  }
  attach <- elements$attach[match(keys, elements$key)]

  need <- matrix(NA_real_, n, n)
  for (i in seq_len(n - 1)) {
    for (j in (i + 1):n) {
      box_i <- !is.na(hi[i, ])
      box_j <- !is.na(lo[j, ])
      shared <- (box_i | corridors[i, ]) & (box_j | corridors[j, ]) &
        (box_i | box_j)
      if (any(shared)) {
        right_of_i <- ifelse(box_i[shared], hi[i, shared], 0)
        left_of_j <- ifelse(box_j[shared], lo[j, shared], 0)
        need[i, j] <- max(right_of_i - left_of_j) + gap
      }
    }
  }
  # a side column always clears the line it hangs off, and neighboring grid
  # columns never share a line
  for (i in seq_len(n - 1)) {
    for (j in (i + 1):n) {
      hangs <- (attach[[j]] == "right" && keys[[j]] - keys[[i]] == 0.25) ||
        (attach[[i]] == "left" && keys[[j]] - keys[[i]] == 0.25)
      centered <- which(attach == "center")
      neighbors <- attach[[i]] == "center" && attach[[j]] == "center" &&
        match(j, centered) - match(i, centered) == 1
      if (hangs || neighbors) {
        need[i, j] <- max(need[i, j], gap, na.rm = TRUE)
      }
    }
  }

  mirror <- function(i, j) {
    keys[[i]] == -keys[[j]] &&
      ((attach[[i]] == "center" && attach[[j]] == "center") ||
        (attach[[i]] == "left" && attach[[j]] == "right"))
  }

  for (pass in seq_len(200)) {
    moved <- FALSE
    for (i in seq_len(n - 1)) {
      for (j in (i + 1):n) {
        if (is.na(need[i, j])) {
          next
        }
        short <- need[i, j] - (x[[j]] - x[[i]])
        if (short <= 1e-9) {
          next
        }
        if (keys[[i]] >= 0) {
          x[[j]] <- x[[j]] + short
        } else if (keys[[j]] <= 0) {
          x[[i]] <- x[[i]] - short
        } else if (mirror(i, j)) {
          # a mirrored pair moves out together, no further than it has to
          reach <- max(-x[[i]], x[[j]], need[i, j] / 2)
          x[[i]] <- -reach
          x[[j]] <- reach
        } else {
          x[[i]] <- x[[i]] - short / 2
          x[[j]] <- x[[j]] + short / 2
        }
        moved <- TRUE
      }
    }
    for (i in which(keys < 0)) {
      for (j in which(keys > 0)) {
        if (mirror(i, j) && abs(x[[i]] + x[[j]]) > 1e-9) {
          reach <- max(-x[[i]], x[[j]])
          x[[i]] <- -reach
          x[[j]] <- reach
          moved <- TRUE
        }
      }
    }
    if (!moved) {
      break
    }
  }
  x
}

box_rect <- function(box) {
  list(
    left = box$left, right = box$left + box$w,
    top = box$top, bottom = box$top + box$h,
    cx = box$left + box$w / 2, cy = box$top + box$h / 2
  )
}

side_point <- function(rect, side) {
  switch(
    side,
    top = c(rect$cx, rect$top),
    bottom = c(rect$cx, rect$bottom),
    left = c(rect$left, rect$cy),
    right = c(rect$right, rect$cy)
  )
}

# Each edge becomes a path of points. Boxes in one column connect
# vertically, boxes in one row horizontally, and anything else by an elbow
# that leaves the start box vertically and enters the end box from the side.
# A T-split drops from the start box to a crossbar just above its end boxes,
# and a merge is its mirror image.
route_edges <- function(edges, boxes, row_gap) {
  paths <- list()
  add <- function(points, arrow) {
    paths[[length(paths) + 1L]] <<- list(points = points, arrow = arrow)
  }
  rect_of <- function(name) box_rect(boxes[match(name, boxes$name), ])
  box_of <- function(name) boxes[match(name, boxes$name), ]

  simple <- edges[is.na(edges$tee), , drop = FALSE]
  for (i in seq_len(nrow(simple))) {
    e <- simple[i, ]
    from <- rect_of(e$start)
    to <- rect_of(e$end)
    from_box <- box_of(e$start)
    to_box <- box_of(e$end)

    same_column <- from_box$key == to_box$key
    # the end box lies under (or over) the start box's center line, as when
    # two arms feed one wide box
    under <- from_box$row != to_box$row &&
      to$left < from$cx && from$cx < to$right

    points <- if (!is.na(e$start_side) && !is.na(e$end_side)) {
      rbind(side_point(from, e$start_side), side_point(to, e$end_side))
    } else if (same_column || under) {
      x <- if (same_column) {
        (max(from$left, to$left) + min(from$right, to$right)) / 2
      } else {
        from$cx
      }
      if (to_box$row >= from_box$row) {
        rbind(c(x, from$bottom), c(x, to$top))
      } else {
        rbind(c(x, from$top), c(x, to$bottom))
      }
    } else if (from_box$row == to_box$row) {
      if (to$cx >= from$cx) {
        rbind(c(from$right, from$cy), c(to$left, to$cy))
      } else {
        rbind(c(from$left, from$cy), c(to$right, to$cy))
      }
    } else {
      leave <- if (to_box$row > from_box$row) from$bottom else from$top
      enter <- if (to$cx >= from$cx) to$left else to$right
      rbind(c(from$cx, leave), c(from$cx, to$cy), c(enter, to$cy))
    }
    add(points, e$arrow)
  }

  for (group in unique(stats::na.omit(edges$tee))) {
    members <- edges[!is.na(edges$tee) & edges$tee == group, , drop = FALSE]
    arrow <- members$arrow[[1]]
    if (length(unique(members$start)) == 1) {
      # split: one drop to a crossbar, then an arrow into each end box
      from <- rect_of(members$start[[1]])
      ends <- lapply(members$end, rect_of)
      bar_y <- min(vapply(ends, function(r) r$top, numeric(1))) - row_gap / 2
      add(rbind(c(from$cx, from$bottom), c(from$cx, bar_y)), FALSE)
      for (to in ends) {
        add(rbind(c(from$cx, bar_y), c(to$cx, bar_y), c(to$cx, to$top)), arrow)
      }
    } else {
      # merge: each start box drops to a crossbar, and one arrow carries on
      # into the end box
      to <- rect_of(members$end[[1]])
      bar_y <- to$top - row_gap / 2
      for (from in lapply(members$start, rect_of)) {
        add(
          rbind(c(from$cx, from$bottom), c(from$cx, bar_y), c(to$cx, bar_y)),
          FALSE
        )
      }
      add(rbind(c(to$cx, bar_y), c(to$cx, to$top)), arrow)
    }
  }

  paths
}

# ---- x/y coordinate layouts (deprecated) ------------------------------------

# Boxes sit at their transformed data coordinates, given in npc, and edges
# run straight between box sides or explicit points. `panel` is the panel
# size in inches.
consort_layout_coord <- function(spec, style, panel) {
  em <- style$label_size / 72
  line_height <- em * style$label_height
  pad <- style$box_padding * em
  measure <- text_measurer(style)

  boxes <- spec$boxes
  text <- lapply(
    boxes$label,
    function(label) {
      layout_text(label_lines(label), em, style$box_width * em, measure)
    }
  )
  boxes$w <- vapply(text, function(t) t$width, numeric(1)) + 2 * pad
  boxes$h <- vapply(text, function(t) t$n_lines, numeric(1)) * line_height +
    2 * pad
  hjust <- ifelse(is.na(boxes$hjust), 0.5, boxes$hjust)
  vjust <- ifelse(is.na(boxes$vjust), 0.5, boxes$vjust)
  boxes$left <- boxes$x * panel[[1]] - hjust * boxes$w
  boxes$top <- (1 - boxes$y) * panel[[2]] - (1 - vjust) * boxes$h

  edges <- spec$edges
  point <- function(name, side, x, y, toward) {
    if (is.na(name)) {
      return(c(x * panel[[1]], (1 - y) * panel[[2]]))
    }
    rect <- box_rect(boxes[match(name, boxes$name), ])
    if (is.na(side)) {
      dx <- toward[[1]] - rect$cx
      dy <- toward[[2]] - rect$cy
      side <- if (abs(dx) > abs(dy)) {
        if (dx > 0) "right" else "left"
      } else {
        if (dy > 0) "bottom" else "top"
      }
    }
    side_point(rect, side)
  }
  center <- function(name, x, y) {
    if (is.na(name)) {
      return(c(x * panel[[1]], (1 - y) * panel[[2]]))
    }
    rect <- box_rect(boxes[match(name, boxes$name), ])
    c(rect$cx, rect$cy)
  }

  paths <- lapply(
    seq_len(nrow(edges)),
    function(i) {
      e <- edges[i, ]
      start_center <- center(e$start, e$x, e$y)
      end_center <- center(e$end, e$xend, e$yend)
      list(
        points = rbind(
          point(e$start, e$start_side, e$x, e$y, end_center),
          point(e$end, e$end_side, e$xend, e$yend, start_center)
        ),
        arrow = e$arrow
      )
    }
  )

  list(
    width = panel[[1]],
    height = panel[[2]],
    scale = 1,
    em = em,
    line_height = line_height,
    pad = pad,
    boxes = boxes,
    text = text,
    stages = measure_stages(spec$stages, style, 1, measure),
    paths = paths
  )
}
