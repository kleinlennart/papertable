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

check_flag <- function(
  x,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  if (!rlang::is_bool(x)) {
    cli::cli_abort(
      "{.arg {arg}} must be {.code TRUE} or {.code FALSE}.",
      call = call
    )
  }
}

check_statistics <- function(statistics, call = rlang::caller_env()) {
  known <- names(statistic_names)
  if (!is.character(statistics) || length(statistics) == 0) {
    statistics <- "<other>"
  }
  if (!all(statistics %in% known)) {
    cli::cli_abort(
      c(
        "{.arg statistics} must be some of {.val {known}}.",
        i = "For others, use {.fn modelsummary::datasummary}."
      ),
      call = call
    )
  }
  unique(statistics)
}

# One name of a variable. Models are checked later, once their data is read
check_column <- function(name, x, arg, call = rlang::caller_env()) {
  if (is.null(name)) {
    return(NULL)
  }
  if (!rlang::is_string(name)) {
    cli::cli_abort(
      c(
        "{.arg {arg}} must be the name of one variable.",
        i = "Write {.code {arg} = \"gender\"}."
      ),
      call = call
    )
  }
  if (is.data.frame(x) && !name %in% names(x)) {
    cli::cli_abort(
      "{.arg {arg}}: {.val {name}} is not in the data.",
      call = call
    )
  }
  name
}

check_tt_dots <- function(dots, call = rlang::caller_env()) {
  if (length(dots) > 0 && !rlang::is_named(dots)) {
    cli::cli_abort(
      c(
        "Arguments for {.fn tinytable::tt} need a name.",
        i = "Write, for example, {.code width = 0.8}."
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
        i = "Write {.code stars = c(\"*\" = 0.05, \"**\" = 0.01)}."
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
check_labels_match <- function(models, coef_map, labels, call) {
  if (!rlang::is_bare_list(models)) {
    models <- list(models)
  }
  titles <- names(models) %||% sprintf("(%d)", seq_along(models))
  for (i in seq_along(models)) {
    names <- tryCatch(
      unique(modelsummary::get_estimates(models[[i]])$term),
      error = \(cnd) NULL
    )
    if (!is.null(names) && !any(names(coef_map) %in% names)) {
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

# format_tt(markdown = TRUE) needs litedown, but tinytable only suggests it
# jarl-ignore unused_function: R CMD check looks for a use of the import
ignore_unused_imports <- function() {
  litedown::mark
}
