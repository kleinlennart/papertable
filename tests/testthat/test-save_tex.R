test_that("the file has only the table, and its folder is made", {
  withr::local_dir(withr::local_tempdir())
  withr::local_options(rlib_message_verbosity = "verbose")
  table <- cars_table(note = "*Note:* OLS.")
  expect_snapshot(result <- save_tex(table, "tables/cars.tex"))
  expect_identical(result, table)
  expect_snapshot_file("tables/cars.tex")
})

test_that("the file and a message name the lines for the preamble", {
  withr::local_dir(withr::local_tempdir())
  withr::local_options(rlib_message_verbosity = "verbose")
  table <- cars_table() |>
    tinytable::style_tt(i = 1, color = "red", underline = TRUE)
  expect_snapshot(save_tex(table, "cars.tex"))
  expect_snapshot(writeLines(grep("^%", readLines("cars.tex"), value = TRUE)))
})

test_that("\\input{} is only suggested for a file in the project", {
  project <- withr::local_tempdir()
  elsewhere <- withr::local_tempfile(fileext = ".tex")
  withr::local_dir(project)
  expect_message(save_tex(cars_table(), file.path(project, "a.tex")), "input.a")
  message <- capture_messages(save_tex(cars_table(), elsewhere))
  expect_no_match(message, "In the paper")
})

test_that("the message leaves out the folders outside of the project", {
  withr::local_dir(withr::local_tempdir())
  full <- file.path(getwd(), "tables", "cars.tex")
  message <- capture_messages(save_tex(cars_table(), full))
  expect_match(message[1], "Saved 'tables/cars.tex'", fixed = TRUE)
  expect_no_match(message[1], getwd(), fixed = TRUE)
})

test_that("a file is replaced, unless overwrite is FALSE", {
  withr::local_dir(withr::local_tempdir())
  writeLines("old", "cars.tex")
  expect_snapshot(error = TRUE, {
    save_tex(cars_table(), "cars.tex", overwrite = FALSE)
  })
  expect_equal(readLines("cars.tex"), "old")
  suppressMessages(save_tex(cars_table(), "cars.tex"))
  expect_match(readLines("cars.tex"), "Weight", all = FALSE)
})

test_that("a hint names tables that are too tall for a page", {
  withr::local_dir(withr::local_tempdir())
  data <- as.data.frame(matrix(stats::rnorm(100 * 27), 100))
  labels <- rlang::set_names(paste("Control", 1:26), names(data)[-1])
  save <- function(n, ...) {
    model <- lm(stats::reformulate(names(labels)[1:n], "V1"), data)
    messages <- capture_messages(
      save_tex(reg_table(model, labels[1:n], digits = 9, ...), "long.tex")
    )
    cat(grep("too tall", messages, value = TRUE))
  }
  expect_silent(save(20))
  expect_snapshot(save(22))
  expect_silent(save(22, compact = TRUE))
  expect_snapshot(save(26, compact = TRUE))
})

test_that("wrong arguments say how to fix them", {
  expect_snapshot(error = TRUE, {
    save_tex(mtcars, "cars.tex")
    save_tex(cars_table(), "cars.html")
    save_tex(cars_table(), "cars.tex", overwrite = "yes")
  })
})
