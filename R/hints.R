# Hints never stop the table. While Quarto or R Markdown renders, they go to the
# log: whoever writes the paper sees them, whoever reads it doesn't.
#
# The parts are text for cli, or a code_block() to copy. In the text, names of
# variables are {.var} and values {.val}. The first line names the problem
hint <- function(id, ..., env = rlang::caller_env()) {
  id <- rlang::arg_match0(id, hint_ids)
  parts <- Filter(Negate(is.null), list(...))
  link <- cli::style_hyperlink(id, paste0(hints_article, "#", id))
  parts[[1]][[1]] <- paste(parts[[1]][[1]], cli::col_grey("[", link, "]"))
  text <- lapply(parts, \(part) {
    if (inherits(part, "papertable_code")) {
      c("", paste0("  ", highlight_code(part)), "")
    } else {
      cli::format_message(part, .envir = env)
    }
  })
  text <- paste(unlist(text), collapse = "\n")
  if (isTRUE(getOption("knitr.in.progress"))) {
    chunk <- knitr::opts_current$get("label")
    where <- if (!is.null(chunk)) sprintf("In chunk \"%s\":", chunk)
    writeLines(c(where, cli::ansi_strip(text)), stderr())
  } else {
    class <- paste0("papertable_", gsub("-", "_", id, fixed = TRUE))
    rlang::inform(text, class = c(class, "papertable_hint"))
  }
}

# What the reader has to fill in is written <like this>, which R refuses to run
code_block <- function(...) {
  code <- c(...)
  if (length(code) > 0) structure(code, class = "papertable_code")
}

# cli can't color code that R can't read, so other names stand in for the gaps
highlight_code <- function(code) {
  code <- unclass(code)
  if (cli::num_ansi_colors() == 1) {
    return(code)
  }
  gaps <- unique(unlist(regmatches(code, gregexpr("<[a-z][a-z ]*>", code))))
  names <- sprintf(".gap%d.", seq_along(gaps))
  for (i in seq_along(gaps)) {
    code <- gsub(gaps[[i]], names[[i]], code, fixed = TRUE)
  }
  code <- if (is_code(code)) {
    cli::code_highlight(code)
  } else {
    # Lines for the inside of c()
    inside <- cli::code_highlight(c("c(", code, "NULL)"))
    inside[seq_along(code) + 1]
  }
  for (i in seq_along(gaps)) {
    gap <- cli::style_bold(cli::col_yellow(gaps[[i]]))
    code <- gsub(names[[i]], gap, code, fixed = TRUE)
  }
  code
}

is_code <- function(x) {
  tryCatch(is.expression(parse(text = x)), error = \(cnd) FALSE)
}

# One for each problem, like the rules of a linter. Links and other people's code
# rely on them, so don't change one without a reason
hint_ids <- c(
  # Labels
  c("unused-label", "raw-label", "rounds-to-zero"),
  # Categories
  c("level-codes", "small-reference", "unclear-reference"),
  c("different-references", "ordered-factor", "no-reference"),
  c("missing-interaction", "interaction-label"),
  # Models
  c("different-samples", "partial-controls", "unused-control"),
  c("fixed-effect-name", "panel-categories", "panel-controls"),
  # Sample
  c("missing-values", "missing-group", "unsupported-type", "missing-outcome"),
  c("left-out-observations", "different-people", "transformed-variable"),
  c("unweighted-table", "different-data", "wrong-data"),
  # Size
  c("table-too-tall", "table-too-wide")
)

# Shows an example for each of them
hints_article <- "https://kleinlennart.github.io/papertable/articles/hints.html"

# Compares the finished rows, so that no model is read twice
hint_unused <- function(labels, table) {
  unused <- names(labels)[!labels %in% unlist(table@data)]
  if (length(unused) > 0) {
    hint(
      "unused-label",
      c(i = "Not in any model: {.var {unused}}.")
    )
  }
}

hint_too_small <- function(labels, table) {
  cells <- as.matrix(table@data)
  small <- rowSums(array(grepl("^(<|\\\\>) ", cells), dim(cells))) > 0
  labels <- intersect(labels, cells[small, ])
  if (length(labels) > 0) {
    hint(
      "rounds-to-zero",
      c(
        i = "Too small for the number of decimals: {.val {labels}}.",
        " " = "Use a larger unit before the model, such as income in 1,000 dollars, age in decades, or population in millions."
      )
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
      "fixed-effect-name",
      c(
        "!" = "Maybe not a name for readers: {.val {unname(rows)}}.",
        i = "It comes from the variable. To change it:"
      ),
      code_block(
        if (length(rows) == 1) {
          sprintf("rows = c(%s)", trimws(lines))
        } else {
          c("rows = c(", paste0(lines, c(rep(",", length(lines) - 1), "")), ")")
        }
      )
    )
  }
}

