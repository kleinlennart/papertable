test_that("a paper compiles with LuaLaTeX and pdfLaTeX", {
  skip_on_cran()
  skip_if_no_program("lualatex", "pdflatex", "pdftotext")
  table <- cars_table(note = "*Note:* OLS, 95% CI. Income ($1,000) & #1.")

  folders <- in_folders(c("lualatex", "pdflatex"), "paper.tex", \(engine) {
    suppressMessages(save_tex(table, "tables/cars.tex"))
    args <- c("-interaction=nonstopmode", "-halt-on-error", "paper")
    system2(engine, args, stdout = FALSE)
    system2(engine, args, stdout = FALSE) # again, for \ref
  })

  for (folder in folders) {
    expect_equal(latex_errors(folder), character())
    text <- pdf_text(file.path(folder, "paper.pdf"))
    expect_match(text, "lbs) \u22125.344*** \u22123.878***", fixed = TRUE)
    expect_match(text, "OLS, 95% CI. Income ($1,000) & #1.", fixed = TRUE)
    expect_match(text, "* p < .05; ** p < .01; *** p < .001", fixed = TRUE)
    expect_match(text, "See table 1.", fixed = TRUE)
  }
})

test_that("the preamble lines in the file are enough for styled tables", {
  skip_on_cran()
  skip_if_no_program("lualatex", "pdflatex")
  table <- cars_table() |>
    tinytable::style_tt(i = 1, color = "red", background = "#eeeeee") |>
    tinytable::style_tt(i = 2, underline = TRUE) |>
    tinytable::style_tt(i = 3, strikeout = TRUE)

  folders <- in_folders(c("lualatex", "pdflatex"), "paper.tex", \(engine) {
    suppressMessages(save_tex(table, "cars.tex"))
    header <- grep("^%   ", readLines("cars.tex"), value = TRUE)
    writeLines(
      c(
        "\\documentclass{article}",
        sub("^% +", "", header),
        "\\begin{document}\\input{cars}\\end{document}"
      ),
      "paper.tex"
    )
    system2(engine, c("-interaction=nonstopmode", "paper"), stdout = FALSE)
  })

  for (folder in folders) {
    expect_equal(latex_errors(folder), character())
    expect_contains(list.files(folder), "paper.pdf")
  }
})

test_that("a descriptive table compiles with both engines", {
  skip_on_cran()
  skip_if_no_program("lualatex", "pdflatex", "pdftotext")
  data <- survey(mpg = mpg - 25)
  table <- desc_table(
    data,
    gaps_labels,
    by = "gender",
    note = "*Note:* 32 cars & 100% of them."
  )

  folders <- in_folders(c("lualatex", "pdflatex"), "paper.tex", \(engine) {
    suppressMessages(save_tex(table, "tables/cars.tex"))
    args <- c("-interaction=nonstopmode", "-halt-on-error", "paper")
    system2(engine, args, stdout = FALSE)
  })

  for (folder in folders) {
    expect_equal(latex_errors(folder), character())
    text <- pdf_text(file.path(folder, "paper.pdf"))
    expect_match(text, "Miles per gallon \u2212", fixed = TRUE)
    expect_match(text, "N 19 13 32", fixed = TRUE)
    expect_match(text, "32 cars & 100% of them.", fixed = TRUE)
  }
})
