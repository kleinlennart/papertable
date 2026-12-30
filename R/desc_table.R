#' Make a descriptive table for a paper
#'
#' `desc_table()` describes a sample: the outcome, the predictors, and the
#' controls, before the regression table shows how they are related. It has the
#' look of [reg_table()] and uses the same labels.
#'
#' Numbers get their mean, standard deviation, minimum, and maximum. Categorical
#' variables get the number and percentage of observations in each level. The
#' labels decide what is in the table: with only one kind of variable, it has only
#' that part.
#'
#' # Sample and models
#'
#' A model uses only the observations that have a value for all of its variables.
#' So the people in the data are often not the people that your results are about.
#' `desc_table()` can describe both:
#'
#' ```r
#' desc_table(data, labels) # everyone in the data
#' desc_table(models, labels) # everyone in the models
#' desc_table(data, labels, models = models) # side by side
#' ```
#'
#' If the models use different observations, the table describes everyone who is
#' in at least one of them. For a single model, use `desc_table(models[1],
#' labels)`.
#'
#' # Missing values
#'
#' If a variable has missing values, a column *n* shows how many observations have
#' a value. With groups or with `models`, there is no room for it by default: add
#' `"n"` to `statistics`. Percentages leave out missing values. *N* is the number
#' of all observations.
#'
#' # Hints
#'
#' As in [reg_table()], hints tell you when something could confuse readers, and
#' never stop the table. For example, they say how many observations the models
#' left out, and whether the people in the models differ from the sample: by more
#' than 5 percentage points, or by more than 0.1 standard deviations. Both limits
#' are a choice of this package.
#'
#' @param x A data frame, or a model or list of models, as in [reg_table()].
#' @param labels The variables in the table, in order: `c(name_in_data = "Name in
#'   the table")`. The labels for [reg_table()] work too. Add the outcome, which
#'   `reg_table()` leaves out. Without `labels`, `desc_table()` stops and suggests
#'   some to copy.
#' @param models Models to compare with the data in `x`. The table then has two
#'   groups of columns, "Sample" and "In the models".
#' @param by A variable that makes groups, such as `"gender"`. Each group gets
#'   its own columns. There are no tests of the differences.
#' @param total Show columns for all groups together? Only with `by`.
#' @param statistics What to show for numbers, in order: `"n"`, `"mean"`, `"sd"`,
#'   `"median"`, `"min"`, `"max"`, and `"missing"`, the number of missing values.
#'   With groups or with `models`, the default is only `"mean"` and `"sd"`.
#' @param weights A variable with survey weights, such as `"weight"`. Means,
#'   standard deviations, medians, and percentages are then weighted, and a line
#'   below the table says so. *n* and *N* stay the real number of observations.
#' @param note One or more lines below the table, in Markdown: `*Source:*`
#'   prints in italics.
#' @param digits Number of decimal places. Percentages have one, and the minimum
#'   and maximum of whole numbers have none.
#' @param compact Less space between the rows? This helps a long table fit on
#'   one page.
#' @param ... More arguments for [tinytable::tt()].
#'
#' @returns A tinytable.
#' @seealso [save_tex()] to save the table for a LaTeX paper.
#' @export
#' @examples
#' labels <- c(
#'   parity = "Number of births",
#'   age = "Age",
#'   education = "Education"
#' )
#' desc_table(infert, labels)
#'
#' # The same labels work for the regression table
#' model <- lm(parity ~ age + education, data = infert)
#' reg_table(model, labels)
#'
#' # Only categories, or only some statistics
#' desc_table(infert, labels["education"])
#' desc_table(infert, labels, statistics = c("median", "min", "max"))
#'
#' # Groups
#' women <- transform(infert, group = ifelse(case == 1, "Cases", "Controls"))
#' desc_table(women, labels, by = "group")
desc_table <- function(
  x,
  labels,
  models = NULL,
  by = NULL,
  total = TRUE,
  statistics = if (is.null(models) && is.null(by)) {
    c("mean", "sd", "min", "max")
  } else {
    c("mean", "sd")
  },
  weights = NULL,
  note = NULL,
  digits = 2,
  compact = FALSE,
  ...
) {
  rlang::check_required(x)
  call <- rlang::current_env()
  data <- substitute(x)
  is_data <- is.data.frame(x)
  if (missing(labels)) {
    lines <- if (is_data) data_labels(x) else suggest_labels(as_models(x), TRUE)
    stop_without_labels(lines, "variables", call)
  }
  check_names(labels, 'labels = c(name_in_data = "Name in the table")')
  statistics <- check_statistics(statistics)
  check_digits(digits)
  check_flag(total)
  check_flag(compact)
  if (!is.null(models)) {
    if (!is_data) {
      cli::cli_abort("With {.arg models}, {.arg x} must be a data frame.")
    }
    if (!is.null(by)) {
      cli::cli_abort(c(
        "{.arg by} and {.arg models} don't work together.",
        i = "Make one table for the comparison, and one for the groups."
      ))
    }
  }
  dots <- list(...)
  check_tt_dots(dots)

  fitted <- if (is_data) models else x
  if (!is.null(fitted)) {
    fitted <- as_models(fitted)
  }
  # Read before the samples: a problem with a name should not wait for them
  extra <- c(check_column(by, x, "by"), check_column(weights, x, "weights"))
  names <- unique(c(names(labels), extra))
  samples <- list()
  if (is_data) {
    samples$Sample <- read_sample(as.data.frame(x), names)
  }
  if (!is.null(fitted)) {
    samples$`In the models` <- models_sample(fitted, names, call)
  }
  if (is_data && !is.null(fitted)) {
    filled <- fill_from_data(samples[[2]], samples[[1]])
    from_data <- !is.null(filled)
    if (from_data) {
      samples[[2]] <- filled
    }
  }
  for (name in extra) {
    if (!name %in% names(samples[[1]])) {
      cli::cli_abort("{.val {name}} is not in the data of the models.")
    }
  }

  if (nrow(samples[[1]]) == 0) {
    cli::cli_abort("The data has no rows.")
  }
  variables <- find_described(labels[!names(labels) %in% extra], samples)
  hint_not_in_data(labels, names(variables), samples)
  if (length(variables) == 0) {
    cli::cli_abort(c(
      "None of the {.arg labels} is a variable in the data.",
      x = "Names in {.arg labels}: {.val {names(labels)}}."
    ))
  }
  if (!is.null(fitted)) {
    hint_outcome(fitted, names(labels))
  }
  if (!is_data) {
    hint_models_only(fitted, samples[[1]])
  } else if (is.null(fitted)) {
    hint_missing(samples[[1]][names(variables)], data)
  } else {
    if (length(fitted) > 1) {
      check_samples(fitted, describe = TRUE)
    }
    if (from_data) {
      hint_differences(samples, variables)
    }
  }
  if (is.null(weights) && !is.null(fitted)) {
    hint_weights(fitted)
  }
  hint_label_style(labels)
  if (!is_data) {
    data <- data_of(fitted[[1]])
  }
  hint_transformed(names(variables), samples[[1]])
  for (name in names(variables)) {
    if (variables[[name]]$kind == "levels") {
      hint_codes(name, variables[[name]]$levels, data, in_model = FALSE)
    }
  }

  groups <- if (is.null(by)) samples else split_sample(samples[[1]], by, total)
  cells <- describe_groups(groups, variables, statistics, weights, digits)
  hint_wide(cells)
  draw_description(cells, note, !is.null(weights), compact, dots)
}

