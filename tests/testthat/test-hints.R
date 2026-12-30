test_that("hints name the problem and show the code", {
  codes <- survey(region = factor(cyl, labels = c("N", "E", "S")))
  small <- survey(region = factor(c("Tiny", rep(c("Big", "Mid"), c(20, 11)))))
  small$region <- relevel(small$region, "Tiny")
  other <- survey(region = factor(cyl, labels = c("Other", "East", "South")))
  label <- survey_labels["region"]
  expect_snapshot({
    . <- reg_table(lm(mpg ~ region, codes), label)
    . <- reg_table(lm(mpg ~ region, small), label)
    . <- reg_table(lm(mpg ~ region, other), label)
    . <- reg_table(lm(mpg ~ wt, mtcars), c(wt = "car_weight"))
  })
})

test_that("code with a gap to fill in doesn't run by accident", {
  code <- list(
    mutate_code(quote(survey), "region", "fct_relevel", "<reference>"),
    label_code(c("a", "b"))
  )
  parses <- \(x) !inherits(try(parse(text = x), silent = TRUE), "try-error")
  expect_all_false(vapply(code, parses, NA))
})

test_that("a good table has no hints", {
  model <- lm(mpg ~ region + gender + member + wt, survey())
  expect_no_message(reg_table(model, survey_labels))
})

test_that("while a document renders, hints go to the log", {
  withr::local_options(knitr.in.progress = TRUE)
  model <- lm(mpg ~ wt, mtcars)
  log <- capture.output(
    expect_no_message(reg_table(model, c(wt = "car_weight"))),
    type = "message"
  )
  expect_match(log, "car_weight", all = FALSE)
})

test_that("without labels, the error suggests some", {
  data <- survey(polInterest = hp, GDP_growth = qsec)
  attr(data$wt, "label") <- "Weight (1,000 lbs)"
  models <- list(
    lm(mpg ~ region + wt, data),
    lm(mpg ~ region + member + polInterest + GDP_growth, data)
  )
  expect_snapshot(reg_table(models), error = TRUE)
})

test_that("the suggested labels are code that runs", {
  model <- lm(mpg ~ region + gender + wt + log(hp), survey())
  code <- suggest_labels(list(model))
  labels <- eval(parse(text = code)[[1]][[3]])
  expect_named(labels, c("region", "gender", "wt", "log(hp)"))
  expect_no_error(reg_table(model, labels))
})

test_that("a hint shows how to name fixed effects that are not common", {
  skip_if_not_installed("fixest")
  data <- transform(mtcars, cty_id = gear, year = carb)
  labels <- c(wt = "Weight")
  model <- fixest::feols(mpg ~ wt | cty_id + year, data)
  both <- fixest::feols(mpg ~ wt | cty_id + am^year, data, notes = FALSE)
  expect_snapshot({
    . <- reg_table(model, labels)
    . <- reg_table(both, labels)
  })
  rows <- c("FE: cty_id" = "Country fixed effects")
  expect_no_message(reg_table(model, labels, rows = rows))
})

test_that("every hint has an example, which the website shows", {
  skip_if_not_installed("carData")
  skip_if_not_installed("fixest")
  examples <- read_examples(test_path("examples", "hints.R"))
  ids <- sub("--.*", "", names(examples))
  expect_setequal(ids, c("data", hint_ids))

  withr::local_dir(withr::local_tempdir())
  env <- new.env()
  hints <- lapply(examples, hints_of, env = env)
  classes <- lapply(hints, \(hint) vapply(hint, \(cnd) class(cnd)[[1]], ""))
  expected <- paste0("papertable_", gsub("-", "_", ids))
  expect_equal(unlist(classes[-1], use.names = FALSE), expected[-1])
  text <- vapply(unlist(hints, recursive = FALSE), conditionMessage, "")
  expect_snapshot(cat(text, sep = "\n\n"))
})

test_that("the ID is a link if the terminal can show one", {
  withr::local_options(cli.hyperlink = TRUE, cli.num_colors = 256L)
  model <- lm(mpg ~ wt, mtcars)
  link <- cli::style_hyperlink("raw-label", paste0(hints_article, "#raw-label"))
  expect_message(reg_table(model, c(wt = "wt")), link, fixed = TRUE)
})

test_that("colors don't change the code to copy", {
  withr::local_options(cli.num_colors = 256L)
  code <- list(
    mutate_code(quote(survey), "region", "fct_relevel", "<reference>"),
    c("reg_table(<your arguments>,", "  digits = 2)"),
    label_code(c("a", "a:b"))
  )
  colored <- lapply(code, highlight_code)
  expect_equal(lapply(colored, cli::ansi_strip), code, ignore_attr = TRUE)
  expect_all_true(vapply(colored, \(x) any(cli::ansi_has_any(x)), NA))
  expect_match(colored[[3]], cli::col_yellow("<label>"), fixed = TRUE)
})
