#' Make a regression table
#'
#' `reg_table()` turns one or more regression models into a table that is ready
#' for a paper. It shows the coefficients you name, their standard errors in
#' parentheses, stars for significance, and the number of observations. The
#' style follows the American Political Science Association (APSA).
#'
#' The same table works in a LaTeX paper (see [save_tex()]) and in a Quarto
#' document, as HTML or PDF. In a script or the terminal, it prints as text.
#'
#' In Quarto, print the table in a chunk. Give the chunk a label that starts with
#' `tbl-`, and write the title as `tbl-cap`.
#'
#' # Change the table
#'
#' Everything you add in `...` goes to [modelsummary::modelsummary()] and
#' replaces the default of `reg_table()`. Some common changes:
#'
#' | To get | Add |
#' | --- | --- |
#' | robust standard errors | `vcov = "HC2"` |
#' | clustered standard errors | `vcov = ~country` |
#' | confidence intervals | `statistic = "conf.int"` |
#' | odds ratios for a logit model | `exponentiate = TRUE` |
#'
#' Robust and clustered standard errors need the sandwich package.
#'
#' The result is a tinytable, so you can go on with functions such as
#' [tinytable::style_tt()].
#'
#' # Categorical variables
#'
#' For a variable such as region or education, one label is enough:
#' `region = "Region"`. The table shows a heading with the levels below it. The
#' reference category, which all others are compared with, gets a row of its own
#' with a dash. A variable with two levels takes one row: "Gender: Male (ref.
#' Female)".
#'
#' The levels show as they are in the data, and the first one is the reference.
#' Change both before the model, for example with `fct_recode()` and
#' `fct_relevel()` from the forcats package.
#'
#' Ordered factors, other contrasts, and interactions have no single reference.
#' Their rows show with the names from the model, and a message tells you how to
#' label them.
#'
#' # Hints
#'
#' `reg_table()` tells you when something could confuse readers, such as a small
#' reference category or levels that look like codes, and shows the code that
#' fixes it. These hints never stop the table. While Quarto or R Markdown
#' renders, they appear in the log, not in the document.
#'
#' One hint is about the models themselves. With missing values, each model uses
#' only the observations that have a value for all of its variables. So a model
#' with more variables may use fewer people, and its coefficients can differ for
#' that reason alone. The hint names the variables, and shows how to fit all
#' models to the same data. Models for different groups, such as women and men,
#' have no hint.
#'
#' # Long tables
#'
#' A table with many rows may not fit on one page. `compact = TRUE` puts less
#' space between the rows, and nothing else changes. [save_tex()] tells you when
#' a table is probably too tall.
#'
#' For a short table in the text, show the controls as one row instead of one row
#' for each. Leave them out of `labels`, and name them in `controls`:
#'
#' ```r
#' reg_table(models, labels, controls = c("age", "income"))
#' ```
#'
#' You can also put the standard errors next to the coefficients, in the same
#' row. The columns get wider, so this suits tables with few models:
#'
#' ```r
#' reg_table(
#'   models,
#'   labels,
#'   estimate = "{estimate}{stars} ({std.error})",
#'   statistic = NULL
#' )
#' ```
#'
#' To change the space between the rows in all tables of a LaTeX paper, add this
#' line before `\begin{document}`. It needs the name `talltblr`, the kind of
#' table that `reg_table()` makes:
#'
#' ```latex
#' \SetTblrInner[talltblr]{rowsep=1pt}
#' ```
#'
#' # More rows below the coefficients
#'
#' *N* and R² appear by themselves, R² only for models that have one. With
#' `rows`, you add others by their name in modelsummary. Common names are
#' `"logLik"`, `"aic"`, `"bic"`, and `"adj.r.squared"`. To see all names for a model, run
#' `names(modelsummary::get_gof(model))`.
#'
#' The fixed effects of a fixest model also appear by themselves, above *N*:
#' "Country fixed effects: Yes" for `feols(y ~ x | country)`. The name comes from
#' the variable. If it is not a common one, such as `cty_id`, a message shows how
#' to change it: `rows = c("FE: cty_id" = "Country fixed effects")`.
#'
#' @param models A model, or a list of models. The names of the list are the
#'   column titles. Without names, the columns are (1), (2), and so on. Any
#'   model that modelsummary can read works, such as those from [lm()], [glm()],
#'   or `fixest::feols()`.
#' @param labels The rows of the table, in order: `c(name_in_model = "Name in
#'   the table")`. For a categorical variable, use the name of the variable.
#'   Coefficients without a label are not shown. If a label is in none of the
#'   models, a message tells you, so you can use the same labels for all tables
#'   and still notice a typo. Without `labels`, `reg_table()` stops and suggests
#'   some to copy.
#' @param note One or more lines below the table, in Markdown: `*Source:*`
#'   prints in italics.
#' @param rows More rows below the coefficients, written like `labels`:
#'   `c(aic = "AIC")`.
#' @param digits Number of decimal places. A number that is too small for them
#'   shows as < 0.001, or as > -0.001 if it is negative, and a message names
#'   its row. A larger unit helps, such as income in 1,000 dollars, age in
#'   decades, or population in millions.
#' @param stars The stars and their significance levels. The line that explains
#'   them follows by itself. `FALSE` turns both off.
#' @param include_reference Show a row for the reference category? With `FALSE`,
#'   the heading names it instead: "Region (reference: North)".
#' @param controls Variables to sum up in one row, such as `c("age", "income")`.
#'   The row "Controls" says Yes for each model that has all of them. For several
#'   rows with their own names, use a list: `list("Demographic controls" =
#'   c("age", "gender"), "Region controls" = "region")`.
#' @param compact Less space between the rows? This helps a long table fit on
#'   one page.
#' @param ... More arguments for [modelsummary::modelsummary()], all except
#'   `output`.
#'
#' @returns A tinytable.
#' @seealso [save_tex()] to save the table for a LaTeX paper.
#' @export
#' @examples
#' models <- list(
#'   "(1)" = lm(mpg ~ wt, data = mtcars),
#'   "(2)" = lm(mpg ~ wt + hp, data = mtcars)
#' )
#' labels <- c(wt = "Weight (1,000 lbs)", hp = "Horsepower")
#'
#' reg_table(
#'   models,
#'   labels,
#'   note = c("*Source:* Motor Trend, 1974.", "*Note:* OLS.")
#' )
#'
#' # A categorical variable needs one label
#' flowers <- lm(Sepal.Length ~ Species + Petal.Width, data = iris)
#' reg_table(flowers, c(Species = "Species", Petal.Width = "Petal width (cm)"))
#'
#' # One row for the controls
#' reg_table(models, labels["wt"], controls = "hp")
#'
#' # Confidence intervals instead of standard errors and stars
#' reg_table(models, labels, stars = FALSE, statistic = "conf.int")
#'
#' # Another row for a logit model, which has no R²
#' logit <- glm(am ~ wt, data = mtcars, family = binomial)
#' reg_table(logit, labels["wt"], rows = c(logLik = "Log likelihood"))
#'
#' @examplesIf rlang::is_installed("fixest")
#' # Fixed effects have rows of their own: trade between countries of the EU
#' trade <- transform(fixest::trade, country = Destination, year = Year)
#' fe <- fixest::feols(
#'   log(Euros) ~ log(dist_km) | country + year,
#'   data = trade
#' )
#' reg_table(fe, c("log(dist_km)" = "Distance in km (log)"))
reg_table <- function(
  models,
  labels,
  note = NULL,
  rows = NULL,
  digits = 3,
  stars = c("*" = 0.05, "**" = 0.01, "***" = 0.001),
  include_reference = TRUE,
  controls = NULL,
  compact = FALSE,
  ...
) {
  rlang::check_required(models)
  call <- rlang::current_env()
  if (missing(labels)) {
    stop_with_labels(models, call)
  }
  check_names(labels, 'labels = c(name_in_model = "Name in the table")')
  if (!is.null(rows)) {
    check_names(rows, 'rows = c(aic = "AIC")')
  }
  check_digits(digits)
  check_stars(stars)
  if (!rlang::is_bool(include_reference)) {
    cli::cli_abort(
      "{.arg include_reference} must be {.code TRUE} or {.code FALSE}."
    )
  }
  controls <- as_controls(controls)
  if (!rlang::is_bool(compact)) {
    cli::cli_abort("{.arg compact} must be {.code TRUE} or {.code FALSE}.")
  }
  dots <- list(...)
  check_dots(dots)
  all_rows <- c(rows, fixed_effects(models, except = names(rows)))

  args <- list(
    models = models,
    coef_map = labels,
    estimate = if (isFALSE(stars)) "{estimate}" else "{estimate}{stars}",
    stars = stars,
    fmt = modelsummary::fmt_statistic(
      p.value = format_p(digits),
      default = format_number(digits)
    ),
    gof_map = fit_rows(all_rows, names(controls), digits),
    escape = FALSE, # left to format_tt()
    output = "tinytable"
  )
  args[names(dots)] <- dots
  if (!"notes" %in% names(dots)) {
    shows_stars <- any(grepl("{stars}", unlist(args$estimate), fixed = TRUE))
    args$notes <- as.list(c(note, if (shows_stars) stars_note(stars)))
  }

  # In a Quarto PDF, modelsummary would write \num{0.066}, and format_tt() would
  # print that as text
  old <- options(modelsummary_format_numeric_latex = "plain")
  on.exit(options(old))
  categories <- if (!"coef_map" %in% names(dots)) {
    find_categories(models, labels)
  }
  if (!is.null(controls) && has_panels(models)) {
    hint_panels_controls()
    controls <- NULL
  }
  new <- list(single = labels)
  table <- tryCatch(
    {
      if (!is.null(categories) || !is.null(controls)) {
        args$models <- extract_results(args)
        args[c("vcov", "gof_function")] <- NULL # already in the results
      }
      if (!is.null(controls)) {
        args$models <- add_controls(args$models, models, controls)
      }
      if (!is.null(categories)) {
        added <- add_categories(
          args$models,
          models,
          categories,
          labels,
          include_reference
        )
        new <- added$rows
        args$models <- added$results
        args$coef_map <- new$coef_map
        args$include_reference <- TRUE # turns the added rows into a dash
      }
      do.call(modelsummary::modelsummary, args)
    },
    error = function(cnd) {
      check_labels_match(args$models, args$coef_map, labels, call)
      cli::cli_abort(
        "{.fn modelsummary::modelsummary} could not make the table.",
        parent = cnd,
        call = call
      )
    }
  )

  check_samples(models)
  hint_label_style(labels)
  # One set of labels can serve desc_table() too, which shows the outcome
  unused <- new$single[!names(new$single) %in% outcome_names(models)]
  if (has_panels(models)) {
    unused <- unused[!names(unused) %in% category_names(models)] # hint_panels()
  }
  hint_unused(c(unused, rows), table)
  if (!"gof_map" %in% names(dots)) {
    hint_fixed_effects(all_rows[setdiff(names(all_rows), names(rows))])
  }
  hint_too_small(c(labels, names(new$text)), table)
  yes <- c(names(controls), all_rows[is_fixed_effect(names(all_rows))])
  table <- write_yes(table, yes)
  if (!is.null(categories)) {
    table <- show_categories(table, new)
  }
  table |>
    space_rows(compact) |>
    tinytable::format_tt(markdown = TRUE) |> # also escapes %, _, < and so on
    tinytable::style_tt(finalize = latex_minus)
}

