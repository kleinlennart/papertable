# Hints never stop the table. While Quarto or R Markdown renders, they go to the
# log: whoever writes the paper sees them, whoever reads it doesn't. What the
# reader has to fill in is written <like this>, which R refuses to run
hint <- function(
  message,
  code = NULL,
  class = NULL,
  env = rlang::caller_env()
) {
  text <- cli::format_message(message, .envir = env)
  if (length(code) > 0) {
    text <- paste(c(text, paste0("  ", code)), collapse = "\n")
  }
  if (isTRUE(getOption("knitr.in.progress"))) {
    chunk <- knitr::opts_current$get("label")
    where <- if (!is.null(chunk)) sprintf("In chunk \"%s\":", chunk)
    writeLines(c(where, cli::ansi_strip(text)), stderr())
  } else {
    rlang::inform(text, class = c(class, "papertable_hint"))
  }
}

# Compares the finished rows, so that no model is read twice
hint_unused <- function(labels, table) {
  unused <- names(labels)[!labels %in% unlist(table@data)]
  if (length(unused) > 0) {
    hint(
      c(i = "Not in any model: {.val {unused}}."),
      class = "papertable_unused_labels"
    )
  }
}

hint_too_small <- function(labels, table) {
  cells <- as.matrix(table@data)
  small <- rowSums(array(grepl("^(<|\\\\>) ", cells), dim(cells))) > 0
  labels <- intersect(labels, cells[small, ])
  if (length(labels) > 0) {
    hint(
      c(
        i = "Too small for the number of decimals: {.val {labels}}.",
        " " = "Use a larger unit before the model, such as income in 1,000 dollars, age in decades, or population in millions."
      ),
      class = "papertable_too_small"
    )
  }
}

# Variables that make a good name for readers: "Country fixed effects"
common_fixed_effects <- c(
  c("country", "region", "state", "province", "county", "district", "city"),
  c("municipality", "village", "neighborhood", "constituency"),
  c("year", "quarter", "month", "week", "day", "date", "decade", "wave"),
  c("person", "individual", "respondent", "household", "family", "cohort"),
  c("school", "university", "class", "teacher", "student"),
  c("firm", "company", "industry", "sector", "occupation", "product"),
  c("party", "election", "interviewer")
)

hint_fixed_effects <- function(rows) {
  rows <- rows[is_fixed_effect(names(rows))]
  parts <- strsplit(tolower(sub("^FE: ", "", names(rows))), "^", fixed = TRUE)
  rows <- rows[!vapply(parts, \(x) all(x %in% common_fixed_effects), NA)]
  if (length(rows) > 0) {
    lines <- sprintf("  %s = \"<name> fixed effects\"", quote_name(names(rows)))
    hint(
      c(
        "!" = "Maybe not a name for readers: {.val {unname(rows)}}.",
        i = "It comes from the variable. To change it:"
      ),
      code = if (length(rows) == 1) {
        sprintf("rows = c(%s)", trimws(lines))
      } else {
        c("rows = c(", paste0(lines, c(rep(",", length(lines) - 1), "")), ")")
      },
      class = "papertable_fixed_effects"
    )
  }
}

hint_label_style <- function(labels) {
  raw <- labels == names(labels) | grepl("[[:alnum:]]_[[:alnum:]]", labels)
  if (any(raw)) {
    raw <- unname(labels[raw])
    hint(
      c(
        "!" = "Not yet a name for readers: {.val {raw}}.",
        i = "Write words, with a capital at the start, such as {.val Political interest}."
      ),
      class = "papertable_label_style"
    )
  }
}

hint_references <- function(name, matches) {
  references <- unique(unlist(lapply(matches, \(x) x$reference)))
  if (length(references) > 1) {
    hint(
      c(
        "!" = "The models have different references for {.val {name}}: {.val {references}}.",
        i = "Their coefficients can't be compared with each other."
      ),
      class = "papertable_references"
    )
  }
}

hint_levels <- function(name, category, match) {
  levels <- levels(category)
  if (identical(levels, c("FALSE", "TRUE"))) {
    return(invisible())
  }
  hint_codes(name, levels)
  if (length(match$reference) == 1) {
    hint_reference(name, category, match$reference)
  }
}

