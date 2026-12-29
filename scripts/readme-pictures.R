# The two pictures in the README: the example table in a LaTeX paper and on a
# Quarto web page. README.qmd runs this, so devtools::build_readme() renews them.
# Needs lualatex, pdftoppm, quarto, Google Chrome, and the webshot2 package.
#   table: the table from the README
#   code:  the code that made it, for the Quarto page
#   folder: where the pictures go
readme_pictures <- function(table, code, folder) {
  folder <- normalizePath(folder)
  paper <- tempfile("paper")
  dir.create(paper)
  old <- setwd(paper)
  on.exit(setwd(old))

  run <- function(command, args) {
    status <- system2(command, args, stdout = "log.txt", stderr = "log.txt")
    if (status != 0) {
      stop(command, " failed:\n", paste(readLines("log.txt"), collapse = "\n"))
    }
  }

  # LaTeX
  papertable::save_tex(table, "tables/cars.tex")
  writeLines(
    r"(\documentclass{article}
\usepackage[paperwidth=8.4cm,paperheight=7.3cm,margin=5mm]{geometry}
\usepackage{tabularray}
\UseTblrLibrary{siunitx}
\usepackage[labelfont=bf,labelsep=period,
  singlelinecheck=off,position=top]{caption}
\pagestyle{empty}
\begin{document}
\begin{table}[t]
  \caption{Weight and Fuel Efficiency}
  \label{tab:cars}
  \input{tables/cars}
\end{table}
\end{document})",
    "main.tex"
  )
  run("lualatex", c("-interaction=nonstopmode", "-halt-on-error", "main"))
  picture <- shQuote(file.path(folder, "table-latex"))
  run("pdftoppm", c("-r", 220, "-png", "-singlefile", "main.pdf", picture))

  # Quarto
  writeLines(
    c(
      "---\nformat: html\n---\n",
      "```{r}\n#| include: false",
      code,
      "```\n",
      "```{r}",
      "#| label: tbl-cars",
      "#| tbl-cap: \"Weight and Fuel Efficiency\"",
      "#| echo: false",
      "table",
      "```"
    ),
    "page.qmd"
  )
  libraries <- paste(.libPaths(), collapse = .Platform$path.sep)
  Sys.setenv(R_LIBS = libraries) # Quarto starts a new R
  run("quarto", c("render", "page.qmd"))
  webshot2::webshot(
    "page.html",
    file.path(folder, "table-quarto.png"),
    selector = "#tbl-cars",
    vwidth = 500,
    expand = 15,
    zoom = 2,
    quiet = TRUE
  )
  readLines("tables/cars.tex", encoding = "UTF-8")
}