# Reads each model once: the numbers, standard errors, and measures of fit
extract_results <- function(args) {
  args$output <- "modelsummary_list"
  results <- do.call(modelsummary::modelsummary, args)
  if (inherits(results, "modelsummary_list")) {
    results <- list(results)
    names(results) <- if (rlang::is_bare_list(args$models)) names(args$models)
  }
  results
}

format_number <- function(digits) {
  function(x) {
    out <- label_number(x, digits)
    # 0.000 would be wrong. In Markdown, a > at the start needs the backslash
    lost <- x != 0 & !grepl("[1-9]", out)
    smallest <- label_number(10^-digits, digits)
    out[which(lost & x > 0)] <- paste("<", smallest)
    out[which(lost & x < 0)] <- paste0("\\> \u2212", smallest)
    out
  }
}

label_number <- function(x, digits) {
  scales::number(
    x,
    accuracy = 10^-digits,
    big.mark = ",",
    style_negative = "minus" # a real minus, not a hyphen
  )
}

# As in the line for the stars: no zero before the point
format_p <- function(digits) {
  digits <- max(digits, 3)
  function(x) {
    smallest <- 10^-digits
    out <- sub("^0", "", label_number(x, digits))
    small <- which(x < smallest)
    out[small] <- paste0("< ", sub("^0", "", label_number(smallest, digits)))
    out
  }
}