# Numbers, levels, or yes/no? Taken from all samples, so that a level that is
# only in one of them has a row in both
find_described <- function(labels, samples) {
  variables <- lapply(rlang::set_names(names(labels)), \(name) {
    columns <- lapply(samples, \(sample) sample[[name]])
    columns <- columns[lengths(columns) > 0]
    if (length(columns) == 0) {
      return(NULL)
    }
    x <- columns[[1]]
    if (is.numeric(x)) {
      values <- unlist(lapply(columns, as.vector))
      whole <- all(values == round(values), na.rm = TRUE)
      return(list(label = labels[[name]], kind = "number", whole = whole))
    }
    if (!is.factor(x) && !is.character(x) && !is.logical(x)) {
      hint_no_kind(name, x)
      return(NULL)
    }
    used <- lapply(columns, \(x) levels(droplevels(as.factor(x))))
    levels <- union(intersect(levels(as.factor(x)), unlist(used)), unlist(used))
    yes <- levels[tolower(levels) %in% c("yes", "true")]
    if (
      length(yes) == 1 &&
        all(tolower(setdiff(levels, yes)) %in% c("no", "false"))
    ) {
      return(list(label = labels[[name]], kind = "yes", levels = yes))
    }
    list(label = labels[[name]], kind = "levels", levels = levels)
  })
  Filter(Negate(is.null), variables)
}