hint_codes <- function(name, levels, where = "before the model") {
  if (all(grepl("^([A-Z]{1,3}|[0-9]{1,3})$", levels))) {
    lines <- sprintf("  <name> = %s", encodeString(levels, quote = "\""))
    lines[-length(lines)] <- paste0(lines[-length(lines)], ",")
    hint(
      c(
        "!" = "The levels of {.val {name}} look like codes: {.val {levels}}.",
        i = "Give them names {where}:"
      ),
      code = mutate_code(name, "fct_recode", lines),
      class = "papertable_codes"
    )
  }
}

# Hardy (1993), Regression with Dummy Variables: the reference should be well
# defined and not too small. She gives no number, 5% is a choice of this package
hint_reference <- function(name, category, reference) {
  share <- table(category) / length(category)
  unclear <- is_unclear(reference)
  if (!unclear && share[[reference]] >= 0.05) {
    return(invisible())
  }
  percent <- scales::percent(share[[reference]], accuracy = 0.1)
  problem <- if (unclear) {
    "The reference for {.val {name}} is not a clear group: {.val {reference}}."
  } else {
    "The reference for {.val {name}} is a small group: {.val {reference}} ({percent} of the data)."
  }
  others <- sort(share[names(share) != reference], decreasing = TRUE)
  others <- utils::head(others[!is_unclear(names(others))], 5)
  others <- sprintf(
    "%s (%s)",
    encodeString(names(others), quote = "\""),
    scales::percent(as.vector(others), accuracy = 0.1)
  )
  hint(
    c(
      "!" = problem,
      i = "Every coefficient is a comparison with it.",
      i = "Which group fits depends on the research question.",
      i = if (length(others) > 0) "The largest others: {others}.",
      i = "Set the reference before the model:"
    ),
    code = mutate_code(name, "fct_relevel", "<reference>"),
    class = "papertable_reference"
  )
}

is_unclear <- function(level) {
  grepl(
    paste0(
      "^(others?|something else|none|don.?t know|dk|refused|refusal|no answer|",
      "missing|unknown|not applicable|n/?a)\\b"
    ),
    level,
    ignore.case = TRUE,
    perl = TRUE
  )
}

hint_no_reference <- function(name, terms, categories) {
  category <- Find(\(x) !is.null(x), lapply(categories, \(x) x[[name]]))
  problem <- if (is.ordered(category)) {
    "{.val {name}} is ordered, so the model has trends instead of a reference."
  } else if (is.null(category)) {
    "{.val {name}} is an interaction, so one label is not enough."
  } else {
    "The coefficients of {.val {name}} are not differences from one reference."
  }
  if (is.ordered(category)) {
    variable <- inner_variable(name)
    fix <- "To compare the levels with a reference, change it before the model:"
    code <- sprintf(
      "mutate(%s = factor(%s, ordered = FALSE))",
      variable,
      variable
    )
  } else {
    fix <- "The rows have the names from the model. Give each one a label:"
    code <- label_code(terms)
  }
  hint(
    c("!" = problem, i = fix),
    code = code,
    class = "papertable_no_reference"
  )
}

# Without its interaction, the coefficient of a level is easy to misread
hint_interactions <- function(labeled, categories, terms) {
  found <- unique(unlist(Map(
    \(category, terms) {
      category <- category[names(category) %in% labeled]
      levels <- unlist(Map(paste0, names(category), lapply(category, levels)))
      pieces <- strsplit(gsub("::", "", terms, fixed = TRUE), ":", fixed = TRUE)
      terms[vapply(pieces, \(x) length(x) > 1 && any(x %in% levels), NA)]
    },
    categories,
    terms
  )))
  covered <- unlist(lapply(labeled, \(label) interaction_terms(label, found)))
  found <- setdiff(found, c(labeled, covered))
  if (length(found) > 0) {
    hint(
      c(
        "!" = "The models have an interaction that is not in the table.",
        i = "Without it, the rows of its variables are easy to misread. Add a label for each part:"
      ),
      code = label_code(found),
      class = "papertable_interaction"
    )
  }
}

hint_panels_controls <- function() {
  hint(
    c(
      "!" = "In a table with several panels, {.arg controls} has no effect.",
      i = "Name the controls in {.arg note} instead."
    ),
    class = "papertable_panels"
  )
}

hint_panels <- function(names) {
  if (length(names) > 0) {
    hint(
      c(
        "!" = "In a table with several panels, one label for {.val {names}} is not enough.",
        i = "Give each level a label, such as {.code regionNorth = \"North\"}."
      ),
      class = "papertable_panels"
    )
  }
}

