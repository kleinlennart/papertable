# An example with survey data

This example goes from a survey to two finished tables. Render it as a
web page or as a PDF: the code is the same for both.

The data are from the US General Social Survey (GSS). They come with the
package {carData}, so you can run everything here yourself.

``` r

library(papertable)

# Keep only people who answered every question
gss <- na.omit(carData::GSSvocab)
gss$age <- gss$age / 10
```

27,360 of 28,867 people remain.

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

To name the rows, you need the names in the model. This is how to look
them up:

``` r

names(coef(models[["(3)"]]))
```

    [1] "educ"          "age"           "gendermale"    "nativeBornyes"

Now the table:

``` r

labels <- c(
  educ = "Education (years)",
  age = "Age (decades)",
  gendermale = "Man",
  nativeBornyes = "Born in the US"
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
| Man |  |  | −0.137\*\*\* |
|  |  |  | (0.023) |
| Born in the US |  |  | 0.782\*\*\* |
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

For a LaTeX paper, save the same table:

``` r

save_tex(vocabulary, "tables/vocabulary.tex")
```

    ✔ Saved 'tables/vocabulary.tex'.
    ℹ In the paper: `\input{tables/vocabulary}`
    ℹ The paper needs these lines before `\begin{document}`:
      \usepackage{tabularray}
      \UseTblrLibrary{siunitx}

## A logit model, with other choices

{papertable} also works with other kinds of models. This one uses the
British Election Panel Study, also from {carData}: who votes for the
Conservatives?

Here, the table shows odds ratios with confidence intervals and no
stars. A logit model has no R², so `rows` adds the log likelihood.

``` r

beps <- carData::BEPS
beps$conservative <- beps$vote == "Conservative"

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