# Below the coefficients, modelsummary shows only the rows named here
fit_rows <- function(rows, controls, digits) {
  format_fit <- function(x) {
    whole <- isTRUE(all(x == round(x)))
    format_number(if (whole) 0 else digits)(x)
  }
  extra <- Map(
    \(name, label) list(raw = name, clean = label, fmt = format_fit),
    names(rows),
    rows
  )
  default <- list(
    nobs = list(raw = "nobs", clean = "*N*", fmt = format_number(0)),
    r.squared = list(
      raw = "r.squared",
      clean = "R\u00b2",
      fmt = format_number(2)
    )
  )
  default <- default[setdiff(names(default), names(rows))]
  fixed <- is_fixed_effect(names(rows))
  controls <- lapply(
    controls,
    \(name) list(raw = control_id(name), clean = name, fmt = NULL)
  )
  unname(c(controls, extra[fixed], default, extra[!fixed]))
}

# Names for the fixed effects of fixest models: "FE: country" is what
# modelsummary calls them, and "Country fixed effects" what readers see
fixed_effects <- function(models, except = NULL) {
  names <- unique(fixed_effect_names(models))
  labels <- vapply(
    gsub("^", ":", names, fixed = TRUE), # country^year
    \(name) paste(start_label(name, NULL), "fixed effects"),
    ""
  )
  labels <- rlang::set_names(labels, sprintf("FE: %s", names))
  labels[setdiff(names(labels), except)]
}

