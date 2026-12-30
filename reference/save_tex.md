# Save a table for a LaTeX paper

`save_tex()` writes a table to a `.tex` file, which your paper loads
with `\input{}`. It creates the folder if there is none.

## Usage

``` r
save_tex(table, path, overwrite = TRUE)
```

## Arguments

- table:

  A table from
  [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  or
  [`desc_table()`](https://kleinlennart.github.io/papertable/reference/desc_table.md),
  or any other tinytable.

- path:

  Where to save it, such as `"tables/cars.tex"`.

- overwrite:

  Replace the file if it is already there? With `FALSE`, `save_tex()`
  stops instead.

## Value

The table, invisibly.

## Details

The file has only the table. Title and label stay in the paper, where
you write them:

    \begin{table}
      \caption{Weight and Fuel Efficiency}
      \label{tab:cars}
      \input{tables/cars}
    \end{table}

The paper also needs a few lines before `\begin{document}`, usually
these two:

    \usepackage{tabularray}
    \UseTblrLibrary{siunitx}

Color, underlined, or crossed-out text in the table needs more.
`save_tex()` writes the lines that your table needs at the top of the
file, and shows them once per session.

These lines are optional. They put the title on the left, with some
space below:

    \usepackage[labelfont=bf,labelsep=period,
      singlelinecheck=off,position=top]{caption}

If the table is probably too tall for one page, a message says so and
shows how to make it shorter.

It works with both common ways to compile a paper, LuaLaTeX and
pdfLaTeX.

## Examples

``` r
table <- reg_table(lm(mpg ~ wt, data = mtcars), c(wt = "Weight"))

path <- file.path(tempdir(), "tables", "cars.tex")
save_tex(table, path)
#> ✔ Saved /tmp/Rtmpr5koMV/tables/cars.tex.
#> ℹ The paper needs these lines before `\begin{document}`:
#>   \usepackage{tabularray}
#>   \UseTblrLibrary{siunitx}
#> This message is displayed once per session.
```
