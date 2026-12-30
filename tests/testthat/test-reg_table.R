test_that("the table looks right as text and in LaTeX", {
  table <- cars_table(
    note = c("*Source:* Motor Trend.", "*Note:* OLS, 95% CI.")
  )
  expect_snapshot(print(table, output = "markdown"))
  expect_snapshot(latex(table))
})

test_that("LaTeX gets a minus every engine reads, HTML the real one", {
  table <- cars_table()
  expect_no_match(tinytable::save_tt(table, "latex"), "\u2212")
  expect_match(tinytable::save_tt(table, "latex"), "$-$5.344***", fixed = TRUE)
  expect_match(
    tinytable::save_tt(table, "html"),
    "\u22125.344***",
    fixed = TRUE
  )
})

test_that("digits and stars change the numbers and the note", {
  expect_snapshot(latex(cars_table(
    digits = 1,
    stars = c("+" = 0.1, "*" = 0.05)
  )))
  expect_snapshot(latex(cars_table(stars = FALSE)))
})

test_that("numbers that are too small never show as zero", {
  x <- c(0.0004, -0.000012, 0.00096, 0.04, 0, -1234.5, NA)
  expect_equal(
    format_number(3)(x),
    c(
      "< 0.001",
      "\\> \u22120.001",
      "0.001",
      "0.040",
      "0.000",
      "\u22121,234.500",
      NA
    )
  )
})

test_that("a message names coefficients that are too small", {
  data <- transform(mtcars, disp = disp * 16387)
  model <- lm(mpg ~ disp + wt, data)
  labels <- c(disp = "Displacement (mm\u00b3)", wt = "Weight")
  expect_snapshot({
    table <- reg_table(model, labels)
    print(table, output = "markdown")
  })
  expect_match(
    tinytable::save_tt(table, "html"),
    "&gt; \u22120.001",
    fixed = TRUE
  )
  expect_match(
    tinytable::save_tt(table, "latex"),
    "\\textgreater{} $-$0.001",
    fixed = TRUE
  )
  suppressMessages(
    table <- reg_table(model, labels, statistic = c("conf.int", "p.value"))
  )
  expect_snapshot(latex(table))
})

test_that("p-values follow the style of the note", {
  p <- c(0.0123, 1e-20, 0, 0.5, 1, NA)
  expect_equal(
    format_p(3)(p),
    c(".012", "< .001", "< .001", ".500", "1.000", NA)
  )
  expect_equal(format_p(1)(p[1]), ".012")
})

test_that("arguments in ... replace the defaults", {
  html <- \(...) tinytable::save_tt(cars_table(...), "html")
  expect_match(html(statistic = "conf.int"), "[\u22126.486, ", fixed = TRUE)
  expect_match(html(fmt = 1), "-5.3***", fixed = TRUE)
  expect_match(html(notes = "Mine"), "Mine")
  expect_no_match(html(notes = "Mine"), "two-tailed")
  # Without stars in the table, the note doesn't explain them
  expect_no_match(html(estimate = "{estimate}"), "two-tailed")
})

test_that("compact puts less space between the rows", {
  table <- cars_table(compact = TRUE)
  expect_match(tinytable::save_tt(table, "latex"), "rowsep=1pt")
  html <- tinytable::save_tt(table, "html")
  expect_match(html, "padding-top: 0.1em; padding-bottom: 0 ")
  expect_match(html, "padding-top: 0; padding-bottom: 0.1em ")
  expect_equal(rows(table), rows(cars_table()))
})

test_that("standard errors sit close to their coefficient", {
  # Rows of the LaTeX table without space below, counted with the header
  close <- \(table) {
    tex <- tinytable::save_tt(table, "latex")
    regmatches(
      tex,
      regexpr("row\\{[0-9,]+\\}(?==\\{belowsep)", tex, perl = TRUE)
    )
  }
  table <- cars_table()
  expect_equal(close(table), "row{2,4}")
  expect_equal(close(tinytable::group_tt(table, j = list(A = 2:3))), "row{3,5}")
  expect_match(tinytable::save_tt(table, "html"), "padding-top: 0 ")

  panels <- list(A = list(lm(mpg ~ wt, mtcars)), B = list(lm(mpg ~ hp, mtcars)))
  table <- reg_table(panels, cars_labels, shape = "rbind")
  expect_equal(close(table), "row{3,8}")
  expect_equal(close(cars_table(statistic = NULL)), character())
})