fixed_effect_names <- function(models) {
  if (inherits(models, "fixest")) {
    return(models$fixef_vars)
  }
  if (rlang::is_bare_list(models) || inherits(models, "fixest_multi")) {
    unlist(lapply(as.list(models), fixed_effect_names))
  }
}

is_fixed_effect <- function(names) {
  startsWith(as.character(names), "FE: ")
}

# modelsummary marks fixed effects with an X, and so does add_controls()
write_yes <- function(table, rows) {
  i <- which(table@data[[1]] %in% rows)
  if (length(i) == 0) {
    return(table)
  }
  tinytable::format_tt(
    table,
    i = setdiff(seq_len(nrow(table)), table@group_index_i)[i],
    j = seq_len(ncol(table))[-1],
    replace = list("Yes" = "X") # new = old
  )
}

stars_note <- function(stars) {
  stars <- sort(stars, decreasing = TRUE)
  signs <- gsub("([[:punct:]])", "\\\\\\1", names(stars)) # * is italic in Markdown
  levels <- sub("^0", "", format(stars, drop0trailing = TRUE, trim = TRUE))
  paste0(
    paste0(signs, " *p* < ", trimws(levels), collapse = "; "),
    " (two-tailed)"
  )
}

# A standard error sits close to its coefficient, with more space before the next
# one. tinytable has no space for single rows in LaTeX, only for all of them
space_rows <- function(table, compact) {
  if (compact) {
    # tinytable::tt() has a height for this, but modelsummary doesn't pass it on
    table <- table |>
      tinytable::theme_latex(inner = "rowsep=1pt") |>
      tinytable::style_tt(
        html_css = "padding-top: 0.1em; padding-bottom: 0.1em"
      )
  }
  below <- rows_below(table)
  if (length(below) == 0) {
    return(table)
  }
  rows <- setdiff(seq_len(nrow(table)), table@group_index_i)
  # A cell keeps only the last CSS, so the compact space is written again
  css <- if (compact) {
    c(
      "padding-top: 0.1em; padding-bottom: 0",
      "padding-top: 0; padding-bottom: 0.1em"
    )
  } else {
    c("padding-bottom: 0", "padding-top: 0")
  }
  table |>
    tinytable::style_tt(i = rows[below - 1], html_css = css[[1]]) |>
    tinytable::style_tt(i = rows[below], html_css = css[[2]]) |>
    tinytable::style_tt(finalize = latex_pairs)
}

# The rows without a name belong to the coefficient above
rows_below <- function(table) {
  setdiff(which(table@data[[1]] == ""), 1)
}

latex_pairs <- function(table) {
  if (identical(table@output, "latex")) {
    below <- rows_below(table)
    row <- \(i) paste(table@index_body[i] + table@nhead, collapse = ",")
    space <- c(
      sprintf("row{%s}={belowsep=0pt},", row(below - 1)),
      sprintf("row{%s}={abovesep=0pt},", row(below))
    )
    end <- "}                     %% tabularray inner close"
    table@table_string <- sub(
      end,
      paste(c(space, end), collapse = "\n"),
      table@table_string,
      fixed = TRUE
    )
  }
  table
}

# pdfLaTeX stops at the Unicode minus. Every LaTeX engine reads $-$
latex_minus <- function(table) {
  if (identical(table@output, "latex")) {
    table@table_string <- gsub(
      "\u2212",
      "$-$",
      table@table_string,
      fixed = TRUE
    )
  }
  table
}
