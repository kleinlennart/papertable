test_that("one label makes a heading, the levels, and the reference", {
  models <- list(
    lm(mpg ~ region, survey()),
    lm(mpg ~ region + gender + member + wt, survey())
  )
  table <- reg_table(models, survey_labels)
  expect_snapshot(text(table))
  expect_snapshot(latex(table))
  expect_no_match(tinytable::save_tt(table, "html"), "<li>", fixed = TRUE)
})

test_that("the heading can name the reference instead", {
  model <- lm(mpg ~ region + gender, survey())
  table <- reg_table(model, survey_labels[1:2], include_reference = FALSE)
  expect_snapshot(text(table))
})

test_that("the numbers are the same as with a label for each level", {
  skip_if_not_installed("sandwich")
  model <- lm(mpg ~ region + wt, survey())
  one <- reg_table(model, survey_labels[c("region", "wt")], vcov = "HC2")
  each <- c(regionEast = "East", regionSouth = "South", wt = "Weight")
  each <- reg_table(model, each, vcov = "HC2")
  expect_equal(one@data[[2]][-(1:2)], each@data[[2]])
})

test_that("a label for one level still works, also for the reference", {
  model <- lm(mpg ~ region, survey())
  labels <- c(regionNorth = "North (reference)", regionEast = "East")
  expect_snapshot(text(reg_table(model, labels)))
  expect_message(
    reg_table(model, labels, include_reference = FALSE),
    class = "papertable_unused_labels"
  )
})

test_that("levels are not read as Markdown, and can have the same name", {
  data <- survey(
    region = factor(cyl, labels = c("1. A_b", "- <c>", "Other")),
    party = factor(gear, labels = c("Left", "Right", "Other"))
  )
  model <- lm(mpg ~ region + party, data)
  table <- reg_table(model, c(region = "Region", party = "Party"))
  expect_snapshot(latex(table))
})

test_that("factor() in the formula and fixest::i() work", {
  model <- lm(mpg ~ factor(gear, labels = c("a b", "c d", "e f")), mtcars)
  name <- names(model$xlevels)
  labels <- rlang::set_names("Gears", name)
  expect_equal(
    rows(reg_table(model, labels))[c(1, 2, 3, 5)],
    c("Gears", "a b (reference)", "c d", "e f")
  )

  skip_if_not_installed("fixest")
  model <- fixest::feols(mpg ~ i(region, ref = "East") + wt, survey())
  table <- reg_table(model, survey_labels[c("region", "wt")])
  expect_equal(rows(table)[c(2, 4, 5)], c("North", "East (reference)", "South"))
})

test_that("fixest models with weights, an offset, or a subset work", {
  skip_if_not_installed("fixest")
  data <- survey(w = 1)
  labels <- survey_labels[c("region", "wt")]
  models <- list(
    fixest::feols(mpg ~ region + wt, data),
    fixest::feols(mpg ~ region + wt, data, weights = ~w),
    fixest::feols(mpg ~ region + wt | gear, data, weights = ~w),
    fixest::feols(mpg ~ region + wt, data, offset = ~w)
  )
  for (model in models) {
    expect_equal(
      rows(reg_table(model, labels))[1:5],
      c("Region", "North (reference)", "East", "", "South")
    )
  }

  model <- fixest::feols(
    mpg ~ region + wt,
    data,
    subset = ~ region != "North",
    notes = FALSE
  )
  table <- reg_table(model, labels)
  expect_equal(rows(table)[[1]], "Region: East (ref. South)")
})

test_that("fixest models keep the labels of the variables", {
  skip_if_not_installed("fixest")
  data <- survey(w = 1)
  attr(data$wt, "label") <- "Weight in tons"
  model <- fixest::feols(mpg ~ region + wt, data, weights = ~w)
  expect_named(model_data(model), c("mpg", "region", "wt"))
  expect_match(
    suggest_labels(list(model)),
    "Weight in tons",
    fixed = TRUE,
    all = FALSE
  )
})

test_that("models with different references each show their own", {
  models <- list(
    lm(mpg ~ region, survey()),
    lm(mpg ~ region, transform(survey(), region = relevel(region, "East")))
  )
  expect_snapshot(text(reg_table(models, survey_labels["region"])))
})

test_that("without a reference, the rows show anyway, with a hint", {
  ordered <- transform(survey(), region = factor(region, ordered = TRUE))
  expect_snapshot({
    . <- text(reg_table(lm(mpg ~ region, ordered), survey_labels["region"]))
  })
  model <- lm(mpg ~ region * gender, survey())
  labels <- survey_labels[c("region", "gender")]
  expect_snapshot({
    . <- reg_table(model, labels)
    . <- text(reg_table(model, c(labels, "region:gender" = "Both")))
  })
})

test_that("panels ask for a label for each level", {
  models <- list(
    A = list(lm(mpg ~ wt, survey())),
    B = list(lm(mpg ~ wt + region, survey()))
  )
  labels <- survey_labels[c("wt", "region")]
  expect_snapshot(. <- reg_table(models, labels, shape = "rbind"))
})
