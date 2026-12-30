# The observations that desc_table() describes. Each sample is a data frame with
# one column for each label, and the names of the rows from the original data

# log(income) is a label like any other. An interaction is no variable
read_variable <- function(name, data) {
  if (name %in% names(data)) {
    x <- data[[name]]
  } else {
    if (grepl(":", gsub("::", "", name, fixed = TRUE), fixed = TRUE)) {
      return(NULL)
    }
    code <- tryCatch(str2lang(name), error = \(cnd) NULL)
    variables <- all.vars(code)
    if (length(variables) == 0 || !all(variables %in% names(data))) {
      return(NULL)
    }
    x <- tryCatch(
      suppressWarnings(eval(code, as.list(data)[variables], globalenv())),
      error = \(cnd) NULL
    )
  }
  if (is.matrix(x) && ncol(x) == 1) {
    x <- as.vector(x) # scale(age)
  }
  if (is.atomic(x) && length(x) == nrow(data) && !is.matrix(x)) x
}

read_sample <- function(data, names, rows = row.names(data), first = NULL) {
  columns <- lapply(rlang::set_names(names), \(name) {
    read_variable(name, first) %||% read_variable(name, data)
  })
  columns <- columns[lengths(columns) > 0 | length(rows) == 0]
  as_sample(columns, as.character(rows))
}

as_sample <- function(columns, rows) {
  structure(columns, row.names = rows, class = "data.frame")
}

# Everyone in the model. The original data has more variables than the model,
# but only counts if its values are still those the model used
model_sample <- function(model, names) {
  frame <- tryCatch(
    as.data.frame(stats::model.frame(model)),
    error = \(cnd) NULL
  )
  if (inherits(model, "fixest")) {
    frame <- NULL
  }
  data <- original_data(model)
  used <- model_rows(model)$used
  i <- match(used, row.names(data))
  if (length(used) > 0 && !is.null(data) && !anyNA(i)) {
    variables <- unique(unlist(lapply(names, all_variables)))
    data <- as.data.frame(data)[i, intersect(variables, names(data)), FALSE]
    if (same_values(data, frame)) {
      return(read_sample(data, names, used, first = frame))
    }
  }
  if (is.null(frame)) {
    frame <- tryCatch(
      as.data.frame(insight::get_data(model, verbose = FALSE)),
      error = \(cnd) NULL
    )
  }
  if (!is.null(frame) && nrow(frame) > 0) read_sample(frame, names)
}

all_variables <- function(name) {
  c(name, tryCatch(all.vars(str2lang(name)), error = \(cnd) NULL))
}

same_values <- function(x, y) {
  common <- intersect(names(x), names(y))
  all(vapply(
    common,
    \(name) {
      a <- x[[name]]
      b <- y[[name]]
      if (is.factor(a) || is.factor(b)) {
        a <- as.character(a)
        b <- as.character(b)
      }
      isTRUE(all.equal(a, b, check.attributes = FALSE))
    },
    NA
  ))
}

# Everyone in at least one model. Rows with the same name but other values come
# from different data: then only the largest model counts
join_samples <- function(samples) {
  joined <- samples[[1]]
  for (sample in samples[-1]) {
    both <- intersect(row.names(joined), row.names(sample))
    plain <- Filter(\(x) make.names(x) == x, names(joined))
    agree <- same_values(
      joined[match(both, row.names(joined)), plain, drop = FALSE],
      sample[match(both, row.names(sample)), , drop = FALSE]
    )
    if (!agree) {
      return(NULL)
    }
    joined <- join_two(joined, sample)
  }
  joined
}

join_two <- function(x, y) {
  rows <- union(row.names(x), row.names(y))
  in_x <- match(rows, row.names(x))
  in_y <- match(rows, row.names(y))
  names <- union(names(x), names(y))
  columns <- lapply(rlang::set_names(names), \(name) {
    a <- x[[name]]
    b <- y[[name]]
    if (is.null(a) || is.null(b)) {
      return(if (is.null(a)) b[in_y] else a[in_x])
    }
    if (is.factor(a) && is.factor(b)) {
      levels <- union(levels(a), levels(b))
      a <- factor(a, levels)
      b <- factor(b, levels)
    }
    value <- a[in_x]
    value[is.na(in_x)] <- b[in_y[is.na(in_x)]]
    value
  })
  as_sample(columns, rows)
}

as_models <- function(models) {
  if (inherits(models, "fixest_multi")) {
    models <- as.list(models)
  }
  if (!rlang::is_bare_list(models)) {
    models <- list(models)
  }
  if (has_panels(models)) {
    models <- unlist(models, recursive = FALSE)
  }
  models
}

models_sample <- function(models, names, call = rlang::caller_env()) {
  titles <- names(models) %||% sprintf("(%d)", seq_along(models))
  samples <- lapply(models, model_sample, names = names)
  unreadable <- vapply(samples, is.null, NA)
  if (any(unreadable)) {
    cli::cli_abort(
      c(
        "Can't read the data of {.val {titles[unreadable]}}.",
        i = "Give the data itself: {.code desc_table(<data>, labels)}."
      ),
      call = call
    )
  }
  joined <- join_samples(samples)
  if (is.null(joined)) {
    largest <- which.max(vapply(samples, nrow, 0L))
    hint_different_data(titles[[largest]])
    joined <- samples[[largest]]
  }
  joined
}

# The outcome, as it is in the formula and as it is in the data
outcome_names <- function(models) {
  unique(unlist(lapply(as_models(models), \(model) {
    tryCatch(
      c(
        deparse1(stats::formula(model)[[2]]),
        insight::find_response(model, combine = FALSE)
      ),
      error = \(cnd) NULL
    )
  })))
}