hint_controls <- function(name, controls, has, titles) {
  unknown <- controls[!Reduce(`|`, has)]
  if (length(unknown) > 0) {
    hint(
      c(
        i = "Not in any model: {.val {unknown}}. So {.val {name}} is not {.val Yes} for any of them."
      ),
      class = "papertable_unused_labels"
    )
    return(invisible())
  }
  some <- vapply(has, \(x) any(x) && !all(x), NA)
  if (!any(some)) {
    return(invisible())
  }
  missing <- Map(
    \(title, x) {
      absent <- controls[!x]
      cli::format_inline("Not in model {.val {title}}: {.val {absent}}.")
    },
    titles[some],
    has[some]
  )
  # Variables that are always in the same models can share a row
  pattern <- vapply(
    seq_along(controls),
    \(i) paste(vapply(has, \(x) x[[i]], NA), collapse = " "),
    ""
  )
  groups <- split(controls, factor(pattern, unique(pattern)))
  rows <- vapply(groups, \(x) paste(deparse(x), collapse = ""), "")
  hint(
    c(
      "!" = "Some models have only a part of {.val {name}}. Their cell stays blank.",
      rlang::set_names(gsub("([{}])", "\\1\\1", unlist(missing)), " "),
      i = "Give each part a row of its own:"
    ),
    code = c(
      "controls = list(",
      paste0("  <name> = ", rows, c(rep(",", length(rows) - 1), "")),
      ")"
    ),
    class = "papertable_controls"
  )
}

# Explains what missing values do to a table, and what to do about them
sample_article <- "https://kleinlennart.github.io/papertable/articles/know-your-sample.html"

# Different samples can be the right choice, so the hint doesn't say which one is
hint_samples <- function(sizes, titles, missing, variables, data, describe) {
  groups <- split(titles, factor(sizes, unique(sizes)))
  groups <- vapply(groups, \(x) cli::format_inline("{.val {x}}"), "")
  sizes <- scales::comma(unique(unname(sizes)))
  sizes <- if (length(sizes) == 1) {
    paste(sizes, "in each, but not the same ones")
  } else {
    paste(sizes, "in", groups, collapse = "; ")
  }
  counts <- utils::head(missing$counts, 5)
  counts <- sprintf("%s (%s)", names(counts), scales::comma(unname(counts)))
  # Taking the logarithm of a negative number also drops rows
  known <- is.null(missing) || missing$explained
  if (describe) {
    hint(
      c(
        "!" = "The models don't use the same observations: {sizes}.",
        i = if (length(counts) > 0) "Values are missing in: {counts}.",
        i = "The table describes everyone who is in at least one of them. For a single model: {.code desc_table(models[1], labels)}."
      ),
      class = "papertable_samples"
    )
    return(invisible())
  }
  hint(
    c(
      "!" = "The models don't use the same observations: {sizes}.",
      i = if (length(counts) > 0) "Values are missing in: {counts}.",
      i = "So a coefficient can also change because of the sample, not only because of the other variables. If different samples are what you want, say why in the text.",
      i = if (known) "To compare the models, fit all of them to the same data:"
    ),
    code = c(
      if (known) drop_na_code(data, variables),
      paste("More:", sample_article)
    ),
    class = "papertable_samples"
  )
}

# What the data is called outside of the model, if that can be known
data_name <- function(data) {
  if (is.symbol(data) && !startsWith(as.character(data), "..")) {
    quote_name(as.character(data))
  } else {
    "<data>"
  }
}

drop_na_code <- function(data, variables) {
  code <- paste(c(data_name(data), quote_name(variables)), collapse = ", ")
  code <- sprintf("model_data <- drop_na(%s)", code)
  strwrap(code, width = 70, exdent = 2)
}

