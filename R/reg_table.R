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
#' | a row for the reference category | `include_reference = TRUE`, and a label for it |
#'
#' Robust and clustered standard errors need the sandwich package.
#'
#' The result is a tinytable, so you can go on with functions such as
#' [tinytable::style_tt()] and [tinytable::group_tt()].
#'
#' # More rows below the coefficients
#'
#' *N* and R² appear by themselves, R² only for models that have one. With
#' `rows`, you add others by their name in modelsummary. Common names are
#' `"FE: country"` for the fixed effects of a fixest model, `"logLik"`,
#' `"aic"`, `"bic"`, and `"adj.r.squared"`. To see all names for a model, run
#' `names(modelsummary::get_gof(model))`.
#'
#' Fixed effects go above *N*, everything else below R².
#'
#' @param models A model, or a list of models. The names of the list are the
#'   column titles. Without names, the columns are (1), (2), and so on. Any
#'   model that modelsummary can read works, such as those from [lm()], [glm()],
#'   or `fixest::feols()`.
#' @param labels The rows of the table, in order: `c(name_in_model = "Name in
#'   the table")`. Coefficients without a label are not shown. If a label is in
#'   none of the models, a message tells you, so you can use the same labels for
#'   all tables and still notice a typo.
#' @param note One or more lines below the table, in Markdown: `*Source:*`
#'   prints in italics.
#' @param rows More rows below the coefficients, written like `labels`:
#'   `c("FE: country" = "Country fixed effects")`.
#' @param digits Number of decimal places. A number that is too small for them
#'   shows as < 0.001, or as > -0.001 if it is negative, and a message names
#'   its row. A larger unit helps, such as income in 1,000 dollars instead of
#'   dollars.
#' @param stars The stars and their significance levels. The line that explains
#'   them follows by itself. `FALSE` turns both off.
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
#' # Confidence intervals instead of standard errors and stars
#' reg_table(models, labels, stars = FALSE, statistic = "conf.int")
#'
#' # Another row for a logit model, which has no R²
#' logit <- glm(am ~ wt, data = mtcars, family = binomial)
#' reg_table(logit, labels["wt"], rows = c(logLik = "Log likelihood"))
#'
#' @examplesIf rlang::is_installed("fixest")
#' # Fixed effects
#' fe <- fixest::feols(mpg ~ wt | cyl, data = mtcars)
#' reg_table(fe, labels["wt"], rows = c("FE: cyl" = "Cylinder fixed effects"))
reg_table <- function(
  models,
  labels,
  note = NULL,
  rows = NULL,
  digits = 3,
  stars = c("*" = .05, "**" = .01, "***" = .001),
  ...
) {
  rlang::check_required(models)
  call <- rlang::current_env()
  check_names(labels, 'labels = c(name_in_model = "Name in the table")')
  if (!is.null(rows)) {
    check_names(rows, 'rows = c("FE: country" = "Country fixed effects")')
  }
  check_digits(digits)
  check_stars(stars)
  dots <- list(...)
  check_dots(dots)

  args <- list(
    models = models,
    coef_map = labels,
    estimate = if (isFALSE(stars)) "{estimate}" else "{estimate}{stars}",
    stars = stars,
    fmt = modelsummary::fmt_statistic(
      p.value = format_p(digits),
      default = format_number(digits)
    ),
    gof_map = fit_rows(rows, digits),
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
  table <- tryCatch(
    do.call(modelsummary::modelsummary, args),
    error = function(cnd) {
      check_labels_match(models, args$coef_map, call)
      cli::cli_abort(
        "{.fn modelsummary::modelsummary} could not make the table.",
        parent = cnd,
        call = call
      )
    }
  )

  inform_unused(c(labels, rows), table)
  inform_too_small(labels, table)
  table |>
    name_fixed_effects(rows) |>
    mark_reference() |>
    tinytable::format_tt(markdown = TRUE) |> # also escapes %, _, < and so on
    tinytable::style_tt(finalize = latex_minus)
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
fit_rows <- function(rows, digits) {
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
  unname(c(extra[fixed], default, extra[!fixed]))
}

is_fixed_effect <- function(names) {
  startsWith(as.character(names), "FE: ")
}

# modelsummary marks fixed effects with an X
name_fixed_effects <- function(table, rows) {
  i <- which(table@data[[1]] %in% rows[is_fixed_effect(names(rows))])
  if (length(i) == 0) {
    return(table)
  }
  tinytable::format_tt(
    table,
    i = i,
    j = seq_len(ncol(table))[-1],
    replace = list("Yes" = "X") # new = old
  )
}

# With include_reference = TRUE, modelsummary writes a hyphen, which Markdown
# reads as a list. The APSA manual (p. 59) has an em dash for empty cells
mark_reference <- function(table) {
  tinytable::format_tt(
    table,
    j = seq_len(ncol(table))[-1],
    replace = list("\u2014" = "-") # new = old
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
