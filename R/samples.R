# Do the models use the same observations? Only missing values count: models for
# women and men, or for two data sets, are different on purpose

# The rows a model could use, and those it did. NULL if it doesn't say
model_rows <- function(model) {
  rows <- tryCatch(
    if (inherits(model, "fixest")) fixest_rows(model) else frame_rows(model),
    error = \(cnd) NULL
  )
  if (length(rows$used) > 0) rows
}

# Quick to say, unlike the names of a million rows
drops_rows <- function(model) {
  tryCatch(
    if (inherits(model, "fixest")) {
      length(model$obs_selection) > 0
    } else {
      !is.null(attr(stats::model.frame(model), "na.action"))
    },
    error = \(cnd) FALSE
  )
}

frame_rows <- function(model) {
  frame <- stats::model.frame(model)
  used <- rownames(frame)
  dropped <- names(attr(frame, "na.action"))
  list(all = c(used, dropped), used = used)
}

fixest_rows <- function(model) {
  names <- as.character(row.names(fixest::fixest_data(model)))
  used <- fixest::obs(model)
  all <- if (!is.null(model$model_info$sample)) {
    used # one of the groups from split = ~group
  } else {
    model$obs_selection$subset %||% seq_along(names)
  }
  list(all = names[all], used = names[used])
}

# The data as it is outside of the model, with the missing values
original_data <- function(model) {
  tryCatch(
    if (inherits(model, "fixest")) {
      fixest::fixest_data(model)
    } else {
      code <- insight::get_call(model)$data
      as.data.frame(eval(code, environment(stats::formula(model))))
    },
    error = \(cnd) NULL
  )
}

sample_variables <- function(model) {
  tryCatch(
    c(
      insight::find_variables(model, flatten = TRUE),
      insight::find_weights(model)
    ),
    error = \(cnd) character()
  )
}

# Which variables have no value where some models have the observation and
# others don't? NULL if the data is not there anymore, or was changed
missing_values <- function(model, rows, variables) {
  data <- original_data(model)
  i <- match(rows, row.names(data))
  if (is.null(data) || anyNA(i) || !all(variables %in% names(data))) {
    return(NULL)
  }
  missing <- vapply(variables, \(x) is.na(data[[x]][i]), logical(length(i)))
  missing <- matrix(missing, ncol = length(variables))
  counts <- rlang::set_names(colSums(missing), variables)
  list(
    counts = sort(counts[counts > 0], decreasing = TRUE),
    explained = all(rowSums(missing) > 0)
  )
}

check_samples <- function(models, describe = FALSE) {
  if (inherits(models, "fixest_multi")) {
    models <- as.list(models)
  }
  if (!rlang::is_bare_list(models) || length(models) < 2) {
    return(invisible())
  }
  if (has_panels(models)) {
    lapply(models, check_samples, describe = describe)
    return(invisible())
  }
  if (!any(vapply(models, drops_rows, NA))) {
    return(invisible())
  }
  rows <- lapply(models, model_rows)
  same <- \(x, y) length(x) == length(y) && setequal(x, y)
  comparable <- !any(vapply(rows, is.null, NA)) &&
    all(vapply(rows, \(x) same(x$all, rows[[1]]$all), NA))
  if (!comparable) {
    return(invisible())
  }
  used <- lapply(rows, \(x) x$used)
  differ <- setdiff(Reduce(union, used), Reduce(intersect, used))
  if (length(differ) == 0) {
    return(invisible())
  }
  variables <- unique(unlist(lapply(models, sample_variables)))
  hint_samples(
    sizes = lengths(used),
    titles = names(models) %||% sprintf("(%d)", seq_along(models)),
    missing = missing_values(models[[1]], differ, variables),
    variables = variables,
    data = insight::get_call(models[[1]])$data,
    describe = describe
  )
}
