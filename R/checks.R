check_names <- function(
  x,
  example,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  rlang::check_required(x, arg, call)
  named <- is.character(x) && length(x) > 0 && rlang::is_named(x)
  if (!named || anyNA(x)) {
    cli::cli_abort(
      c(
        "{.arg {arg}} must be text with names.",
        i = "Write {.code {example}}."
      ),
      call = call
    )
  }
}

check_digits <- function(digits, call = rlang::caller_env()) {
  if (!rlang::is_integerish(digits, n = 1, finite = TRUE) || digits < 0) {
    cli::cli_abort(
      "{.arg digits} must be a whole number, such as {.code digits = 3}.",
      call = call
    )
  }
}

check_stars <- function(stars, call = rlang::caller_env()) {
  if (isFALSE(stars)) {
    return(invisible())
  }
  levels <- is.numeric(stars) && length(stars) > 0 && rlang::is_named(stars)
  if (!levels || anyNA(stars) || any(stars <= 0 | stars >= 1)) {
    cli::cli_abort(
      c(
        "{.arg stars} must be significance levels with names, or {.code FALSE}.",
        i = "Write {.code stars = c(\"*\" = .05, \"**\" = .01)}."
      ),
      call = call
    )
  }
}

check_dots <- function(dots, call = rlang::caller_env()) {
  if (length(dots) > 0 && !rlang::is_named(dots)) {
    cli::cli_abort(
      c(
        "Arguments for {.fn modelsummary::modelsummary} need a name.",
        i = "Write, for example, {.code vcov = \"HC2\"}."
      ),
      call = call
    )
  }
  if ("output" %in% names(dots)) {
    cli::cli_abort(
      c(
        "{.fn reg_table} has no argument {.arg output}.",
        i = "Save the table with {.fn save_tex} or {.fn tinytable::save_tt}."
      ),
      call = call
    )
  }
}

# modelsummary stops if a model has none of the labels, but doesn't say which
check_labels_match <- function(models, labels, call) {
  if (!rlang::is_bare_list(models)) {
    models <- list(models)
  }
  titles <- names(models) %||% sprintf("(%d)", seq_along(models))
  for (i in seq_along(models)) {
    names <- tryCatch(
      unique(modelsummary::get_estimates(models[[i]])$term),
      error = \(cnd) NULL
    )
    if (!is.null(names) && !any(names(labels) %in% names)) {
      cli::cli_abort(
        c(
          "None of the {.arg labels} is in model {.val {titles[[i]]}}.",
          x = "Names in {.arg labels}: {.val {names(labels)}}.",
          i = "Names in the model: {.val {names}}."
        ),
        call = call
      )
    }
  }
}

# Compares the finished rows, so that no model is read twice
inform_unused <- function(labels, table) {
  unused <- names(labels)[!labels %in% unlist(table@data)]
  if (length(unused) > 0) {
    cli::cli_inform(
      c(i = "Not in any model: {.val {unused}}."),
      class = "papertable_unused_labels"
    )
  }
}

inform_too_small <- function(labels, table) {
  cells <- as.matrix(table@data)
  small <- rowSums(array(grepl("^(<|\\\\>) ", cells), dim(cells))) > 0
  labels <- intersect(labels, cells[small, ])
  if (length(labels) > 0) {
    cli::cli_inform(
      c(
        i = "Too small for the number of decimals: {.val {labels}}.",
        " " = "Use a larger unit, such as 1,000 dollars instead of dollars."
      ),
      class = "papertable_too_small"
    )
  }
}

# format_tt(markdown = TRUE) needs litedown, but tinytable only suggests it
ignore_unused_imports <- function() {
  litedown::mark
}
