test_that("Quarto makes a web page and PDFs with both LaTeX engines", {
  skip_on_cran()
  skip_if_no_program("quarto", "lualatex", "pdflatex", "pdftotext")
  skip_if_not_installed("knitr")
  skip_if_not_installed("rmarkdown")
  load <- load_code()

  outputs <- c("html", "lualatex", "pdflatex")
  folders <- in_folders(outputs, "paper.qmd", \(output) {
    writeLines(load, "load.R")
    to <- if (output == "html") {
      "html"
    } else {
      c("pdf", "-M", paste0("pdf-engine:", output))
    }
    args <- c("render", "paper.qmd", "--to", to)
    system2("quarto", args, stdout = "log.txt", stderr = "log.txt")
  })

  html <- readLines(file.path(folders[1], "paper.html"), warn = FALSE)
  html <- paste(html, collapse = "\n")
  expect_match(html, "\u22125.344***", fixed = TRUE)
  expect_match(html, "Table&nbsp;1", fixed = TRUE)

  # Hints are for whoever renders, not for whoever reads
  expect_match(html, "N (reference)", fixed = TRUE)
  expect_no_match(html, "look like codes")
  log <- readLines(file.path(folders[1], "log.txt"), warn = FALSE)
  expect_match(log, "look like codes", all = FALSE)
  expect_match(log, "In chunk \"tbl-region\":", fixed = TRUE, all = FALSE)

  for (folder in folders[-1]) {
    text <- pdf_text(file.path(folder, "paper.pdf"))
    expect_match(text, "lbs) \u22125.344***", fixed = TRUE)
    expect_match(text, "* p < .05; ** p < .01; *** p < .001", fixed = TRUE)
    expect_match(text, "See Table 1.", fixed = TRUE)
  }
})
