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
  if (all(grepl("^([A-Z]{1,3}|[0-9]{1,3})$", levels))) {
    lines <- sprintf("  <name> = %s", encodeString(levels, quote = "\""))
    lines[-length(lines)] <- paste0(lines[-length(lines)], ",")
    hint(
      c(
        "!" = "The levels of {.val {name}} look like codes: {.val {levels}}.",
        i = "Give them names before the model:"
      ),
      code = mutate_code(name, "fct_recode", lines),
      class = "papertable_codes"
    )
  }
  if (length(match$reference) == 1) {
    hint_reference(name, category, match$reference)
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

# Different samples can be the right choice, so the hint doesn't say which one is
hint_samples <- function(sizes, titles, missing, variables, data) {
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
  hint(
    c(
      "!" = "The models don't use the same observations: {sizes}.",
      i = if (length(counts) > 0) "Values are missing in: {counts}.",
      i = "So a coefficient can also change because of the sample, not only because of the other variables. If different samples are what you want, say why in the text.",
      i = if (known) "To compare the models, fit all of them to the same data:"
    ),
    code = if (known) drop_na_code(data, variables),
    class = "papertable_samples"
  )
}

drop_na_code <- function(data, variables) {
  name <- if (is.symbol(data) && !startsWith(as.character(data), "..")) {
    quote_name(as.character(data))
  } else {
    "<data>"
  }
  code <- paste(c(name, quote_name(variables)), collapse = ", ")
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
  labels <- suggest_labels(models)
  text <- cli::format_error(c(
    "{.arg labels} is missing: the names of the rows.",
    i = if (length(labels) > 0) "Start with these, and change the names:"
  ))
  text <- sub("^.*?(?=`labels`)", "", paste(text, collapse = "\n"), perl = TRUE)
  rlang::abort(
    paste(c(text, if (length(labels) > 0) c("", labels)), collapse = "\n"),
    class = "papertable_no_labels",
    call = call
  )
}

suggest_labels <- function(models) {
  names <- character()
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
    names <- union(names, terms)
  }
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