hint_label_style <- function(labels) {
  raw <- labels == names(labels) | grepl("[[:alnum:]]_[[:alnum:]]", labels)
  if (any(raw)) {
    raw <- unname(labels[raw])
    hint(
      "raw-label",
      c(
        "!" = "Not yet a name for readers: {.val {raw}}.",
        i = "Write words, with a capital at the start, such as {.val Political interest}."
      )
    )
  }
}

hint_references <- function(name, matches) {
  references <- unique(unlist(lapply(matches, \(x) x$reference)))
  if (length(references) > 1) {
    hint(
      "different-references",
      c(
        "!" = "The models have different references for {.var {name}}: {.val {references}}.",
        i = "Their coefficients can't be compared with each other."
      )
    )
  }
}

hint_levels <- function(name, category, match, data) {
  levels <- levels(category)
  if (identical(levels, c("FALSE", "TRUE"))) {
    return(invisible())
  }
  hint_codes(name, levels, data)
  if (length(match$reference) == 1) {
    hint_reference(name, category, match$reference, data)
  }
}

hint_codes <- function(name, levels, data, in_model = TRUE) {
  if (all(grepl("^([A-Z]{1,3}|[0-9]{1,3})$", levels))) {
    lines <- sprintf("  <name> = %s", encodeString(levels, quote = "\""))
    lines[-length(lines)] <- paste0(lines[-length(lines)], ",")
    hint(
      "level-codes",
      c(
        "!" = "The levels of {.var {name}} look like codes: {.val {levels}}.",
        i = if (in_model) {
          "Give them names, and fit the model again:"
        } else {
          "Give them names in the data:"
        }
      ),
      code_block(mutate_code(data, name, "fct_recode", lines))
    )
  }
}

