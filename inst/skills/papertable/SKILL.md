---
name: papertable
description: Make regression tables for a LaTeX paper or a Quarto document with the R package papertable. Use when R code calls reg_table() or save_tex(), when the user wants a regression table from lm(), glm(), fixest, or similar models, or when a table in a paper has to be changed or fixed.
---

# Regression tables with papertable

`reg_table()` makes the table and `save_tex()` saves it for LaTeX. Everything else is modelsummary (content) and tinytable (look).

## Rules

- Never edit a `.tex` file that R wrote, and never type a number from a model. Change the R code and run it again.
- Don't guess arguments. Read `?papertable::reg_table`, `?modelsummary::modelsummary`, or `?tinytable::style_tt` in the installed version.
- Choices about the analysis belong to the user: which standard errors, which controls, which models. Ask if they are not clear, and say in `note` what was used.
- `note` must match the code. If `vcov` changes, change the note too.

## Steps

1. Look up the names of the coefficients: `names(coef(model))`.
2. Write `labels` in the order of the rows. Coefficients without a label are not shown.
3. Print the table. In a script it prints as text, so you can read it without opening a file.
4. Save it with `save_tex()`, or print it in a Quarto chunk.
5. Compile the paper, and look at the page.

```r
library(papertable)

models <- list(
  "(1)" = lm(mpg ~ wt, data = mtcars),
  "(2)" = lm(mpg ~ wt + hp, data = mtcars)
)
labels <- c(wt = "Weight (1,000 lbs)", hp = "Horsepower")

table <- reg_table(
  models,
  labels,
  note = c(
    "*Source:* Motor Trend, 1974.",
    "*Note:* OLS. Robust standard errors (HC2)."
  ),
  vcov = "HC2"
)
table
save_tex(table, "tables/cars.tex")
```

## In the paper

LaTeX, with LuaLaTeX or pdfLaTeX. Title and label belong in the paper, not in R, and `\label` comes after `\caption`:

```latex
% before \begin{document}
\usepackage{tabularray}
\UseTblrLibrary{siunitx}
% title: bold number, on the left
\usepackage[labelfont=bf,labelsep=period,
  singlelinecheck=off,position=top]{caption}

\begin{table}
  \caption{Weight and Fuel Efficiency}
  \label{tab:cars}
  \input{tables/cars}
\end{table}
```

Quarto, for HTML and PDF. The label has to start with `tbl-`, and the file needs no preamble:

````markdown
```{r}
#| label: tbl-cars
#| tbl-cap: "Weight and Fuel Efficiency"
#| message: false
table
```
````

## Common changes

| The user wants | Write |
| --- | --- |
| robust or clustered standard errors | `vcov = "HC2"` or `vcov = ~country` (needs sandwich) |
| confidence intervals | `statistic = "conf.int"` |
| no stars | `stars = FALSE` |
| other levels | `stars = c("+" = .1, "*" = .05, "**" = .01)` |
| odds ratios | `exponentiate = TRUE`, and say so in `note` |
| a row for the reference category of a factor | `include_reference = TRUE`, and a label for it, such as `regionSantiago = "Santiago (reference)"` |
| a heading above the levels of a factor | `add_rows`: a data frame with the heading in the first column, `""` for each model, and `attr(headings, "position") <- 1`. Then indent the levels with `tinytable::style_tt(i = 2:4, j = 1, indent = 1)`. Not `group_tt(i = )`: the line above *N* stays behind |
| fixed effects as a row | `fixest::feols(y ~ x \| country)` with `rows = c("FE: country" = "Country fixed effects")` |
| another measure of fit | `rows = c(logLik = "Log likelihood")` |
| names for `rows` | `names(modelsummary::get_gof(model))` |
| bold, color, lines | `table \|> tinytable::style_tt(i = 1, bold = TRUE)` |

Any other argument of `modelsummary()` except `output` works in `reg_table()` and replaces its default.

## Messages and errors

- `Not in any model: "hp"`: the label or row is not in the table. That is fine if `labels` is shared by several tables. Otherwise it is a typo.
- `None of the labels is in model "(2)"`: each model needs at least one labeled coefficient. The error lists the names in the model.
- LaTeX says `Environment talltblr undefined` or `Undefined control sequence`: lines are missing from the preamble. The comment at the top of the `.tex` file lists all that this table needs. Color and underlined text need more than the two lines above.
- `Too small for the number of decimals`: the row shows `< 0.001`, because the unit of the variable is too small. Suggest a larger one, such as income in 1,000 dollars, and change the label too.
