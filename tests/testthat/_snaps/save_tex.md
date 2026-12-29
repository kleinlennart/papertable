# the file has only the table, and its folder is made

    Code
      result <- save_tex(table, "tables/cars.tex")
    Message
      v Saved 'tables/cars.tex'.
      i In the paper: `\input{tables/cars}`
      i The paper needs these lines before `\begin{document}`:
        \usepackage{tabularray}
        \UseTblrLibrary{siunitx}
      This message is displayed once per session.

# the file and a message name the lines for the preamble

    Code
      save_tex(table, "cars.tex")
    Message
      v Saved 'cars.tex'.
      i In the paper: `\input{cars}`
      i The paper needs these lines before `\begin{document}`:
        \usepackage{tabularray}
        \UseTblrLibrary{siunitx}
        \usepackage{xcolor}
        \NewTableCommand{\tinytableDefineColor}[3]{\definecolor{#1}{#2}{#3}}
        \newcommand{\tinytableTabularrayUnderline}[1]{\underline{#1}}
      This message is displayed once per session.

---

    Code
      writeLines(grep("^%", readLines("cars.tex"), value = TRUE))
    Output
      % Made with papertable. Don't edit this file: change the R code, run it again.
      % The paper needs these lines before \begin{document}:
      %   \usepackage{tabularray}
      %   \UseTblrLibrary{siunitx}
      %   \usepackage{xcolor}
      %   \NewTableCommand{\tinytableDefineColor}[3]{\definecolor{#1}{#2}{#3}}
      %   \newcommand{\tinytableTabularrayUnderline}[1]{\underline{#1}}

# a file is replaced, unless overwrite is FALSE

    Code
      save_tex(cars_table(), "cars.tex", overwrite = FALSE)
    Condition
      Error in `save_tex()`:
      ! 'cars.tex' is already there.
      i Use `overwrite = TRUE` to replace it.

# wrong arguments say how to fix them

    Code
      save_tex(mtcars, "cars.tex")
    Condition
      Error in `save_tex()`:
      ! `table` must be a table from `reg_table()`.
      x It is a data frame.
    Code
      save_tex(cars_table(), "cars.html")
    Condition
      Error in `save_tex()`:
      ! `path` must be one file name that ends in ".tex".
    Code
      save_tex(cars_table(), "cars.tex", overwrite = "yes")
    Condition
      Error in `save_tex()`:
      ! `overwrite` must be `TRUE` or `FALSE`.