# Hardy (1993), Regression with Dummy Variables: the reference should be well
# defined and not too small. She gives no number, 5% is a choice of this package
hint_reference <- function(name, category, reference, data) {
  share <- table(category) / length(category)
  unclear <- is_unclear(reference)
  if (!unclear && share[[reference]] >= 0.05) {
    return(invisible())
  }
  percent <- scales::percent(share[[reference]], accuracy = 0.1)
  problem <- if (unclear) {
    "The reference for {.var {name}} is not a clear group: {.val {reference}}."
  } else {
    "The reference for {.var {name}} is a small group: {.val {reference}} ({percent} of the data)."
  }
  others <- sort(share[names(share) != reference], decreasing = TRUE)
  others <- utils::head(others[!is_unclear(names(others))], 5)
  others <- sprintf(
    "%s (%s)",
    encodeString(names(others), quote = "\""),
    scales::percent(as.vector(others), accuracy = 0.1)
  )
  hint(
    if (unclear) "unclear-reference" else "small-reference",
    c(
      "!" = problem,
      i = "Every coefficient is a comparison with it.",
      i = "Which group fits depends on the research question.",
      i = if (length(others) > 0) "The largest others: {others}.",
      i = "Set the reference, and fit the model again:"
    ),
    code_block(mutate_code(data, name, "fct_relevel", "<reference>"))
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

hint_no_reference <- function(name, terms, categories, data) {
  category <- Find(\(x) !is.null(x), lapply(categories, \(x) x[[name]]))
  id <- if (is.ordered(category)) {
    "ordered-factor"
  } else if (is.null(category)) {
    "interaction-label"
  } else {
    "no-reference"
  }
  problem <- if (is.ordered(category)) {
    "{.var {name}} is ordered, so the model has trends instead of a reference."
  } else if (is.null(category)) {
    "{.var {name}} is an interaction, so one label is not enough."
  } else {
    "The coefficients of {.var {name}} are not differences from one reference."
  }
  if (is.ordered(category)) {
    variable <- inner_variable(name)
    fix <- "To compare the levels with a reference, change it, and fit the model again:"
    code <- sprintf(
      "mutate(%s = factor(%s, ordered = FALSE))",
      variable,
      variable
    )
    code <- change_data(data, code)
  } else {
    fix <- "The rows have the names from the model. Give each one a label in {.arg labels}:"
    code <- label_code(terms)
  }
  hint(
    id,
    c("!" = problem, i = fix),
    code_block(code)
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
      "missing-interaction",
      c(
        "!" = "The models have an interaction that is not in the table.",
        i = "Without it, the rows of its variables are easy to misread. Add to {.arg labels}:"
      ),
      code_block(label_code(found))
    )
  }
}

hint_panels_controls <- function() {
  hint(
    "panel-controls",
    c(
      "!" = "In a table with several panels, {.arg controls} has no effect.",
      i = "Name the controls in {.arg note} instead."
    )
  )
}

hint_panels <- function(names) {
  if (length(names) > 0) {
    hint(
      "panel-categories",
      c(
        "!" = "In a table with several panels, one label for {.var {names}} is not enough.",
        i = "Give each level a label, such as {.code regionNorth = \"North\"}."
      )
    )
  }
}

hint_controls <- function(name, controls, has, titles) {
  unknown <- controls[!Reduce(`|`, has)]
  if (length(unknown) > 0) {
    hint(
      "unused-control",
      c(
        i = "Not in any model: {.var {unknown}}. So {.val {name}} is not {.val Yes} for any of them."
      )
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
      cli::format_inline("Not in model {.val {title}}: {.var {absent}}.")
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
    "partial-controls",
    c(
      "!" = "Some models have only a part of {.val {name}}. Their cell stays blank.",
      rlang::set_names(gsub("([{}])", "\\1\\1", unlist(missing)), " "),
      i = "Give each part a row of its own:"
    ),
    code_block(c(
      "controls = list(",
      paste0("  <name> = ", rows, c(rep(",", length(rows) - 1), "")),
      ")"
    ))
  )
}

# Explains what missing values do to a table, and what to do about them
sample_article <- c(
  "Know your sample" = "https://kleinlennart.github.io/papertable/articles/know-your-sample.html"
)

# A terminal that can't show links shows the address
read_more <- function(article) {
  sprintf("Read more: {.href [%s](%s)}", names(article), article)
}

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
  counts <- sprintf("`%s` (%s)", names(counts), scales::comma(unname(counts)))
  # Taking the logarithm of a negative number also drops rows
  known <- is.null(missing) || missing$explained
  if (describe) {
    hint(
      "different-samples",
      c(
        "!" = "The models don't use the same observations: {sizes}.",
        i = if (length(counts) > 0) "Values are missing in: {counts}.",
        i = "The table describes everyone who is in at least one of them. For a single model: {.code desc_table(models[1], labels)}."
      )
    )
    return(invisible())
  }
  hint(
    "different-samples",
    c(
      "!" = "The models don't use the same observations: {sizes}.",
      i = if (length(counts) > 0) "Values are missing in: {counts}.",
      i = "So a coefficient can also change because of the sample, not only because of the other variables. If different samples are what you want, say why in the text.",
      i = if (known) "To compare the models, fit all of them to the same data:"
    ),
    code_block(if (known) drop_na_code(data, variables)),
    c(i = read_more(sample_article))
  )
}

# What the data is called outside of the model, if that can be known
data_name <- function(data) {
  if (!is.symbol(data) || startsWith(as.character(data), "..")) {
    return("<data>")
  }
  name <- as.character(data)
  if (make.names(name) == name) name else sprintf("`%s`", name)
}

data_of <- function(model) {
  tryCatch(insight::get_call(model)$data, error = \(cnd) NULL)
}

# Code that changes the data. Data from a package needs a name of its own
change_data <- function(data, lines) {
  name <- data_name(data)
  from <- if (rlang::is_call(data, "::")) deparse1(data) else name
  c(sprintf("%s <- %s |>", name, from), paste0("  ", lines))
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
      "table-too-tall",
      c(
        "!" = "The table has {rows} rows and may be too tall for one page.",
        i = if (compact) {
          "Make two tables: one with the numbers, one with the categories."
        } else {
          "It gets shorter with less space between the rows:"
        }
      ),
      code_block(if (!compact) "desc_table(<your arguments>, compact = TRUE)")
    )
    return(invisible())
  }
  hint(
    "table-too-tall",
    c(
      "!" = "The table has {rows} rows and may be too tall for one page.",
      i = if (compact) {
        "It gets shorter with the standard errors next to the coefficients:"
      } else {
        "It gets shorter with less space between the rows:"
      }
    ),
    code_block(
      if (compact) {
        c(
          "reg_table(<your arguments>,",
          "  estimate = \"{estimate}{stars} ({std.error})\", statistic = NULL)"
        )
      } else {
        "reg_table(<your arguments>, compact = TRUE)"
      }
    ),
    c(i = "Or with one row for all controls, without a label for each:"),
    code_block("reg_table(<your arguments>, controls = c(<variables>))")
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

mutate_code <- function(data, name, fun, lines) {
  variable <- inner_variable(name)
  value <- if (variable == name) name else sprintf("factor(%s)", variable)
  code <- if (length(lines) == 1) {
    sprintf("mutate(%s = %s(%s, %s))", variable, fun, value, lines)
  } else {
    c(sprintf("mutate(%s = %s(%s,", variable, fun, value), lines, "))")
  }
  change_data(data, code)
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
    paste(
      c(text, if (length(labels) > 0) c("", highlight_code(labels))),
      collapse = "\n"
    ),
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
      "unused-label",
      c(i = "Not in the data: {.var {unused}}.")
    )
  }
}

