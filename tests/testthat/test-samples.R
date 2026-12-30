test_that("a hint shows how to fit the models to the same observations", {
  data <- survey(wt = replace(wt, 1:3, NA), hp = replace(hp, 4:5, NA))
  models <- list(lm(mpg ~ qsec, data), lm(mpg ~ qsec + wt, data))
  labels <- c(qsec = "Quarter mile", wt = "Weight", hp = "Horsepower")
  expect_snapshot({
    . <- reg_table(models, labels[1:2])
    . <- reg_table(c(models, list(lm(mpg ~ qsec + hp + wt, data))), labels)
  })
  model_data <- data[stats::complete.cases(data[c("mpg", "qsec", "wt")]), ]
  fixed <- list(lm(mpg ~ qsec, model_data), lm(mpg ~ qsec + wt, model_data))
  expect_no_message(reg_table(fixed, labels[1:2]))
})

test_that("models with the same N can have different observations", {
  data <- survey(wt = replace(wt, 1:3, NA), hp = replace(hp, 4:6, NA))
  expect_snapshot(check_samples(list(lm(mpg ~ wt, data), lm(mpg ~ hp, data))))
})

test_that("the hint knows only what the models say", {
  # Called by lapply(), so the data has no name
  data <- survey(wt = replace(wt, 1:3, NA))
  unnamed <- lapply(list(mpg ~ hp, mpg ~ wt), lm, data = data)
  # Without a value because of the logarithm, so drop_na() would not help
  data <- survey(wt = wt - 2)
  negative <- suppressWarnings(
    list(lm(mpg ~ hp, data), lm(mpg ~ log(wt), data))
  )
  expect_snapshot({
    check_samples(unnamed)
    check_samples(negative)
  })
})

test_that("samples that are different on purpose have no hint", {
  data <- survey(wt = replace(wt, 1:3, NA))
  groups <- lapply(split(data, data$gender), \(x) lm(mpg ~ wt, x))
  subsets <- list(
    lm(mpg ~ hp, data, subset = gender == "Male"),
    lm(mpg ~ wt, data, subset = gender == "Female")
  )
  expect_no_message(check_samples(groups))
  expect_no_message(check_samples(subsets))
  expect_no_message(check_samples(groups[[1]]))
})

test_that("the samples of fixest models are compared too", {
  skip_if_not_installed("fixest")
  data <- survey(wt = replace(wt, 1:3, NA))
  fit <- function(...) fixest::feols(..., data = data, notes = FALSE)
  small <- fixest::feols(mpg ~ hp | region, data, notes = FALSE)
  large <- fixest::feols(mpg ~ hp + wt | region, data, notes = FALSE)
  expect_snapshot(check_samples(list(small, large)))
  samples <- "papertable_different_samples"
  expect_message(
    check_samples(list(lm(mpg ~ hp, data), large)),
    class = samples
  )
  expect_message(check_samples(fit(mpg ~ sw(hp, wt))), class = samples)
  expect_no_message(check_samples(fit(mpg ~ wt, split = ~gender)))
  expect_no_message(check_samples(list(
    fit(mpg ~ hp, subset = ~ gender == "Male"),
    fit(mpg ~ wt, subset = ~ gender == "Female")
  )))
})
