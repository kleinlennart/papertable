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
    mutate_code("region", "fct_relevel", "<reference>"),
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