split_sample <- function(sample, by, total) {
  group <- as.factor(sample[[by]])
  hint_no_group(by, sum(is.na(group)))
  sample <- sample[!is.na(group), , drop = FALSE]
  groups <- split(sample, droplevels(group[!is.na(group)]))
  names(groups) <- level_text(names(groups))
  if (total) c(groups, list(Total = sample)) else groups
}

# Variables that no model has can still be described for the people in them, if
# both come from the same data. Otherwise NULL
fill_from_data <- function(sample, data) {
  i <- match(row.names(sample), row.names(data))
  plain <- Filter(\(x) make.names(x) == x, names(sample))
  if (anyNA(i) || !same_values(data[i, plain, drop = FALSE], sample)) {
    hint_other_data()
    return(NULL)
  }
  for (name in setdiff(names(data), names(sample))) {
    sample[[name]] <- data[[name]][i]
  }
  sample
}

statistic_names <- c(
  n = "*n*",
  mean = "Mean",
  sd = "SD",
  median = "Median",
  min = "Min",
  max = "Max",
  missing = "Missing"
)

# The text of the table: a block of columns for each group, with the numbers
# above and the categories below
describe_groups <- function(groups, variables, statistics, weights, digits) {
  is_number <- vapply(variables, \(x) x$kind == "number", NA)
  numbers <- variables[is_number]
  # The same number in each row would say nothing that N doesn't, and with
  # several groups there is no room for it
  gaps <- length(groups) == 1 && anyNA(groups[[1]][names(numbers)], TRUE)
  if (gaps) {
    statistics <- union("n", statistics)
  }
  categories <- lapply(rlang::set_names(names(variables)[!is_number]), \(name) {
    with_gaps <- "missing" %in%
      statistics &&
      any(vapply(groups, \(group) anyNA(group[[name]]), NA))
    c(variables[[name]], list(missing = with_gaps))
  })
  rows <- lapply(categories, category_rows)
  list(
    numbers = vapply(numbers, \(x) x$label, "", USE.NAMES = FALSE),
    categories = unlist(lapply(rows, \(x) x$text), use.names = FALSE),
    indented = as.logical(unlist(lapply(rows, \(x) x$indented))),
    sizes = scales::comma(vapply(groups, nrow, 0L)),
    blocks = lapply(groups, \(group) {
      w <- if (!is.null(weights)) group[[weights]]
      list(
        numbers = number_cells(group, numbers, statistics, w, digits),
        categories = category_cells(group, categories, w)
      )
    })
  )
}

number_cells <- function(group, numbers, statistics, w, digits) {
  if (length(numbers) == 0) {
    return(NULL)
  }
  columns <- group[names(numbers)]
  cells <- mapply(
    \(x, info) {
      values <- summarize(x, w)
      vapply(
        statistics,
        \(name) format_statistic(values[[name]], name, info$whole, digits),
        ""
      )
    },
    columns,
    numbers
  )
  cells <- matrix(cells, ncol = length(statistics), byrow = TRUE)
  colnames(cells) <- statistic_names[statistics]
  cells
}

summarize <- function(x, w = NULL) {
  x <- as.numeric(x)
  n <- sum(!is.na(x))
  missing <- sum(is.na(x))
  keep <- !is.na(x)
  if (!is.null(w)) {
    # datawizard ignores all weights if one of them is 0
    keep <- keep & !is.na(w) & w > 0
    w <- w[keep]
  }
  x <- x[keep]
  if (length(x) == 0) {
    x <- NA_real_
    w <- NULL
  }
  c(
    n = n,
    mean = datawizard::weighted_mean(x, w),
    sd = datawizard::weighted_sd(x, w),
    median = datawizard::weighted_median(x, w),
    min = min(x),
    max = max(x),
    missing = missing
  )
}

format_statistic <- function(x, name, whole, digits) {
  if (is.na(x)) {
    return("")
  }
  if (name == "sd") {
    return(format_number(digits)(x))
  }
  is_count <- name %in%
    c("n", "missing") ||
    (whole && name %in% c("min", "max"))
  out <- label_number(x, if (is_count) 0 else digits)
  # A mean of zero is a result, unlike a coefficient of zero
  sub("^\u2212(0([.]0+)?)$", "\\1", out)
}

