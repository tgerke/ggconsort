#' @rdname consort_box_add
#' @export
consort_line_add <- function(
  .data, start = NA, start_side = NA, end = NA, end_side = NA,
  start_x = NA, start_y = NA, end_x = NA, end_y = NA
) {
  consort_edge_add(
    .data, "line", start, start_side, end, end_side,
    start_x, start_y, end_x, end_y
  )
}