test_that("standard errors can share a row with the coefficient", {
  model <- lm(mpg ~ region + wt, survey())
  table <- reg_table(
    model,
    survey_labels[c("region", "wt")],
    estimate = "{estimate}{stars} ({std.error})",
    statistic = NULL
  )
  expect_snapshot(text(table))
})

test_that("standard errors can be robust or clustered", {
  skip_if_not_installed("sandwich")
  expect_snapshot(latex(cars_table(vcov = "HC2")))
})

test_that("fixed effects show as Yes, and other rows follow R\u00b2", {
  skip_if_not_installed("fixest")
  expect_snapshot(latex(reg_table(
    trade_models(),
    c("log(dist_km)" = "X"), # a variable named X stays X
    rows = c(logLik = "Log likelihood")
  )))
})

test_that("fixed effects have a name, and rows can change it", {
  skip_if_not_installed("fixest")
  models <- trade_models()
  expect_equal(
    fixed_effects(models),
    c(
      "FE: country" = "Country fixed effects",
      "FE: year" = "Year fixed effects"
    )
  )
  name <- c("FE: country" = "Importing country fixed effects")
  table <- reg_table(models, trade_labels, rows = name)
  expect_equal(
    rows(table)[3:4],
    c("Importing country fixed effects", "Year fixed effects")
  )

  both <- fixest::feols(mpg ~ wt | am^gear, mtcars)
  expect_equal(unname(fixed_effects(both)), "Am \u00d7 gear fixed effects")
  expect_null(fixed_effect_names(lm(mpg ~ wt, mtcars)))
  panels <- list(A = models[1:2], B = models[2:3])
  table <- reg_table(panels, trade_labels, shape = "rbind")
  html <- tinytable::save_tt(table, "html")
  expect_length(gregexpr(">Yes<", html)[[1]], 4)
})

test_that("models without R\u00b2 show N only", {
  logit <- glm(am ~ wt, data = mtcars, family = binomial)
  expect_snapshot(print(
    reg_table(logit, cars_labels["wt"]),
    output = "markdown"
  ))
})

test_that("rows can rename N", {
  html <- tinytable::save_tt(cars_table(rows = c(nobs = "Cars")), "html")
  expect_match(html, "Cars")
  expect_no_match(html, "<em>N</em>")
})

test_that("labels and rows in no model are named in a message", {
  model <- lm(mpg ~ wt, data = mtcars)
  expect_snapshot({
    . <- reg_table(model, cars_labels)
    . <- reg_table(model, cars_labels, rows = c("FE: country" = "Countries"))
  })
  expect_no_message(cars_table())
})

test_that("a model without any label is named in the error", {
  models <- list(
    "(1)" = lm(mpg ~ wt, data = mtcars),
    "(2)" = lm(mpg ~ hp, data = mtcars)
  )
  expect_snapshot(error = TRUE, {
    reg_table(models, c(wt = "Weight"))
    reg_table(models[[1]], c(weight = "Weight"))
  })
})

test_that("wrong arguments say how to fix them", {
  model <- lm(mpg ~ wt, data = mtcars)
  expect_snapshot(error = TRUE, {
    reg_table(model)
    reg_table(model, "Weight")
    reg_table(model, c(wt = "Weight"), rows = "Log likelihood")
    reg_table(model, c(wt = "Weight"), digits = 1.5)
    reg_table(model, c(wt = "Weight"), stars = TRUE)
    reg_table(model, c(wt = "Weight"), compact = "yes")
    reg_table(model, c(wt = "Weight"), output = "table.tex")
    reg_table(
      model,
      c(wt = "Weight"),
      NULL,
      NULL,
      3,
      FALSE,
      TRUE,
      NULL,
      FALSE,
      "HC2"
    )
    reg_table(model, c(wt = "Weight"), vcov = "nonsense")
  })
})

test_that("the options of the session stay as they are", {
  withr::local_options(modelsummary_format_numeric_latex = "siunitx")
  cars_table()
  expect_equal(getOption("modelsummary_format_numeric_latex"), "siunitx")
})
