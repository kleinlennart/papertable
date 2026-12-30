# One row for several variables, such as "Controls: Yes", as for fixed effects

as_controls <- function(controls, call = rlang::caller_env()) {
  if (is.character(controls) && !rlang::is_named(controls)) {
    controls <- list(Controls = controls)
  }
  controls <- as.list(controls)
  is_names <- \(x) is.character(x) && length(x) > 0 && !anyNA(x)
  if (length(controls) == 0) {
    return(NULL)
  }
  if (!rlang::is_named(controls) || !all(vapply(controls, is_names, NA))) {
    cli::cli_abort(
      c(
        "{.arg controls} must be names of variables.",
        i = "Write {.code controls = c(\"age\", \"income\")}.",
        i = "For several rows: {.code controls = list(\"Demographic controls\" = c(\"age\", \"gender\"), \"Region controls\" = \"region\")}."
      ),
      call = call
    )
  }
  controls
}

# Writes the rows into the measures of fit, where modelsummary has the fixed
# effects. An X becomes Yes later, also as for fixed effects
add_controls <- function(results, models, controls) {
  if (!rlang::is_bare_list(models)) {
    models <- list(models)
  }
  variables <- lapply(models, model_variables)
  titles <- names(models) %||% sprintf("(%d)", seq_along(models))
  for (name in names(controls)) {
    has <- lapply(variables, \(x) controls[[name]] %in% x)
    for (i in seq_along(results)) {
      yes <- if (all(has[[i]])) "X" else NA_character_
      results[[i]]$glance[[control_id(name)]] <- yes
    }
    hint_controls(name, controls[[name]], has, titles)
  }
  results
}

control_id <- function(name) {
  paste0("controls: ", name)
}

# The variables as in the data, such as income for log(income)
model_variables <- function(model) {
  tryCatch(
    insight::find_predictors(
      model,
      effects = "fixed",
      component = "conditional",
      flatten = TRUE
    ),
    error = \(cnd) character()
  )
}
