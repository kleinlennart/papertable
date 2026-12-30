# An example with survey data

This example goes from a survey to two finished tables. Render it as a
web page or as a PDF: the code is the same for both.

The data are from the US [General Social Survey](https://gss.norc.org)
(GSS). They come with
[{carData}](https://cran.r-project.org/package=carData), so you can run
everything here yourself.[^1]

``` r

library(papertable)
library(tidyverse)

gss <- carData::GSSvocab |>
  # Keep people who answered all the questions used here
  drop_na(vocab, educ, year, age, gender, nativeBorn) |>
  mutate(age = age / 10)
```

27,360 of 28,867 people remain.
[`report::report_sample()`](https://easystats.github.io/report/reference/report_sample.html)
describes them:

``` r

gss |>
  select(
    "Right answers" = vocab,
    "Years of education" = educ,
    "Age in decades" = age,
    Gender = gender,
    "Born in the US" = nativeBorn
  ) |>
  report::report_sample()
```

    # Descriptive Statistics

    Variable                     |      Summary
    -------------------------------------------
    Mean Right answers (SD)      |  6.00 (2.10)
    Mean Years of education (SD) | 13.16 (3.01)
    Mean Age in decades (SD)     |  4.57 (1.74)
    Gender [male], %             |         43.3
    Born in the US [yes], %      |         91.4

## Three linear models

Do people with more education know more words? The GSS asks for the
meaning of ten words and counts the right answers.

The first model has only education. The second compares people within
the same survey year. The third adds age, gender, and place of birth.

``` r

models <- list(
  "(1)" = lm(vocab ~ educ, data = gss),
  "(2)" = fixest::feols(vocab ~ educ | year, data = gss),
  "(3)" = fixest::feols(
    vocab ~ educ + age + gender + nativeBorn | year,
    data = gss
  )
)
```

Every row needs a name that readers understand. Without labels,
[`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.html)
stops and suggests some:

``` r

reg_table(models)
```

    Error in `reg_table()`:
    ! `labels` is missing: the names of the rows.
    ℹ Start with these, and change the names:

    labels <- c(
      educ = "Educ",
      age = "Age",
      gender = "Gender",          # 2 levels, reference: female
      nativeBorn = "Native born"  # 2 levels, reference: no
    )

Copy them, and change the names:

``` r

labels <- c(
  educ = "Education (years)",
  age = "Age (decades)",
  gender = "Gender",
  nativeBorn = "Born in the US"
)

vocabulary <- reg_table(
  models,
  labels,
  note = c(
    "*Source:* General Social Survey, 1978–2016.",
    "*Note:* OLS, unweighted. Standard errors clustered by year."
  ),
  rows = c("FE: year" = "Year fixed effects"),
  vcov = ~year
)
```

``` r

vocabulary
```

|  | \(1\) | \(2\) | \(3\) |
|----|----|----|----|
| Education (years) | 0.335\*\*\* | 0.341\*\*\* | 0.352\*\*\* |
|  | (0.009) | (0.009) | (0.013) |
| Age (decades) |  |  | 0.147\*\*\* |
|  |  |  | (0.010) |
| Gender: male (ref. female) |  |  | −0.137\*\*\* |
|  |  |  | (0.023) |
| Born in the US: yes (ref. no) |  |  | 0.782\*\*\* |
|  |  |  | (0.068) |
| Year fixed effects |  | Yes | Yes |
| *N* | 27,360 | 27,360 | 27,360 |
| R² | 0.23 | 0.23 | 0.26 |
| *Source:* General Social Survey, 1978–2016. |  |  |  |
| *Note:* OLS, unweighted. Standard errors clustered by year. |  |  |  |
| \* *p* \< .05; \*\* *p* \< .01; \*\*\* *p* \< .001 (two-tailed) |  |  |  |

Table 1: Education and Vocabulary

Each additional year of education goes with 0.335 more right answers
([Table 1](#tbl-vocabulary), model 1). The other two models change
little.

For a LaTeX paper, save the same table with
[`save_tex()`](https://kleinlennart.github.io/papertable/reference/save_tex.html):

``` r

save_tex(vocabulary, "tables/vocabulary.tex")
```

    ✔ Saved 'tables/vocabulary.tex'.
    ℹ In the paper: `\input{tables/vocabulary}`
    ℹ The paper needs these lines before `\begin{document}`:
      \usepackage{tabularray}
      \UseTblrLibrary{siunitx}

Age is in decades for a reason. Vocabulary may grow with age and shrink
again later, so you might add age squared to the model. With age in
years,
[`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.html)
says:

    ℹ Too small for the number of decimals: "Age squared".
      Use a larger unit before the model, such as income in 1,000 dollars, age in
      decades, or population in millions.

The table shows such a number as \> −0.001, never as 0.000. In decades,
the same coefficient is −0.035, which readers can use.

## A logit model, with other choices

{papertable} also works with other kinds of models. This one uses the
[British Election Panel
Study](https://www.britishelectionstudy.com/data-object/1997-2001-bes-panel-study/),
also from [{carData}](https://cran.r-project.org/package=carData): who
votes for the Conservatives?[^2]

Here, the table shows odds ratios with confidence intervals and no
stars. A logit model has no R², so `rows` adds the log likelihood.

``` r

beps <- carData::BEPS |>
  mutate(conservative = vote == "Conservative")

logit <- glm(
  conservative ~ Europe + economic.cond.national + age,
  data = beps,
  family = binomial
)

reg_table(
  logit,
  labels = c(
    Europe = "Against European integration (1–11)",
    economic.cond.national = "View of the economy (1–5)",
    age = "Age (years)"
  ),
  note = c(
    "*Source:* British Election Panel Study, 1997–2001.",
    "*Note:* Logit. Odds ratios with 95% confidence intervals."
  ),
  rows = c(logLik = "Log likelihood"),
  digits = 2,
  stars = FALSE,
  exponentiate = TRUE,
  statistic = "conf.int"
)
```

|                                                           | \(1\)          |
|-----------------------------------------------------------|----------------|
| Against European integration (1–11)                       | 1.31           |
|                                                           | \[1.26, 1.37\] |
| View of the economy (1–5)                                 | 0.50           |
|                                                           | \[0.43, 0.57\] |
| Age (years)                                               | 1.01           |
|                                                           | \[1.01, 1.02\] |
| *N*                                                       | 1,525          |
| Log likelihood                                            | −761.13        |
| *Source:* British Election Panel Study, 1997–2001.        |                |
| *Note:* Logit. Odds ratios with 95% confidence intervals. |                |

Table 2: Attitudes to Europe and the Conservative Vote

One more point against European integration goes with 31% higher odds of
voting Conservative ([Table 2](#tbl-conservative)).

[^1]: To see what each variable means, type
    [`?carData::GSSvocab`](https://rdrr.io/pkg/carData/man/GSSvocab.html)
    in the R console. This opens the help page of the data.

[^2]: The variables are explained in
    [`?carData::BEPS`](https://rdrr.io/pkg/carData/man/BEPS.html).