hint_no_kind <- function(name, x) {
  hint(
    "unsupported-type",
    c(
      "!" = "{.var {name}} is not in the table: it is {.obj_type_friendly {x}}.",
      i = "Make it a number or a category first, such as a year for a date."
    )
  )
}

hint_outcome <- function(models, labeled) {
  outcomes <- lapply(models, \(model) outcome_names(list(model)))
  without <- Filter(\(x) length(x) > 0 && !any(x %in% labeled), outcomes)
  if (length(without) > 0) {
    names <- unique(vapply(without, \(x) x[[1]], ""))
    hint(
      "missing-outcome",
      c(
        "!" = "The outcome is not in the table: {.var {names}}.",
        i = "Readers need it to understand the size of the coefficients. Add to {.arg labels}:"
      ),
      code_block(label_code(names))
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
      "left-out-observations",
      c(
        i = "{scales::comma(left_out)} of {scales::comma(length(all))} observations {cli::qty(left_out)}{?is/are} in none of the models, because of missing values.",
        i = "To show who is left out, compare the models with the data:"
      ),
      code_block(sprintf("desc_table(%s, labels, models = <models>)", name))
    )
  }
}

hint_missing <- function(sample, data) {
  incomplete <- sum(!stats::complete.cases(sample))
  if (incomplete > 0 && ncol(sample) > 1) {
    complete <- scales::comma(nrow(sample) - incomplete)
    hint(
      "missing-values",
      c(
        i = "{scales::comma(incomplete)} of {scales::comma(nrow(sample))} observations {cli::qty(incomplete)}{?has/have} a missing value.",
        i = "A model with all of these variables would use {complete}. To compare them with the sample:"
      ),
      code_block(
        sprintf("desc_table(%s, labels, models = <models>)", data_name(data))
      )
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
      "different-people",
      c(
        "!" = "The observations in the models differ from the sample:",
        rlang::set_names(paste0(found, " in the models."), " "),
        i = "So the results may not hold for the whole sample. Say in the text who is missing, and why."
      ),
      c(i = read_more(sample_article))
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
      "unweighted-table",
      c(
        i = "The models have weights, but this table is not weighted: it shows who took part.",
        i = "To describe the population instead, with survey weights:"
      ),
      code_block(sprintf(
        "weights = %s",
        encodeString(weights[[1]], quote = "\"")
      ))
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
      "transformed-variable",
      c(
        i = "{.var {names}} {?is/are} described as in the model.",
        i = "Readers understand the original unit better. To show it, use {cli::qty(original)}{?this label/these labels} instead:"
      ),
      code_block(label_code(original))
    )
  }
}

hint_no_group <- function(by, missing) {
  if (missing > 0) {
    hint(
      "missing-group",
      c(
        "!" = "{scales::comma(missing)} {cli::qty(missing)}observation{?s} without a value for {.var {by}} {cli::qty(missing)}{?is/are} not in the table."
      )
    )
  }
}

hint_different_data <- function(title) {
  hint(
    "different-data",
    c(
      "!" = "The models come from different data, so the table describes only the largest one: {.val {title}}.",
      i = "For another model, make a table of its own: {.code desc_table(models[2], labels)}."
    )
  )
}

hint_other_data <- function() {
  hint(
    "wrong-data",
    c(
      "!" = "The models don't seem to come from this data, or it has changed since.",
      i = "Compare the models only with the data that they were made from."
    )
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
      "table-too-wide",
      c(
        "!" = "The table has {columns} columns of numbers and may be too wide for one page.",
        i = "It gets narrower with {.code total = FALSE}, or with {.code statistics = \"mean\"}."
      )
    )
  }
}
