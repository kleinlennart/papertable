# Make a regression table

`reg_table()` turns one or more regression models into a table that is
ready for a paper. It shows the coefficients you name, their standard
errors in parentheses, stars for significance, and the number of
observations. The style follows the American Political Science
Association (APSA).

## Usage

``` r
reg_table(
  models,
  labels,
  note = NULL,
  rows = NULL,
  digits = 3,
  stars = c(`*` = 0.05, `**` = 0.01, `***` = 0.001),
  include_reference = TRUE,
  controls = NULL,
  compact = FALSE,
  ...
)
```

## Arguments

- models:

  A model, or a list of models. The names of the list are the column
  titles. Without names, the columns are (1), (2), and so on. Any model
  that modelsummary can read works, such as those from
  [`lm()`](https://rdrr.io/r/stats/lm.html),
  [`glm()`](https://rdrr.io/r/stats/glm.html), or
  [`fixest::feols()`](https://lrberge.github.io/fixest/reference/feols.html).

- labels:

  The rows of the table, in order:
  `c(name_in_model = "Name in the table")`. For a categorical variable,
  use the name of the variable. Coefficients without a label are not
  shown. If a label is in none of the models, a message tells you, so
  you can use the same labels for all tables and still notice a typo.
  Without `labels`, `reg_table()` stops and suggests some to copy.

- note:

  One or more lines below the table, in Markdown: `*Source:*` prints in
  italics.

- rows:

  More rows below the coefficients, written like `labels`:
  `c(aic = "AIC")`.

- digits:

  Number of decimal places. A number that is too small for them shows as
  \< 0.001, or as \> -0.001 if it is negative, and a message names its
  row. A larger unit helps, such as income in 1,000 dollars, age in
  decades, or population in millions.

- stars:

  The stars and their significance levels. The line that explains them
  follows by itself. `FALSE` turns both off.

- include_reference:

  Show a row for the reference category? With `FALSE`, the heading names
  it instead: "Region (reference: North)".

- controls:

  Variables to sum up in one row, such as `c("age", "income")`. The row
  "Controls" says Yes for each model that has all of them. For several
  rows with their own names, use a list:
  `list("Demographic controls" = c("age", "gender"), "Region controls" = "region")`.

- compact:

  Less space between the rows? This helps a long table fit on one page.

- ...:

  More arguments for
  [`modelsummary::modelsummary()`](https://modelsummary.com/man/modelsummary.html),
  all except `output`.

## Value

A tinytable.

## Details

The same table works in a LaTeX paper (see
[`save_tex()`](https://kleinlennart.github.io/papertable/reference/save_tex.md))
and in a Quarto document, as HTML or PDF. In a script or the terminal,
it prints as text.

In Quarto, print the table in a chunk. Give the chunk a label that
starts with `tbl-`, and write the title as `tbl-cap`.

## Change the table

Everything you add in `...` goes to
[`modelsummary::modelsummary()`](https://modelsummary.com/man/modelsummary.html)
and replaces the default of `reg_table()`. Some common changes:

|                               |                          |
|-------------------------------|--------------------------|
| To get                        | Add                      |
| robust standard errors        | `vcov = "HC2"`           |
| clustered standard errors     | `vcov = ~country`        |
| confidence intervals          | `statistic = "conf.int"` |
| odds ratios for a logit model | `exponentiate = TRUE`    |

Robust and clustered standard errors need the sandwich package.

The result is a tinytable, so you can go on with functions such as
[`tinytable::style_tt()`](https://vincentarelbundock.github.io/tinytable/man/style_tt.html).

## Categorical variables

For a variable such as region or education, one label is enough:
`region = "Region"`. The table shows a heading with the levels below it.
The reference category, which all others are compared with, gets a row
of its own with a dash. A variable with two levels takes one row:
"Gender: male (ref. female)".

The levels show as they are in the data, and the first one is the
reference. Change both before the model, for example with `fct_recode()`
and `fct_relevel()` from the forcats package.

Ordered factors, other contrasts, and interactions have no single
reference. Their rows show with the names from the model, and a message
tells you how to label them.

## Hints

`reg_table()` tells you when something could confuse readers, such as a
small reference category or levels that look like codes, and shows the
code that fixes it. These hints never stop the table. While Quarto or R
Markdown renders, they appear in the log, not in the document.

One hint is about the models themselves. With missing values, each model
uses only the observations that have a value for all of its variables.
So a model with more variables may use fewer people, and its
coefficients can differ for that reason alone. The hint names the
variables, and shows how to fit all models to the same data. Models for
different groups, such as women and men, have no hint.

## Long tables

A table with many rows may not fit on one page. `compact = TRUE` puts
less space between the rows, and nothing else changes.
[`save_tex()`](https://kleinlennart.github.io/papertable/reference/save_tex.md)
tells you when a table is probably too tall.

For a short table in the text, show the controls as one row instead of
one row for each. Leave them out of `labels`, and name them in
`controls`:

    reg_table(models, labels, controls = c("age", "income"))

You can also put the standard errors next to the coefficients, in the
same row. The columns get wider, so this suits tables with few models:

    reg_table(
      models,
      labels,
      estimate = "{estimate}{stars} ({std.error})",
      statistic = NULL
    )

To change the space between the rows in all tables of a LaTeX paper, add
this line before `\begin{document}`. It needs the name `talltblr`, the
kind of table that `reg_table()` makes:

    \SetTblrInner[talltblr]{rowsep=1pt}

## More rows below the coefficients

*N* and R² appear by themselves, R² only for models that have one. With
`rows`, you add others by their name in modelsummary. Common names are
`"logLik"`, `"aic"`, `"bic"`, and `"adj.r.squared"`. To see all names
for a model, run `names(modelsummary::get_gof(model))`.

The fixed effects of a fixest model also appear by themselves, above
*N*: "Country fixed effects: Yes" for `feols(y ~ x | country)`. The name
comes from the variable. If it is not a common one, such as `cty_id`, a
message shows how to change it:
`rows = c("FE: cty_id" = "Country fixed effects")`.

## See also

[`save_tex()`](https://kleinlennart.github.io/papertable/reference/save_tex.md)
to save the table for a LaTeX paper.

## Examples

``` r
models <- list(
  "(1)" = lm(mpg ~ wt, data = mtcars),
  "(2)" = lm(mpg ~ wt + hp, data = mtcars)
)
labels <- c(wt = "Weight (1,000 lbs)", hp = "Horsepower")

reg_table(
  models,
  labels,
  note = c("*Source:* Motor Trend, 1974.", "*Note:* OLS.")
)

    
      // The table is complete without scripts. Only adapt rules to live theme changes.
      if (window.TinyTableRules) {
        window.TinyTableRules.tables.add("tinytable_633haaubuk6oar0vaj67");
        window.addEventListener("load", window.TinyTableRules.watch, { once: true });
      }
    

    #tinytable_633haaubuk6oar0vaj67 td.tinytable_css_1, #tinytable_633haaubuk6oar0vaj67 th.tinytable_css_1 {  position: relative; --border-bottom: 1; --border-left: 0; --border-right: 0; --border-top: 0; --line-color-bottom: var(--tt-line-color); --line-color-left: var(--tt-line-color); --line-color-right: var(--tt-line-color); --line-color-top: var(--tt-line-color); --line-width-bottom: 0.08em; --line-width-left: 0.1em; --line-width-right: 0.1em; --line-width-top: 0.1em; --line-type-bottom: solid; --line-type-left: solid; --line-type-right: solid; --line-type-top: solid; --trim-bottom-left: 0%; --trim-bottom-right: 0%; --trim-left-bottom: 0%; --trim-left-top: 0%; --trim-right-bottom: 0%; --trim-right-top: 0%; --trim-top-left: 0%; --trim-top-right: 0%; ; text-align: center }
    #tinytable_633haaubuk6oar0vaj67 td.tt-s2, #tinytable_633haaubuk6oar0vaj67 th.tt-s2 { position: relative; text-align: center }
    #tinytable_633haaubuk6oar0vaj67 td.tinytable_css_3, #tinytable_633haaubuk6oar0vaj67 th.tinytable_css_3 {  position: relative; --border-bottom: 1; --border-left: 0; --border-right: 0; --border-top: 0; --line-color-bottom: var(--tt-line-color); --line-color-left: var(--tt-line-color); --line-color-right: var(--tt-line-color); --line-color-top: var(--tt-line-color); --line-width-bottom: 0.05em; --line-width-left: 0.1em; --line-width-right: 0.1em; --line-width-top: 0.1em; --line-type-bottom: solid; --line-type-left: solid; --line-type-right: solid; --line-type-top: solid; --trim-bottom-left: 0%; --trim-bottom-right: 0%; --trim-left-bottom: 0%; --trim-left-top: 0%; --trim-right-bottom: 0%; --trim-right-top: 0%; --trim-top-left: 0%; --trim-top-right: 0%; ; text-align: center; padding-top: 0 }
    #tinytable_633haaubuk6oar0vaj67 td.tt-s4, #tinytable_633haaubuk6oar0vaj67 th.tt-s4 { position: relative; text-align: center; padding-top: 0 }
    #tinytable_633haaubuk6oar0vaj67 td.tt-s5, #tinytable_633haaubuk6oar0vaj67 th.tt-s5 { position: relative; text-align: center; padding-bottom: 0 }
    #tinytable_633haaubuk6oar0vaj67 td.tinytable_css_6, #tinytable_633haaubuk6oar0vaj67 th.tinytable_css_6 {  position: relative; --border-bottom: 1; --border-left: 0; --border-right: 0; --border-top: 1; --line-color-bottom: var(--tt-line-color); --line-color-left: var(--tt-line-color); --line-color-right: var(--tt-line-color); --line-color-top: var(--tt-line-color); --line-width-bottom: 0.05em; --line-width-left: 0.1em; --line-width-right: 0.1em; --line-width-top: 0.08em; --line-type-bottom: solid; --line-type-left: solid; --line-type-right: solid; --line-type-top: solid; --trim-bottom-left: 0%; --trim-bottom-right: 0%; --trim-left-bottom: 0%; --trim-left-top: 0%; --trim-right-bottom: 0%; --trim-right-top: 0%; --trim-top-left: 0%; --trim-top-right: 0%; ; text-align: center }
    #tinytable_633haaubuk6oar0vaj67 td.tinytable_css_7, #tinytable_633haaubuk6oar0vaj67 th.tinytable_css_7 {  position: relative; --border-bottom: 1; --border-left: 0; --border-right: 0; --border-top: 0; --line-color-bottom: var(--tt-line-color); --line-color-left: var(--tt-line-color); --line-color-right: var(--tt-line-color); --line-color-top: var(--tt-line-color); --line-width-bottom: 0.08em; --line-width-left: 0.1em; --line-width-right: 0.1em; --line-width-top: 0.1em; --line-type-bottom: solid; --line-type-left: solid; --line-type-right: solid; --line-type-top: solid; --trim-bottom-left: 0%; --trim-bottom-right: 0%; --trim-left-bottom: 0%; --trim-left-top: 0%; --trim-right-bottom: 0%; --trim-right-top: 0%; --trim-top-left: 0%; --trim-top-right: 0%; ; text-align: left }
    #tinytable_633haaubuk6oar0vaj67 td.tt-s8, #tinytable_633haaubuk6oar0vaj67 th.tt-s8 { position: relative; text-align: left }
    #tinytable_633haaubuk6oar0vaj67 td.tinytable_css_9, #tinytable_633haaubuk6oar0vaj67 th.tinytable_css_9 {  position: relative; --border-bottom: 1; --border-left: 0; --border-right: 0; --border-top: 0; --line-color-bottom: var(--tt-line-color); --line-color-left: var(--tt-line-color); --line-color-right: var(--tt-line-color); --line-color-top: var(--tt-line-color); --line-width-bottom: 0.05em; --line-width-left: 0.1em; --line-width-right: 0.1em; --line-width-top: 0.1em; --line-type-bottom: solid; --line-type-left: solid; --line-type-right: solid; --line-type-top: solid; --trim-bottom-left: 0%; --trim-bottom-right: 0%; --trim-left-bottom: 0%; --trim-left-top: 0%; --trim-right-bottom: 0%; --trim-right-top: 0%; --trim-top-left: 0%; --trim-top-right: 0%; ; text-align: left; padding-top: 0 }
    #tinytable_633haaubuk6oar0vaj67 td.tt-s10, #tinytable_633haaubuk6oar0vaj67 th.tt-s10 { position: relative; text-align: left; padding-top: 0 }
    #tinytable_633haaubuk6oar0vaj67 td.tt-s11, #tinytable_633haaubuk6oar0vaj67 th.tt-s11 { position: relative; text-align: left; padding-bottom: 0 }
    #tinytable_633haaubuk6oar0vaj67 td.tinytable_css_12, #tinytable_633haaubuk6oar0vaj67 th.tinytable_css_12 {  position: relative; --border-bottom: 1; --border-left: 0; --border-right: 0; --border-top: 1; --line-color-bottom: var(--tt-line-color); --line-color-left: var(--tt-line-color); --line-color-right: var(--tt-line-color); --line-color-top: var(--tt-line-color); --line-width-bottom: 0.05em; --line-width-left: 0.1em; --line-width-right: 0.1em; --line-width-top: 0.08em; --line-type-bottom: solid; --line-type-left: solid; --line-type-right: solid; --line-type-top: solid; --trim-bottom-left: 0%; --trim-bottom-right: 0%; --trim-left-bottom: 0%; --trim-left-top: 0%; --trim-right-bottom: 0%; --trim-right-top: 0%; --trim-top-left: 0%; --trim-top-right: 0%; ; text-align: left }
    

      
```