# About the height in points with 11 pt text and \small: 12 for each line, and 4
# between the rows. An A4 page with margins of 2.5 cm has 703, with the title
hint_tall <- function(table, lines) {
  if (any(grepl("{longtblr}", lines, fixed = TRUE))) {
    return(invisible())
  }
  compact <- "rowsep=1pt," %in% lines
  rows <- nrow(table)
  height <- 12 *
    (rows + table@nhead + length(table@notes)) +
    (if (compact) 2 else 4) * (rows - length(rows_below(table)))
  if (height <= 660) {
    return(invisible())
  }
  if (identical(attr(table, "made_by"), "desc_table")) {
    hint(
      c(
        "!" = "The table has {rows} rows and may be too tall for one page.",
        i = if (compact) {
          "Make two tables: one with the numbers, one with the categories."
        } else {
          "It gets shorter with less space between the rows:"
        }
      ),
      code = if (!compact) "desc_table(<your arguments>, compact = TRUE)",
      class = "papertable_tall"
    )
    return(invisible())
  }
  controls <- c(
    "Or with one row for all controls, without a label for each:",
    "  reg_table(<your arguments>, controls = c(<variables>))"
  )
  hint(
    c(
      "!" = "The table has {rows} rows and may be too tall for one page.",
      i = if (compact) {
        "It gets shorter with the standard errors next to the coefficients:"
      } else {
        "It gets shorter with less space between the rows:"
      }
    ),
    code = if (compact) {
      c(
        "reg_table(<your arguments>,",
        "  estimate = \"{estimate}{stars} ({std.error})\", statistic = NULL)",
        controls
      )
    } else {
      c("reg_table(<your arguments>, compact = TRUE)", controls)
    },
    class = "papertable_tall"
  )
}

label_code <- function(terms) {
  sprintf("%s = <label>,", quote_name(terms))
}

# factor(cyl) in the formula is the variable cyl in the data
inner_variable <- function(name) {
  sub(
    "^(?:as[.])?(?:factor|ordered)\\(([^(),]+).*\\)$",
    "\\1",
    name,
    perl = TRUE
  )
}

mutate_code <- function(name, fun, lines) {
  variable <- inner_variable(name)
  value <- if (variable == name) name else sprintf("factor(%s)", variable)
  if (length(lines) == 1) {
    return(sprintf("mutate(%s = %s(%s, %s))", variable, fun, value, lines))
  }
  c(sprintf("mutate(%s = %s(%s,", variable, fun, value), lines, "))")
}

quote_name <- function(name) {
  ifelse(make.names(name) == name, name, encodeString(name, quote = "\""))
}

# Without labels, there is no table yet, but a start to copy
stop_with_labels <- function(models, call = rlang::caller_env()) {
  if (!rlang::is_bare_list(models)) {
    models <- list(models)
  }
  stop_without_labels(suggest_labels(models), "rows", call)
}

stop_without_labels <- function(labels, what, call) {
  text <- cli::format_error(c(
    "{.arg labels} is missing: the names of the {what}.",
    i = if (length(labels) > 0) "Start with these, and change the names:"
  ))
  text <- sub("^.*?(?=`labels`)", "", paste(text, collapse = "\n"), perl = TRUE)
  rlang::abort(
    paste(c(text, if (length(labels) > 0) c("", labels)), collapse = "\n"),
    class = "papertable_no_labels",
    call = call
  )
}

suggest_labels <- function(models, outcome = FALSE) {
  names <- if (outcome) outcome_labels(models)
  notes <- character()
  data <- list()
  for (model in models) {
    estimates <- tryCatch(
      suppressMessages(modelsummary::get_estimates(model)),
      error = \(cnd) NULL
    )
    if ("effect" %in% names(estimates)) {
      estimates <- estimates[estimates$effect != "random", ]
    }
    terms <- setdiff(unique(estimates$term), "(Intercept)")
    data <- c(model_data(model), data)
    categories <- read_categories(model)
    for (variable in names(categories)) {
      contrasts <- model_contrasts(model, variable)
      match <- match_levels(variable, categories[[variable]], terms, contrasts)
      if (!is.null(match)) {
        terms[terms %in% match$terms] <- variable
        notes[[variable]] <- paste0(
          sprintf("  # %d levels", length(match$levels)),
          if (length(match$reference) == 1) ", reference: ",
          match$reference
        )
      }
    }
    if (outcome) {
      terms <- terms[!grepl(":", gsub("::", "", terms, fixed = TRUE))]
    }
    names <- union(names, terms)
  }
  label_lines(names, data, notes)
}

# The outcome has no coefficient, but belongs in a descriptive table
outcome_labels <- function(models) {
  unlist(lapply(models, \(model) {
    tryCatch(deparse1(stats::formula(model)[[2]]), error = \(cnd) NULL)
  }))
}

# All variables of a small data set, and a start for a large one
data_labels <- function(data) {
  names <- names(data)
  shown <- utils::head(names, if (length(names) > 25) 15 else 25)
  is_category <- \(x) is.factor(x) || is.character(x)
  categories <- Filter(is_category, as.list(data)[shown])
  notes <- vapply(
    categories,
    \(x) sprintf("  # %d levels", length(unique(x[!is.na(x)]))),
    ""
  )
  lines <- label_lines(shown, data, notes)
  more <- length(names) - length(shown)
  if (more > 0) {
    lines <- append(
      lines,
      sprintf("  # and %s more: choose what your paper needs", more),
      length(lines) - 1
    )
  }
  lines
}

