

<!-- README.md is made from README.qmd. Edit that file, then run devtools::build_readme() -->

# {papertable}

<!-- badges: start -->

[![R-CMD-check](https://github.com/kleinlennart/papertable/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/kleinlennart/papertable/actions/workflows/R-CMD-check.yaml)
[![LaTeX and
Quarto](https://github.com/kleinlennart/papertable/actions/workflows/latex.yaml/badge.svg)](https://github.com/kleinlennart/papertable/actions/workflows/latex.yaml)
[![Website](https://img.shields.io/badge/website-papertable-009edb.svg)](https://kleinlennart.github.io/papertable/)
[![License:
MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/kleinlennart/papertable/blob/main/LICENSE.md)
<!-- badges: end -->

<a href="https://kleinlennart.github.io/papertable/"><img src="man/figures/banner.png" width="100%" alt="papertable, an R package for publication-ready tables, with hints that help you and your agent get them right. Next to it, two pages of a paper with a descriptive and a regression table" /></a>

**{papertable}** turns regression models, and the data behind them, into
publication-ready tables for LaTeX and Quarto. You name the rows, and it
takes care of the rest: standard errors, stars, notes, and a clean
layout. No number is copied by hand, to ensure reproducibility.

The defaults work well for papers in the social sciences and many other
fields, and you can change every one of them.

## Install

``` r
# install.packages("pak")
pak::pak("kleinlennart/papertable")
```

## One table for LaTeX and Quarto

You write the table once. These lines use data that come with R:

``` r
library(papertable)

models <- list(
  "(1)" = lm(mpg ~ wt, data = mtcars),
  "(2)" = lm(mpg ~ wt + hp, data = mtcars)
)

# One line for each row: variable = "what the table shows"
labels <- c(
  wt = "Weight (1,000 lbs)",
  hp = "Horsepower"
)

table <- reg_table(
  models,
  labels,
  note = c("*Source:* Motor Trend, 1974.", "*Note:* OLS.")
)
```

The same `table` now works in a LaTeX paper and in a Quarto document.
Nothing in the code above changes:

| LaTeX paper (PDF) | Quarto page (HTML) |
|:--:|:--:|
| `save_tex(table, "tables/cars.tex")` | `table` |
| <img src="man/figures/table-latex.png" width="380" alt="A regression table with two models in a LaTeX paper"> | <img src="man/figures/table-quarto.png" width="380" alt="The same table on a web page made with Quarto"> |

You can use the same `labels` for every table.

It works with the models that [{modelsummary}](https://modelsummary.com)
can read, such as those from [`lm()`](https://rdrr.io/r/stats/lm.html),
[`glm()`](https://rdrr.io/r/stats/glm.html), and
[`fixest::feols()`](https://lrberge.github.io/fixest/reference/feols.html).

## Describe the sample

`desc_table()` makes the table that comes before the results: who is in
the data? It takes labels in the same way, and shows numbers and
categories in two parts.

``` r
women <- infert |>
  transform(
    education = factor(
      education,
      labels = c("0–5 years", "6–11 years", "12 or more years")
    ),
    group = ifelse(case == 1, "Infertile", "Controls")
  )

about <- c(
  age = "Age",
  parity = "Number of births",
  education = "Education"
)

sample <- desc_table(women, about)
groups <- desc_table(women, about, by = "group", total = FALSE)
```

| Everyone | By group |
|:--:|:--:|
| `desc_table(women, about)` | `desc_table(women, about, by = "group", …)` |
| <img src="man/figures/sample.png" width="380" alt="A descriptive table with the mean, standard deviation, minimum, and maximum of age and number of births, and the number and percentage of women for each level of education"> | <img src="man/figures/groups.png" width="380" alt="The same table with columns for women who are infertile and for the controls"> |

A model leaves out everyone with a missing value, so the people behind
the results can differ from the sample.
`desc_table(data, labels, models = models)` shows both side by side. The
article [Know your
sample](https://kleinlennart.github.io/papertable/articles/know-your-sample.html)
explains how to find out who is missing.

## It helps while you work

{papertable} is a nudge: it points you to good practice, and never
stands in your way.

You don’t need to know what the rows are called in the model. Leave out
the labels, and `reg_table()` suggests some to copy:

``` r
births <- lm(parity ~ education + age, data = infert)
reg_table(births)
#> Error in `reg_table()`:
#> ! `labels` is missing: the names of the rows.
#> ℹ Start with these, and change the names:
#> 
#> labels <- c(
#>   education = "Education",  # 3 levels, reference: 0-5yrs
#>   age = "Age"
#> )
```

It also tells you when something could confuse your readers, and shows
the code that fixes it:

``` r
births_table <- reg_table(
  births,
  c(education = "Education", age = "Age (years)")
)
#> ! The reference for `education` is a small group: "0-5yrs" (4.8% of the data).
#>   [small-reference]
#> ℹ Every coefficient is a comparison with it.
#> ℹ Which group fits depends on the research question.
#> ℹ The largest others: "6-11yrs" (48.4%) and "12+ yrs" (46.8%).
#> ℹ Set the reference, and fit the model again:
#> 
#>   infert <- infert |>
#>     mutate(education = fct_relevel(education, <reference>))
```

The table is made anyway. Other hints are about models that don’t use
the same observations, levels that look like codes, numbers that are too
small, or a label that is in none of the models. They are for you, not
for your readers: in Quarto, they appear in the terminal, never in the
document. See [all
hints](https://kleinlennart.github.io/papertable/articles/hints.html),
each with a small example.

## Details it gets right

{papertable} is opinionated. You can set up much of this in other
packages too, but here it is the default. The style is based on the
[Style
Manual](https://connect.apsanet.org/stylemanual/wp-content/uploads/sites/43/2023/12/Style-Manual-for-Political-Science-December-2023-Revision.pdf)
of the American Political Science Association (APSA), and it suits other
fields too:

- **Stars that mean what readers expect:** .05, .01, and .001, as in the
  APSA manual. In
  [{stargazer}](https://cran.r-project.org/package=stargazer) and
  [`fixest::etable()`](https://lrberge.github.io/fixest/reference/etable.html),
  one star means *p* \< .1 unless you change it.
- **Notes in a clear order:** *Source:* and *Note:* in italics, each on
  its own line, and the stars last: \* *p* \< .05; \*\* *p* \< .01;
  \*\*\* *p* \< .001 (two-tailed). There is no zero before the point,
  and the line follows when you change `stars`.
- **A real minus sign:** −5.344, not -5.344 with a hyphen.
- **No 0.000:** a coefficient that is too small for three decimals shows
  as \< 0.001, and a message suggests a larger unit. A small *p*-value
  is \< .001.
- **Consistent numbers:** three decimals for coefficients (0.040, not
  0.04), two for R², means, and standard deviations, one for
  percentages, and a comma in large numbers (27,360). The minimum and
  maximum of whole numbers have no decimals.
- **Standard errors where they belong:** each one is close to its
  coefficient, with more space before the next row.
- **Only the rows you need:** coefficients you have named, fixed
  effects, *N*, and R². No AIC, BIC, F, or RMSE unless you ask.
- **Categories with their reference:** one label, `region = "Region"`,
  makes a heading, a row for each region, and a dash for the one that
  all others are compared with. See [an
  example](https://kleinlennart.github.io/papertable/articles/categorical-variables.html).
- **Readable fixed effects:** “Year fixed effects: Yes” by itself, not
  `FE: year` and an X.
- **Numbers and categories kept apart:** a descriptive table shows the
  mean and standard deviation of numbers in one part, and *n* and % of
  categories in another, each with its own headings.
- ***n* is not *N*:** *N* is the total, *n* is the number for one
  variable or category.
- **Special characters are safe:** a `%`, `&`, or `_` in a label or note
  doesn’t break the LaTeX document.
- **No guessing about the preamble:** `save_tex()` lists the LaTeX lines
  that the paper needs, at the top of the file.

## Put it in the paper

### LaTeX

Save the table, and load it in the paper. Title and label stay in the
paper, so you can run R again without losing them.

``` r
save_tex(table, "tables/cars.tex")
```

``` latex
% before \begin{document}
\usepackage{tabularray}
\UseTblrLibrary{siunitx}
% title: bold number, on the left
\usepackage[labelfont=bf,labelsep=period,
  singlelinecheck=off,position=top]{caption}

% where the table goes
\begin{table}
  \caption{Weight and Fuel Efficiency}
  \label{tab:cars}
  \input{tables/cars}
\end{table}
```

It works with both common ways to compile a paper, LuaLaTeX and
pdfLaTeX.

<details><summary>The file R writes: <code>tables/cars.tex</code></summary>

``` latex
% Made with papertable. Don't edit this file: change the R code, run it again.
% The paper needs these lines before \begin{document}:
%   \usepackage{tabularray}
%   \UseTblrLibrary{siunitx}
\begin{talltblr}[         %% tabularray outer open
entry=none,label=none,
note{}={\emph{Source:} Motor Trend, 1974.},
note{{}}={\emph{Note:} OLS.},
note{{}{}}={* \emph{p} \textless{} .05; ** \emph{p} \textless{} .01; *** \emph{p} \textless{} .001 (two-tailed)},
]                     %% tabularray outer close
{                     %% tabularray inner open
colspec={Q[]Q[]Q[]},
hline{2}={1-3}{solid, black, 0.05em},
hline{6}={1-3}{solid, black, 0.05em},
hline{1}={1-3}{solid, black, 0.08em},
hline{8}={1-3}{solid, black, 0.08em},
column{2-3}={}{halign=c},
column{1}={}{halign=l},
row{2,4}={belowsep=0pt},
row{3,5}={abovesep=0pt},
}                     %% tabularray inner close
& (1) & (2) \\
Weight (1,000 lbs) & $-$5.344*** & $-$3.878*** \\
& (0.559) & (0.633) \\
Horsepower &  & $-$0.032** \\
&  & (0.009) \\
\emph{N} & 32 & 32 \\
R² & 0.75 & 0.83 \\
\end{talltblr}
```

</details>

### Quarto

In a [Quarto](https://quarto.org) document, print the table in a chunk.
It works for HTML and PDF, without a saved file.

```` markdown
```{r}
#| label: tbl-cars
#| tbl-cap: "Weight and Fuel Efficiency"
table
```

As @tbl-cars shows, ...
````

## Change it

The defaults are a choice, and you can change every one of them:

``` r
reg_table(models, labels, digits = 2)
reg_table(models, labels, stars = FALSE)

# Robust standard errors, or clustered ones
reg_table(models, labels, vcov = "HC2")
reg_table(models, labels, vcov = ~cyl)

# Confidence intervals instead of standard errors
reg_table(models, labels, statistic = "conf.int")

# One row for the controls: "Controls: Yes"
reg_table(models, labels["wt"], controls = "hp")

# Less space between the rows, for a long table
reg_table(models, labels, compact = TRUE)

# Another measure of fit
reg_table(models, labels, rows = c(aic = "AIC"))

# Trade in the EU, with a model from {fixest}. The table gets two more rows:
# "Country fixed effects: Yes" and "Year fixed effects: Yes"
trade <- transform(fixest::trade, country = Destination, year = Year)
fe <- fixest::feols(log(Euros) ~ log(dist_km) | country + year, data = trade)
reg_table(fe, c("log(dist_km)" = "Distance in km (log)"))
```

Every argument of
[`modelsummary::modelsummary()`](https://modelsummary.com/man/modelsummary.html)
except `output` works here and replaces the default. For colors or
lines, go on with
[{tinytable}](https://vincentarelbundock.github.io/tinytable/):

``` r
table |>
  tinytable::style_tt(i = 1, bold = TRUE)
```

<img src="man/figures/table-bold.png" width="410" alt="The regression table with the row for weight in bold">

## Working with an agent

Copy these lines into the `AGENTS.md` or `CLAUDE.md` of your paper:

``` text
- Regression tables come from papertable::reg_table(), and descriptive tables
  from papertable::desc_table(). Before using it, read the
  file system.file("skills/papertable/SKILL.md", package = "papertable").
- Never edit files in tables/. Change the R code and run it again.
- After a change, compile the paper and look at the table.
```

The file is a short guide for agents that comes with the package.

## Acknowledgments

{papertable} is a thin layer on top of other people’s work:

- [{modelsummary}](https://modelsummary.com) builds the table, and
  [{tinytable}](https://vincentarelbundock.github.io/tinytable/) styles
  it. Thanks to [Vincent Arel-Bundock](https://arelbundock.com), who
  wrote both, and to everyone who contributed.
- [{parameters}](https://easystats.github.io/parameters/) and
  [{performance}](https://easystats.github.io/performance/) read the
  numbers from the models. Thanks to the
  [easystats](https://easystats.github.io/easystats/) team: Daniel
  Lüdecke, Dominique Makowski, Mattan S. Ben-Shachar, Indrajeet Patil,
  and [many others](https://github.com/easystats).
- The hints are partly inspired by [Correct, transparent, and
  reproducible data
  agents](https://opensource.posit.co/blog/2026-10-09_ai-newsletter/) by
  Sara Altman and Simon Couch at Posit. One of its principles is “Help
  the agent be correct”.
