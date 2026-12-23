modify_list <- function(old, new) {
  for (n in names(new)) {
    old[[n]] <- new[[n]]
  }
  old
}

assert_named <- function(x, arg = rlang::caller_arg(x),
                         call = rlang::caller_env()) {
  if (length(x) && (is.null(names(x)) || !all(nzchar(names(x))))) {
    cli::cli_abort("All items in {.arg {arg}} must be named.", call = call)
  }
}

to_snake_case <- function(x) {
  x <- tolower(gsub("[^[:alnum:]]+", "_", x))
  gsub("^_+|_+$", "", x)
}

`%|NA|%` <- function(a, b) {
  if (length(a) == 0 || is.na(a)) b else a
}