category_rows <- function(x) {
  if (x$kind == "yes") {
    levels <- character()
  } else {
    levels <- level_text(x$levels)
  }
  if (x$missing) {
    levels <- c(levels, "Missing")
  }
  list(
    text = c(x$label, levels),
    indented = rep(c(FALSE, TRUE), c(1, length(levels)))
  )
}

category_cells <- function(group, categories, w) {
  cells <- Map(
    \(x, info) {
      x <- as.character(x)
      has <- !is.na(x)
      size <- if (is.null(w)) as.numeric(has) else ifelse(has, w, 0)
      size[is.na(size)] <- 0
      rows <- vapply(
        info$levels,
        \(level) {
          is_level <- has & x == level
          share <- 100 * sum(size[is_level]) / sum(size)
          share <- if (is.nan(share)) "" else format_number(1)(share)
          c(scales::comma(sum(is_level)), share)
        },
        c("", "")
      )
      rows <- t(rows)
      if (info$kind != "yes") {
        rows <- rbind("", rows)
      }
      if (info$missing) {
        rows <- rbind(rows, c(scales::comma(sum(!has)), ""))
      }
      rows
    },
    group[names(categories)],
    categories
  )
  cells <- unname(do.call(rbind, cells))
  if (!is.null(cells)) {
    colnames(cells) <- c("*n*", "%")
  }
  cells
}

draw_description <- function(cells, note, weighted, compact, dots) {
  has_both <- length(cells$numbers) > 0 && length(cells$categories) > 0
  blocks <- lapply(seq_along(cells$blocks), \(i) {
    parts <- Filter(Negate(is.null), cells$blocks[[i]])
    width <- max(vapply(parts, ncol, 0L))
    fill <- \(x) cbind(x, matrix("", NROW(x), width - NCOL(x)))
    head <- \(x) fill(rbind(colnames(x)))
    rows <- fill(parts[[1]])
    if (has_both) {
      rows <- rbind(rows, head(parts[[2]]), fill(parts[[2]]))
    }
    rows <- rbind(rows, fill(rbind(cells$sizes[[i]])))
    list(head = head(parts[[1]]), rows = unname(rows))
  })
  data <- data.frame(
    c(cells$numbers, if (has_both) "", cells$categories, "*N*"),
    do.call(cbind, lapply(blocks, \(x) x$rows))
  )
  names(data) <- c("", unlist(lapply(blocks, \(x) x$head)))

  if (weighted) {
    note <- c(
      note,
      "Means, standard deviations, and percentages are weighted; *n* and *N* are not."
    )
  }
  args <- list(x = data, notes = as.list(note))
  if (length(note) == 0) {
    args$notes <- NULL
  }
  args[names(dots)] <- dots
  table <- do.call(tinytable::tt, args)

  if (length(blocks) > 1) {
    ends <- 1 + cumsum(vapply(blocks, \(x) ncol(x$rows), 0L))
    starts <- c(2, utils::head(ends, -1) + 1)
    spans <- rlang::set_names(Map(seq, starts, ends), names(cells$blocks))
    table <- tinytable::group_tt(table, j = spans)
  }
  heading <- if (has_both) length(cells$numbers) + 1
  above <- length(cells$numbers) + has_both
  indented <- which(cells$indented) + above
  line <- \(table, i, side) {
    tinytable::style_tt(table, i = i, line = side, line_width = 0.05)
  }
  table <- line(table, nrow(data), "t")
  if (has_both) {
    table <- line(table, heading, "tb")
  }
  if (length(indented) > 0) {
    table <- tinytable::style_tt(table, i = indented, j = 1, indent = 1)
  }
  if (compact) {
    table <- space_rows(table, compact)
  }
  attr(table, "made_by") <- "desc_table" # for the hint about tall tables
  table |>
    tinytable::style_tt(j = 1, align = "l") |>
    tinytable::style_tt(
      i = 0:nrow(data), # not the names of the groups above
      j = seq_along(data)[-1],
      align = "r"
    ) |>
    tinytable::format_tt(markdown = TRUE) |>
    tinytable::style_tt(finalize = latex_minus)
}