label_lines <- function(names, data, notes) {
  names <- unique(names)
  if (length(names) == 0) {
    return(character())
  }
  labels <- vapply(names, \(name) start_label(name, data[[name]]), "")
  comma <- ifelse(seq_along(names) < length(names), ",", "")
  lines <- sprintf(
    "  %s = %s%s",
    quote_name(names),
    encodeString(labels, quote = "\""),
    comma
  )
  notes <- ifelse(names %in% names(notes), notes[names], "")
  c("labels <- c(", trimws(paste0(format(lines), notes), "right"), ")")
}

# The label of the variable in the data, or its name as words
start_label <- function(name, x) {
  label <- attr(x, "label", exact = TRUE)
  if (rlang::is_string(label)) {
    return(label)
  }
  if (grepl("(", name, fixed = TRUE)) {
    return(name)
  }
  words <- gsub("([a-z0-9])([A-Z])", "\\1 \\2", name)
  words <- strsplit(gsub("[._ ]+", " ", words), " ", fixed = TRUE)[[1]]
  is_short <- grepl("^[A-Z]{2,}$", words) # GDP stays GDP
  words[!is_short] <- tolower(words[!is_short])
  words <- gsub(":", " \u00d7 ", paste(words, collapse = " "), fixed = TRUE)
  paste0(toupper(substring(words, 1, 1)), substring(words, 2))
}

# For desc_table() ---------------------------------------------------------------

hint_not_in_data <- function(labels, described, samples) {
  known <- unique(unlist(lapply(samples, names)))
  unused <- setdiff(names(labels), c(described, known))
  # A label for region:sex belongs to the regression table
  parts <- gsub("::", "", unused, fixed = TRUE)
  unused <- unused[!grepl(":", parts, fixed = TRUE)]
  if (length(unused) > 0) {
    hint(
      c(i = "Not in the data: {.val {unused}}."),
      class = "papertable_unused_labels"
    )
  }
}

hint_no_kind <- function(name, x) {
  hint(
    c(
      "!" = "{.val {name}} is not in the table: it is {.obj_type_friendly {x}}.",
      i = "Make it a number or a category first, such as a year for a date."
    ),
    class = "papertable_no_kind"
  )
}

hint_outcome <- function(models, labeled) {
  outcomes <- lapply(models, \(model) outcome_names(list(model)))
  without <- Filter(\(x) length(x) > 0 && !any(x %in% labeled), outcomes)
  if (length(without) > 0) {
    names <- unique(vapply(without, \(x) x[[1]], ""))
    hint(
      c(
        "!" = "The outcome is not in the table: {.val {names}}.",
        i = "Readers need it to understand the size of the coefficients. Add to {.arg labels}:"
      ),
      code = label_code(names),
      class = "papertable_outcome"
    )
  }
}

hint_models_only <- function(models, sample) {
  if (length(models) > 1) {
    check_samples(models, describe = TRUE)
  }
  rows <- lapply(models, model_rows)
  all <- unique(unlist(lapply(rows, \(x) x$all)))
  left_out <- length(setdiff(all, row.names(sample)))
  if (left_out > 0) {
    # Models for women and men come from two data sets with the same name
    together <- all(vapply(rows, \(x) length(x$all) == length(all), NA))
    code <- if (together) insight::get_call(models[[1]])$data
    name <- data_name(code)
    hint(
      c(
        i = "{scales::comma(left_out)} of {scales::comma(length(all))} observations {cli::qty(left_out)}{?is/are} in none of the models, because of missing values.",
        i = "To show who is left out, compare the models with the data:"
      ),
      code = sprintf("desc_table(%s, labels, models = <models>)", name),
      class = "papertable_left_out"
    )
  }
}

hint_missing <- function(sample) {
  incomplete <- sum(!stats::complete.cases(sample))
  if (incomplete > 0 && ncol(sample) > 1) {
    complete <- scales::comma(nrow(sample) - incomplete)
    hint(
      c(
        i = "{scales::comma(incomplete)} of {scales::comma(nrow(sample))} observations {cli::qty(incomplete)}{?has/have} a missing value.",
        i = "A model with all of these variables would use {complete}. To compare them with the sample:"
      ),
      code = "desc_table(<data>, labels, models = <models>)",
      class = "papertable_missing"
    )
  }
}

