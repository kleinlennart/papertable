# The pictures in the README: the regression table in a LaTeX paper and on a Quarto
# web page, two descriptive tables, and one with a bold row. README.qmd runs this, so
# devtools::build_readme() renews them. Needs lualatex, pdftoppm, quarto, Google
# Chrome, and the webshot2 package.

# Runs code in a new folder, and stops if a program fails
in_paper <- function(code) {
  folder <- tempfile("paper")
  dir.create(folder)
  old <- setwd(folder)
  on.exit(setwd(old))
  force(code)
}

run <- function(command, args) {
  status <- system2(command, args, stdout = "log.txt", stderr = "log.txt")
  if (status != 0) {
    stop(command, " failed:\n", paste(readLines("log.txt"), collapse = "\n"))
  }
}

# One table on a page of its own. Width and height are in cm
latex_picture <- function(
  table,
  title,
  name,
  width,
  height,
  folder = "man/figures"
) {
  picture <- shQuote(file.path(normalizePath(folder), name))
  in_paper({
    papertable::save_tex(table, "tables/table.tex")
    paper <- r"(\documentclass{article}
\usepackage[paperwidth=%scm,paperheight=%scm,margin=5mm]{geometry}
\usepackage{tabularray}
\UseTblrLibrary{siunitx}
\usepackage[labelfont=bf,labelsep=period,
  singlelinecheck=off,position=top]{caption}
\pagestyle{empty}
\makeatletter\setlength{\@fptop}{0pt}\makeatother %% table at the top
\begin{document}
\begin{table}[t]
  \caption{%s}
  \input{tables/table}
\end{table}
\end{document})"
    writeLines(sprintf(paper, width, height, title), "main.tex")
    run("lualatex", c("-interaction=nonstopmode", "-halt-on-error", "main"))
    run("pdftoppm", c("-r", 220, "-png", "-singlefile", "main.pdf", picture))
    readLines("tables/table.tex", encoding = "UTF-8")
  })
}

# The table on a web page. Quarto starts a new R, so it needs the code
quarto_picture <- function(code, title, name, folder = "man/figures") {
  picture <- file.path(normalizePath(folder), paste0(name, ".png"))
  Sys.setenv(R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep))
  in_paper({
    writeLines(
      c(
        "---\nformat: html\n---\n",
        "```{r}\n#| include: false",
        code,
        "```\n",
        "```{r}",
        "#| label: tbl-table",
        sprintf("#| tbl-cap: \"%s\"", title),
        "#| echo: false",
        "table",
        "```"
      ),
      "page.qmd"
    )
    run("quarto", c("render", "page.qmd"))
    webshot2::webshot(
      "page.html",
      picture,
      selector = "#tbl-table",
      vwidth = 500,
      expand = 15,
      zoom = 2,
      quiet = TRUE
    )
  })
  invisible(picture)
}
