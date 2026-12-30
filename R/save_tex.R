#' Save a table for a LaTeX paper
#'
#' `save_tex()` writes a table to a `.tex` file, which your paper loads with
#' `\input{}`. It creates the folder if there is none.
#'
#' The file has only the table. Title and label stay in the paper, where you
#' write them:
#'
#' ```latex
#' \begin{table}
#'   \caption{Weight and Fuel Efficiency}
#'   \label{tab:cars}
#'   \input{tables/cars}
#' \end{table}
#' ```
#'
#' The paper also needs a few lines before `\begin{document}`, usually these two:
#'
#' ```latex
#' \usepackage{tabularray}
#' \UseTblrLibrary{siunitx}
#' ```
#'
#' Color, underlined, or crossed-out text in the table needs more. `save_tex()`
#' writes the lines that your table needs at the top of the file, and shows them
#' once per session.
#'
#' These lines are optional. They put the title on the left, with some space
#' below:
#'
#' ```latex
#' \usepackage[labelfont=bf,labelsep=period,
#'   singlelinecheck=off,position=top]{caption}
#' ```
#'
#' If the table is probably too tall for one page, a message says so and shows how
#' to make it shorter.
#'
#' It works with both common ways to compile a paper, LuaLaTeX and pdfLaTeX.
#'
#' @param table A table from [reg_table()] or [desc_table()], or any other tinytable.
#' @param path Where to save it, such as `"tables/cars.tex"`.
#' @param overwrite Replace the file if it is already there? With `FALSE`,
#'   `save_tex()` stops instead.
#'
#' @returns The table, invisibly.
#' @export
#' @examples
#' table <- reg_table(lm(mpg ~ wt, data = mtcars), c(wt = "Weight"))
#'
#' path <- file.path(tempdir(), "tables", "cars.tex")
#' save_tex(table, path)
save_tex <- function(table, path, overwrite = TRUE) {
  rlang::check_required(table)
  rlang::check_required(path)
  if (!inherits(table, "tinytable")) {
    cli::cli_abort(c(
      "{.arg table} must be a table from {.fn reg_table}.",
      x = "It is {.obj_type_friendly {table}}."
    ))
  }
  if (!rlang::is_string(path) || !grepl("[.]tex$", path)) {
    cli::cli_abort(
      "{.arg path} must be one file name that ends in {.val .tex}."
    )
  }
  if (!rlang::is_bool(overwrite)) {
    cli::cli_abort("{.arg overwrite} must be {.code TRUE} or {.code FALSE}.")
  }
  if (file.exists(path) && !overwrite) {
    cli::cli_abort(c(
      "{.file {path}} is already there.",
      i = "Use {.code overwrite = TRUE} to replace it."
    ))
  }

  dir.create(dirname(path), showWarnings = FALSE, recursive = TRUE)
  table |>
    tinytable::theme_latex(environment_table = FALSE) |> # the paper has its own
    tinytable::save_tt(path, overwrite = TRUE)

  lines <- readLines(path, encoding = "UTF-8")
  preamble <- latex_preamble(lines)
  header <- c(
    "Made with papertable. Don't edit this file: change the R code, run it again.",
    "The paper needs these lines before \\begin{document}:",
    paste0("  ", preamble)
  )
  writeLines(c(paste("%", header), lines), path, useBytes = TRUE)

  hint_tall(table, lines)

  # Also for a full path, such as from here::here(): the message can end up in a
  # document, and shouldn't show the folders of this computer
  inside <- path_in_project(path)
  file <- inside %||% path
  input <- sub("[.]tex$", "", inside)
  cli::cli_inform(c(
    v = "Saved {.file {file}}.",
    i = if (!is.null(inside)) "In the paper: {.code \\input{{{input}}}}"
  ))
  cli::cli_inform(
    c(
      i = "The paper needs these lines before {.code \\begin{{document}}}:",
      rlang::set_names(gsub("([{}])", "\\1\\1", preamble), " ")
    ),
    .frequency = "once",
    .frequency_id = paste(c("papertable", preamble), collapse = "\n")
  )
  invisible(table)
}

# tinytable uses commands of its own for some styles, and only Quarto gets them
latex_preamble <- function(lines) {
  uses <- \(command) any(grepl(command, lines, fixed = TRUE))
  c(
    "\\usepackage{tabularray}",
    "\\UseTblrLibrary{siunitx}",
    if (uses("\\tinytableDefineColor")) {
      c(
        "\\usepackage{xcolor}",
        "\\NewTableCommand{\\tinytableDefineColor}[3]{\\definecolor{#1}{#2}{#3}}"
      )
    },
    if (uses("\\tinytableTabularrayUnderline")) {
      "\\newcommand{\\tinytableTabularrayUnderline}[1]{\\underline{#1}}"
    },
    if (uses("\\tinytableTabularrayStrikeout")) {
      c(
        "\\usepackage[normalem]{ulem}",
        "\\newcommand{\\tinytableTabularrayStrikeout}[1]{\\sout{#1}}"
      )
    }
  )
}

# LaTeX looks for the file from the folder of the paper, usually the project.
# For a file outside of it, the right path is unknown
path_in_project <- function(path) {
  folder <- paste0(normalizePath(getwd(), "/"), "/")
  path <- normalizePath(path, "/")
  if (startsWith(path, folder)) {
    substring(path, nchar(folder) + 1)
  }
}