# Tests would find trifles in a large sample. Both limits are a choice of this
# package: 5 percentage points, and 0.1 standard deviations
hint_differences <- function(samples, variables) {
  found <- lapply(names(variables), \(name) {
    a <- samples[[1]][[name]]
    b <- samples[[2]][[name]]
    if (is.null(a) || is.null(b)) {
      return(NULL)
    }
    if (variables[[name]]$kind == "number") {
      from <- summarize(a)
      to <- summarize(b)
      if (isTRUE(abs(to[["mean"]] - from[["mean"]]) > 0.1 * from[["sd"]])) {
        means <- label_number(c(from[["mean"]], to[["mean"]]), 2)
        return(sprintf("%s: mean %s, but %s", name, means[1], means[2]))
      }
      return(NULL)
    }
    levels <- variables[[name]]$levels
    share <- \(x) 100 * vapply(levels, \(l) mean(x == l, na.rm = TRUE), 0)
    from <- share(as.character(a))
    to <- share(as.character(b))
    i <- which.max(abs(to - from))
    if (length(i) == 1 && abs(to[i] - from[i]) > 5) {
      sprintf("%s: %.1f%% %s, but %.1f%%", name, from[i], levels[i], to[i])
    }
  })
  found <- unlist(found)
  if (length(found) > 0) {
    found <- gsub("([{}])", "\\1\\1", found)
    hint(
      c(
        "!" = "The observations in the models differ from the sample:",
        rlang::set_names(paste0(found, " in the models."), " "),
        i = "So the results may not hold for the whole sample. Say in the text who is missing, and why."
      ),
      code = paste("More:", sample_article),
      class = "papertable_differences"
    )
  }
}

hint_weights <- function(models) {
  weights <- unique(unlist(lapply(models, \(model) {
    tryCatch(insight::find_weights(model), error = \(cnd) NULL)
  })))
  weights <- weights[make.names(weights) == weights]
  if (length(weights) > 0) {
    hint(
      c(
        i = "The models have weights, but this table is not weighted: it shows who took part.",
        i = "To describe the population instead, with survey weights:"
      ),
      code = sprintf("weights = %s", encodeString(weights[[1]], quote = "\"")),
      class = "papertable_weights"
    )
  }
}

hint_transformed <- function(names, sample) {
  is_code <- make.names(names) != names & grepl("(", names, fixed = TRUE)
  is_number <- vapply(names, \(name) is.numeric(sample[[name]]), NA)
  names <- names[is_code & is_number]
  if (length(names) > 0) {
    original <- unique(unlist(lapply(names, \(x) all.vars(str2lang(x)))))
    hint(
      c(
        i = "{.val {names}} {?is/are} described as in the model.",
        i = "Readers understand the original unit better. To show it, use {cli::qty(original)}{?this label/these labels} instead:"
      ),
      code = label_code(original),
      class = "papertable_transformed"
    )
  }
}

hint_no_group <- function(by, missing) {
  if (missing > 0) {
    hint(
      c(
        "!" = "{scales::comma(missing)} {cli::qty(missing)}observation{?s} without a value for {.val {by}} {cli::qty(missing)}{?is/are} not in the table."
      ),
      class = "papertable_no_group"
    )
  }
}

hint_different_data <- function(title) {
  hint(
    c(
      "!" = "The models come from different data, so the table describes only the largest one: {.val {title}}.",
      i = "For another model, make a table of its own: {.code desc_table(models[2], labels)}."
    ),
    class = "papertable_different_data"
  )
}

hint_other_data <- function() {
  hint(
    c(
      "!" = "The models don't seem to come from this data, or it has changed since.",
      i = "Compare the models only with the data that they were made from."
    ),
    class = "papertable_different_data"
  )
}

# A page has room for about eight columns of numbers
hint_wide <- function(cells) {
  columns <- sum(vapply(
    cells$blocks,
    \(x) max(NCOL(x$numbers), NCOL(x$categories)),
    0L
  ))
  if (columns > 9) {
    hint(
      c(
        "!" = "The table has {columns} columns of numbers and may be too wide for one page.",
        i = "It gets narrower with {.code total = FALSE}, or with {.code statistics = \"mean\"}."
      ),
      class = "papertable_wide"
    )
  }
}
