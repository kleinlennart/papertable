test_that("controls take one row, above N", {
  models <- list(
    lm(mpg ~ wt, survey()),
    lm(mpg ~ wt + log(hp) + factor(gear) + region, survey())
  )
  expect_snapshot(text(reg_table(
    models,
    survey_labels["wt"],
    controls = c("hp", "gear", "region")
  )))
  expect_snapshot(text(reg_table(
    models,
    survey_labels[c("wt", "region")],
    controls = list("Power" = "hp", "Gear controls" = "gear")
  )))
})

test_that("controls keep the standard errors, and go with fixed effects", {
  skip_if_not_installed("fixest")
  skip_if_not_installed("sandwich")
  models <- list(
    lm(mpg ~ wt + hp, survey()),
    fixest::feols(mpg ~ wt + hp | gear, survey(), weights = ~qsec)
  )
  table <- \(...) {
    fe <- c("FE: gear" = "Gear fixed effects")
    reg_table(models, survey_labels["wt"], rows = fe, vcov = "HC1", ...)
  }
  with <- table(controls = "hp")
  expect_equal(with@data[-3, ], table()@data, ignore_attr = TRUE)
  expect_equal(with@data[[1]][3:4], c("Controls", "Gear fixed effects"))
  # The weights are not a control
  expect_message(table(controls = "qsec"), class = "papertable_unused_labels")
})

test_that("a model with only a part of the controls stays blank", {
  models <- list(
    "A" = lm(mpg ~ wt + hp + qsec, mtcars),
    "B" = lm(mpg ~ wt + hp + qsec + disp, mtcars)
  )
  expect_snapshot({
    controls <- c("hp", "qsec", "disp")
    table <- reg_table(models, cars_labels["wt"], controls = controls)
    text(table)
  })
  expect_no_message(reg_table(
    models,
    cars_labels["wt"],
    controls = list("Power" = c("hp", "qsec"), "Size" = "disp")
  ))
})

test_that("controls that can't work say why", {
  model <- lm(mpg ~ wt + hp, mtcars)
  expect_snapshot({
    . <- reg_table(model, cars_labels["wt"], controls = c("hp", "weigth"))
    panels <- list(A = list(model), B = list(model))
    . <- reg_table(panels, cars_labels["wt"], controls = "hp", shape = "rbind")
  })
  expect_snapshot(error = TRUE, {
    reg_table(model, cars_labels["wt"], controls = TRUE)
    reg_table(model, cars_labels["wt"], controls = list("hp"))
  })
})
