# The parts of a file with examples, as knitr::read_chunk() reads them
read_examples <- function(path) {
  lines <- readLines(path, encoding = "UTF-8")
  start <- "^# ---- (.+) ----$"
  part <- cumsum(grepl(start, lines))
  examples <- split(lines[part > 0], part[part > 0])
  names(examples) <- vapply(examples, \(x) sub(start, "\\1", x[[1]]), "")
  examples
}

# The hints that appear while the code runs
hints_of <- function(code, env) {
  hints <- list()
  withCallingHandlers(
    eval(parse(text = code, encoding = "UTF-8"), env),
    message = \(cnd) {
      if (inherits(cnd, "papertable_hint")) {
        # jarl-ignore undesirable_operator: a handler can only write outside itself
        hints <<- c(hints, list(cnd))
      }
      invokeRestart("muffleMessage")
    }
  )
  hints
}
