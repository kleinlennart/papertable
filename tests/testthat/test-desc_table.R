test_that("numbers and categories have their own part", {
  expect_snapshot(text(desc_table(gaps(), gaps_labels)))
})

test_that("with one kind of variable, there is only one part", {
  data <- survey()
  expect_snapshot({
    text(desc_table(data, gaps_labels[1:3]))
    text(desc_table(data, gaps_labels[4:6]))
  })
})

test_that("the numbers are right", {
  data <- gaps()
  out <- cells(data, gaps_labels)
  wt <- data$wt[-(1:3)]
  expect_equal(
    out[3, ],
    c("Weight", "29", sprintf("%.2f", c(mean(wt), sd(wt), min(wt), max(wt))))
  )
  # Percentages of the valid answers
  north <- sum(data$region == "North", na.rm = TRUE)
  share <- sprintf("%.1f", 100 * north / 30)
  expect_equal(out[6, 2:3], c(as.character(north), share))
  expect_equal(out[nrow(out), 2], "32")
})

test_that("statistics can be chosen", {
  expect_snapshot({
    text(desc_table(
      gaps(),
      gaps_labels[3:4],
      statistics = c("median", "missing"),
      digits = 1
    ))
  })
})

test_that("the sample and the models stand side by side", {
  data <- gaps()
  models <- list(lm(mpg ~ hp, data), lm(mpg ~ hp + wt, data))
  expect_snapshot({
    text(desc_table(data, gaps_labels[1:4], models = models[2]))
    text(desc_table(models, gaps_labels[1:3]))
  })
  used <- data[!is.na(data$wt), ]
  both <- cells(data, gaps_labels[1:3], models = models[2])
  expect_message(
    desc_table(data, gaps_labels[1:2], models = models),
    class = "papertable_different_samples"
  )
  alone <- cells(models[2], gaps_labels[1:3], statistics = c("mean", "sd"))
  expect_equal(both[, 4:5], alone[, 2:3])
  expect_equal(both[2, 4], sprintf("%.2f", mean(used$hp)))
})

test_that("groups have their own columns", {
  expect_snapshot({
    text(desc_table(survey(), gaps_labels[c(1, 4)], by = "gender"))
  })
  out <- cells(survey(), gaps_labels[1], by = "gender", total = FALSE)
  expect_equal(ncol(out), 5)
  expect_equal(out[2, c(2, 4)], c("19", "13"))
})

test_that("weights count for everything but n, also with a weight of 0", {
  data <- survey(w = rep(0:3, 8))
  out <- cells(data, gaps_labels[c(1, 5)], weights = "w")
  expect_equal(out[1, 2], sprintf("%.2f", weighted.mean(data$mpg, data$w)))
  male <- 100 * sum(data$w[data$gender == "Male"]) / sum(data$w)
  expect_equal(out[5, 2:3], c("13", sprintf("%.1f", male)))
  table <- desc_table(data, gaps_labels[1], weights = "w", note = "Cars.")
  expect_match(text(table) |> capture.output(), "are weighted", all = FALSE)
})

test_that("variables are described as they are in the model", {
  data <- survey()
  model <- lm(mpg ~ log(wt) + factor(cyl) + scale(hp) + wt:hp, data)
  labels <- c(
    "log(wt)" = "Weight (log)",
    "scale(hp)" = "Horsepower (z)",
    "factor(cyl)" = "Cylinders",
    "wt:hp" = "Weight × horsepower"
  )
  out <- cells(model, labels)
  expect_equal(out[1, 2], sprintf("%.2f", mean(log(data$wt))))
  expect_equal(out[2, 2:3], c("0.00", "1.00"))
  expect_equal(out[4:7, 1], c("Cylinders", "4", "6", "8"))
  expect_no_match(out[, 1], "×")
})

test_that("models for groups are described together", {
  data <- survey()
  groups <- lapply(split(data, data$gender), \(x) lm(mpg ~ wt, x))
  expect_equal(
    cells(groups, gaps_labels[c(1, 3)]),
    cells(data, gaps_labels[c(1, 3)])
  )
})

test_that("the data can be read from fixest models", {
  skip_if_not_installed("fixest")
  data <- gaps()
  model <- fixest::feols(mpg ~ log(wt) | gender, data, notes = FALSE)
  labels <- c(mpg = "Miles", "log(wt)" = "Weight (log)", gender = "Gender")
  out <- cells(model, labels)
  expect_equal(out[2, 2], sprintf("%.2f", mean(log(data$wt), na.rm = TRUE)))
  expect_equal(out[nrow(out), 2], "29")
})

test_that("one set of labels works for both tables", {
  model <- lm(mpg ~ wt, mtcars)
  expect_no_message(reg_table(
    model,
    c(mpg = "Miles per gallon", wt = "Weight")
  ))
  logit <- glm(I(am == 1) ~ wt, binomial, mtcars)
  labels <- c("I(am == 1)" = "Manual", wt = "Weight")
  expect_no_message(reg_table(logit, labels))
})

test_that("a complete table has no hints", {
  expect_no_message(desc_table(survey(), gaps_labels))
  model <- lm(mpg ~ wt, survey())
  expect_no_message(desc_table(model, gaps_labels[c(1, 3)]))
})

test_that("hints say who is missing", {
  data <- gaps()
  model <- lm(mpg ~ wt, data)
  uneven <- survey(hp = ifelse(cyl == 4, NA, hp))
  expect_snapshot({
    . <- desc_table(data, gaps_labels)
    . <- desc_table(model, gaps_labels[3])
    . <- desc_table(uneven, gaps_labels[c(1, 4)], models = lm(mpg ~ hp, uneven))
    . <- desc_table(data, gaps_labels[1], by = "region")
  })
})

test_that("hints say when the table could be misread", {
  data <- survey(w = 1:32, day = as.Date("2026-01-01") + 1:32, group = cyl)
  other <- survey(wt = rev(wt))
  labels <- gaps_labels[c(1, 3)]
  models <- list(lm(mpg ~ wt, data), lm(mpg ~ wt, other))
  expect_snapshot({
    . <- desc_table(data, c(labels, day = "Day", nope = "Nope"))
    . <- desc_table(lm(mpg ~ wt, data, weights = w), labels)
    . <- desc_table(
      lm(mpg ~ log(wt), data),
      c(mpg = "Miles", "log(wt)" = "Log")
    )
    . <- desc_table(models, labels)
    . <- desc_table(other, labels, models = models[1])
    . <- desc_table(data, labels, by = "carb")
  })
})

test_that("without labels, the error suggests some", {
  data <- gaps()
  large <- as.data.frame(matrix(1, 2, 40))
  expect_snapshot(error = TRUE, {
    desc_table(lm(mpg ~ wt * region, data))
    desc_table(data[c("wt", "region", "gender")])
    desc_table(large)
  })
  lines <- c(data_labels(data), data_labels(large))
  expect_no_error(parse(text = lines))
})

test_that("errors name the fix", {
  data <- survey()
  model <- lm(mpg ~ wt, data)
  label <- gaps_labels[1]
  expect_snapshot(error = TRUE, {
    desc_table(data, "mpg")
    desc_table(data, c(nope = "Nope"))
    desc_table(data, label, by = "nope")
    desc_table(data, label, by = c("gender", "region"))
    desc_table(model, label, by = "nope")
    desc_table(data, label, statistics = "mode")
    desc_table(model, label, models = model)
    desc_table(data, label, models = model, by = "gender")
    desc_table(data[0, ], label)
    desc_table("cars", label)
    desc_table(data, label, total = "yes")
  })
})
