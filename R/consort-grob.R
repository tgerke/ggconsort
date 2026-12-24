consort_grob <- function(spec, style) {
  grid::gTree(spec = spec, style = style, cl = "consort_diagram_grob")
}

# Text can only be measured on the open device, so the diagram is laid out
# when it is drawn, and laid out again whenever the device is resized.
#' @exportS3Method grid::makeContent
makeContent.consort_diagram_grob <- function(x) {
  panel <- tryCatch(
    c(
      grid::convertWidth(grid::unit(1, "npc"), "inches", valueOnly = TRUE),
      grid::convertHeight(grid::unit(1, "npc"), "inches", valueOnly = TRUE)
    ),
    # a panel squeezed to nothing by oversized margins can't be converted
    error = function(e) c(0, 0)
  )
  if (any(!is.finite(panel)) || any(panel <= 0)) {
    return(grid::setChildren(x, grid::gList()))
  }

  layout <- consort_fit(x$spec, x$style, panel)
  grid::setChildren(x, consort_layout_grobs(layout, x$style, panel))
}

# A row/column diagram is drawn at its natural size when the panel is big
# enough, and scaled down as a whole (text, padding, gaps, and line widths
# together) when it is not, so nothing is ever clipped.
consort_fit <- function(spec, style, panel) {
  if (identical(spec$mode, "coord")) {
    return(consort_layout_coord(spec, style, panel))
  }
  layout <- consort_layout_grid(spec, style)
  # Text width is not proportional to font size, so one step is not enough:
  # hinting bends it a little, and pdf() only draws whole-point sizes, which
  # makes it a step function there.
  for (i in seq_len(40)) {
    over <- max(layout$width / panel[[1]], layout$height / panel[[2]])
    if (over <= 1 || layout$scale < 0.02) {
      break
    }
    layout <- consort_layout_grid(spec, style, layout$scale / over * 0.995)
  }
  layout
}

consort_layout_grobs <- function(layout, style, panel) {
  scale <- layout$scale
  left <- max(0, (panel[[1]] - layout$width) / 2)
  top <- max(0, (panel[[2]] - layout$height) / 2)
  x_unit <- function(x) grid::unit(left + x, "inches")
  y_unit <- function(y) grid::unit(panel[[2]] - top - y, "inches")
  inches <- function(v) grid::unit(v, "inches")
  lwd <- style$linewidth * ggplot2::.pt * scale
  font_size <- style$label_size * scale

  # ---- edges --------------------------------------------------------------
  edge_gp <- grid::gpar(
    col = style$box_color, fill = style$box_color,
    lwd = lwd * style$edge_ratio, lineend = "butt", linejoin = "mitre"
  )
  path_grob <- function(paths, arrow, name) {
    if (!length(paths)) {
      return(NULL)
    }
    points <- do.call(rbind, lapply(paths, function(p) p$points))
    grid::polylineGrob(
      x = x_unit(points[, 1]), y = y_unit(points[, 2]),
      id.lengths = vapply(paths, function(p) nrow(p$points), integer(1)),
      arrow = arrow, gp = edge_gp, name = name
    )
  }
  is_arrow <- vapply(layout$paths, function(p) isTRUE(p$arrow), logical(1))
  arrows <- path_grob(
    layout$paths[is_arrow],
    grid::arrow(
      angle = style$arrow_angle,
      length = grid::unit(style$arrow_length * scale, "mm"),
      type = "closed"
    ),
    "consort-arrows"
  )
  lines <- path_grob(layout$paths[!is_arrow], NULL, "consort-lines")

  # ---- boxes --------------------------------------------------------------
  boxes <- layout$boxes
  radius <- style$box_r * layout$em
  box_gp <- function(i) {
    grid::gpar(
      col = ifelse(is.na(boxes$color[i]), style$box_color, boxes$color[i]),
      fill = ifelse(is.na(boxes$fill[i]), style$fill, boxes$fill[i]),
      lwd = lwd,
      # a mitre join leaves spikes where a rounded outline closes
      linejoin = if (radius > 0) "round" else "mitre"
    )
  }
  box_grobs <- if (!nrow(boxes)) {
    NULL
  } else if (radius > 0) {
    lapply(
      seq_len(nrow(boxes)),
      function(i) {
        grid::roundrectGrob(
          x = x_unit(boxes$left[[i]]), y = y_unit(boxes$top[[i]]),
          width = inches(boxes$w[[i]]), height = inches(boxes$h[[i]]),
          r = inches(min(radius, boxes$w[[i]] / 2, boxes$h[[i]] / 2)),
          just = c("left", "top"), gp = box_gp(i),
          name = paste0("consort-box-", i)
        )
      }
    )
  } else {
    list(grid::rectGrob(
      x = x_unit(boxes$left), y = y_unit(boxes$top),
      width = inches(boxes$w), height = inches(boxes$h),
      just = c("left", "top"), gp = box_gp(seq_len(nrow(boxes))),
      name = "consort-boxes"
    ))
  }

  # ---- box text -----------------------------------------------------------
  # the runs of text or the bullets of every box, placed in the diagram
  placed <- function(part) {
    items <- lapply(
      seq_len(nrow(boxes)),
      function(i) {
        text <- layout$text[[i]]
        block_h <- text$n_lines * layout$line_height
        if (text$single) {
          text_left <- boxes$left[[i]] + (boxes$w[[i]] - text$width) / 2
          text_top <- boxes$top[[i]] + (boxes$h[[i]] - block_h) / 2
        } else {
          text_left <- boxes$left[[i]] + layout$pad
          text_top <- boxes$top[[i]] + layout$pad
        }
        item <- text[[part]]
        item$x <- text_left + item$x
        item$y <- text_top + (item$line - 0.5) * layout$line_height
        item$color <- rep(
          ifelse(
            is.na(boxes$text_color[[i]]),
            style$label_color, boxes$text_color[[i]]
          ),
          nrow(item)
        )
        item
      }
    )
    do.call(rbind, items)
  }
  runs <- placed("runs")
  text_grob <- if (is.null(runs) || !nrow(runs)) {
    NULL
  } else {
    grid::textGrob(
      runs$text,
      x = x_unit(runs$x), y = y_unit(runs$y), hjust = 0, vjust = 0.5,
      gp = grid::gpar(
        col = runs$color, fontsize = font_size, fontfamily = style$family,
        fontface = ifelse(runs$bold, "bold", "plain")
      ),
      name = "consort-text"
    )
  }
  # text is centered on its line by the height of a capital, so a bullet at
  # the middle of the line is at the middle of the capitals
  bullets <- placed("bullets")
  bullet_grob <- if (is.null(bullets) || !nrow(bullets)) {
    NULL
  } else {
    grid::circleGrob(
      x = x_unit(bullets$x), y = y_unit(bullets$y),
      r = inches(bullet_diameter * layout$em / 2),
      gp = grid::gpar(col = NA, fill = bullets$color),
      name = "consort-bullets"
    )
  }

  # ---- stage labels -------------------------------------------------------
  stages <- layout$stages
  stage_grobs <- lapply(
    seq_len(nrow(stages)),
    function(i) {
      s <- stages[i, ]
      mid_x <- s$left + s$w / 2
      mid_y <- s$top + s$h / 2
      flush <- !s$badge && s$angle == 0 && s$margin
      label <- grid::textGrob(
        s$label,
        x = x_unit(if (flush) s$left else mid_x), y = y_unit(mid_y),
        hjust = if (flush) 0 else 0.5, vjust = 0.5, rot = s$angle,
        gp = grid::gpar(
          col = if (s$badge) style$label_color else style$stage_color,
          fontsize = font_size, fontfamily = style$family,
          fontface = style$stage_face, lineheight = style$label_height
        ),
        name = paste0("consort-stage-text-", i)
      )
      if (!s$badge) {
        return(list(label))
      }
      badge <- grid::roundrectGrob(
        x = x_unit(s$left), y = y_unit(s$top),
        width = inches(s$w), height = inches(s$h),
        r = inches(min(style$stage_r * layout$em, s$w / 2, s$h / 2)),
        just = c("left", "top"),
        gp = grid::gpar(
          col = style$stage_border, fill = s$fill, lwd = lwd,
          linejoin = "round"
        ),
        name = paste0("consort-stage-", i)
      )
      list(badge, label)
    }
  )

  children <- c(
    list(lines, arrows), box_grobs, list(text_grob, bullet_grob),
    unlist(stage_grobs, recursive = FALSE)
  )
  do.call(grid::gList, Filter(Negate(is.null), children))
}

# Runs `code` with a throwaway device open, for measuring text outside of
# drawing, and puts the previously active device back afterwards.
with_measuring_device <- function(code) {
  previous <- grDevices::dev.cur()
  grDevices::pdf(NULL, width = 30, height = 30)
  on.exit(
    {
      grDevices::dev.off()
      if (previous > 1) {
        grDevices::dev.set(previous)
      }
    },
    add = TRUE
  )
  grid::grid.newpage()
  code
}
