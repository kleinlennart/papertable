# Know your sample: missing values and descriptive tables

A regression model uses only people who have a value for every variable
in it. R drops all others, and it is easy to miss.[^1] So the people
behind your results may not be the people in your survey, and two models
in one table may describe different people.

This example follows one survey from its missing values to two finished
tables, and shows who gets lost on the way.

## Who wanted eight more years?

In October 1988, Chile voted on eight more years under Augusto Pinochet.
A survey from April and May of that year asked 2,700 people how they
would vote. Which of them said yes?

The data come with
[{carData}](https://cran.r-project.org/package=carData), so you can run
everything here yourself.[^2]

``` r

library(papertable)
library(tidyverse)

chile <- carData::Chile |>
  select(vote, age, income, sex, education) |>
  mutate(
    vote = fct_recode(
      vote,
      Yes = "Y",
      No = "N",
      Undecided = "U",
      Abstain = "A"
    ),
    income = income / 1000,
    sex = fct_recode(sex, Female = "F", Male = "M"),
    education = education |>
      fct_recode(
        Primary = "P",
        Secondary = "S",
        Postsecondary = "PS"
      ) |>
      fct_relevel("Primary", "Secondary", "Postsecondary")
  )
```

## Look at the missing values first

[`visdat::vis_miss()`](https://docs.ropensci.org/visdat/reference/vis_miss.html)
draws the whole data set: one column for each variable, one thin line
for each person, and black where a value is missing. With
`cluster = TRUE`, people who lack the same answers are next to each
other.

``` r

visdat::vis_miss(chile, cluster = TRUE)
```

![A heat map of five variables and 2,700 people. Most of it is gray, for
values that are there. Black lines show missing values: 6 percent for
the vote, 4 percent for income, and almost none for age, gender, and
education.](know-your-sample_files/figure-html/fig-missing-1.png)

Figure 1: Missing Values in the Survey

Two questions have gaps: 168 people gave no answer about their vote, and
98 none about their income. Only 15 people lack both, so a model with
both variables loses almost the sum of the two.

But missing values are only half of the story. Look at the answers too:

``` r

chile |>
  count(vote)
```

           vote   n
    1   Abstain 187
    2        No 889
    3 Undecided 588
    4       Yes 868
    5      <NA> 168

The undecided and the people who would abstain gave an answer, but it is
neither yes nor no. A model of yes against no leaves them out as well:

``` r

chile <- chile |>
  mutate(
    yes = case_when(
      vote == "Yes" ~ TRUE,
      vote == "No" ~ FALSE
    )
  )
```

This choice costs far more people than the missing answers. Together,
943 of 2,700 people have no value for `yes`.

## Describe the sample

[`desc_table()`](https://kleinlennart.github.io/papertable/reference/desc_table.html)
makes the table that describes them. Every variable needs a name that
readers understand. Without labels, it stops and suggests some:

``` r

desc_table(chile)
```

    Error in `desc_table()`:
    ! `labels` is missing: the names of the variables.
    ℹ Start with these, and change the names:

    labels <- c(
      vote = "Vote",            # 4 levels
      age = "Age",
      income = "Income",
      sex = "Sex",              # 2 levels
      education = "Education",  # 3 levels
      yes = "Yes"
    )

Copy them, and change the names. The same labels work for the regression
table later.

``` r

labels <- c(
  yes = "Would vote yes",
  age = "Age",
  income = "Income (1,000 pesos)",
  sex = "Gender",
  education = "Education"
)

source <- "*Source:* FLACSO/Chile, April and May 1988."

desc_table(
  chile,
  labels,
  note = c(source, "*Note:* Yes as a share of yes and no.")
)
```

|                                             | *n*   | Mean  | SD    | Min  | Max    |
|---------------------------------------------|-------|-------|-------|------|--------|
| Age                                         | 2,699 | 38.55 | 14.76 | 18   | 70     |
| Income (1,000 pesos)                        | 2,602 | 33.88 | 39.50 | 2.50 | 200.00 |
|                                             | *n*   | %     |       |      |        |
| Would vote yes                              | 868   | 49.4  |       |      |        |
| Gender                                      |       |       |       |      |        |
| Female                                      | 1,379 | 51.1  |       |      |        |
| Male                                        | 1,321 | 48.9  |       |      |        |
| Education                                   |       |       |       |      |        |
| Primary                                     | 1,107 | 41.2  |       |      |        |
| Secondary                                   | 1,120 | 41.7  |       |      |        |
| Postsecondary                               | 462   | 17.2  |       |      |        |
| *N*                                         | 2,700 |       |       |      |        |
| *Source:* FLACSO/Chile, April and May 1988. |       |       |       |      |        |
| *Note:* Yes as a share of yes and no.       |       |       |       |      |        |

Table 1: The People in the Survey

The column *n* appears because some values are missing. It says how many
people gave an answer. The percentages also count only answers, so the
note says what the share of yes votes refers to.

## Who is missing?

If the people without a yes or no were like everyone else, leaving them
out would only make the sample smaller. With `by`, you can compare the
two groups:

``` r

chile |>
  mutate(answer = if_else(is.na(yes), "Neither", "Yes or no")) |>
  desc_table(
    labels[c("age", "income", "sex", "education")],
    by = "answer",
    total = FALSE,
    note = c(
      source,
      "*Note:* Neither: undecided, would abstain, or no answer."
    )
  )
```

|  | Neither |  | Yes or no |  |
|----|----|----|----|----|
|  | Mean | SD | Mean | SD |
| Age | 39.46 | 14.34 | 38.06 | 14.95 |
| Income (1,000 pesos) | 28.33 | 31.54 | 36.77 | 42.80 |
|  | *n* | % | *n* | % |
| Gender |  |  |  |  |
| Female | 536 | 56.8 | 843 | 48.0 |
| Male | 407 | 43.2 | 914 | 52.0 |
| Education |  |  |  |  |
| Primary | 419 | 44.6 | 688 | 39.3 |
| Secondary | 412 | 43.9 | 708 | 40.5 |
| Postsecondary | 108 | 11.5 | 354 | 20.2 |
| *N* | 943 |  | 1,757 |  |
| *Source:* FLACSO/Chile, April and May 1988. |  |  |  |  |
| *Note:* Neither: undecided, would abstain, or no answer. |  |  |  |  |

Table 2: People With and Without a Yes or No

They are not like everyone else. 57% of them are women, compared with
48% of those who said yes or no. They also have lower incomes, and a
smaller share has a postsecondary education ([Table 2](#tbl-answer)).

So a model of yes against no says something about people who had decided
between the two, and less about everyone in the survey.

## The sample and the models

Now the models. The second one adds income:

``` r

models <- list(
  "(1)" = glm(
    yes ~ age + sex + education,
    data = chile,
    family = binomial
  ),
  "(2)" = glm(
    yes ~ age + sex + education + income,
    data = chile,
    family = binomial
  )
)
```

Give
[`desc_table()`](https://kleinlennart.github.io/papertable/reference/desc_table.html)
the data and the model, and it shows both groups of people side by side:

``` r

desc_table(
  chile,
  labels,
  models = models["(2)"],
  note = c(source, "*Note:* Yes as a share of yes and no.")
)
```

|                                             | Sample |       | In the models |       |
|---------------------------------------------|--------|-------|---------------|-------|
|                                             | Mean   | SD    | Mean          | SD    |
| Age                                         | 38.55  | 14.76 | 38.07         | 14.89 |
| Income (1,000 pesos)                        | 33.88  | 39.50 | 36.82         | 42.84 |
|                                             | *n*    | %     | *n*           | %     |
| Would vote yes                              | 868    | 49.4  | 837           | 49.1  |
| Gender                                      |        |       |               |       |
| Female                                      | 1,379  | 51.1  | 815           | 47.8  |
| Male                                        | 1,321  | 48.9  | 889           | 52.2  |
| Education                                   |        |       |               |       |
| Primary                                     | 1,107  | 41.2  | 672           | 39.4  |
| Secondary                                   | 1,120  | 41.7  | 689           | 40.4  |
| Postsecondary                               | 462    | 17.2  | 343           | 20.1  |
| *N*                                         | 2,700  |       | 1,704         |       |
| *Source:* FLACSO/Chile, April and May 1988. |        |       |               |       |
| *Note:* Yes as a share of yes and no.       |        |       |               |       |

Table 3: The Survey and the People in Model 2

The model uses 1,704 people, less than two thirds of the survey. This
table belongs in the paper or its appendix: readers see at once who the
results are about.

If the two groups differ by more than 5 percentage points or 0.1
standard deviations,
[`desc_table()`](https://kleinlennart.github.io/papertable/reference/desc_table.html)
also gives a hint. Here, the differences stay below that. The limits are
a choice of {papertable}, not a rule, so look at the table too.

## The same people in every model

The two models don’t use the same people, because income has missing
values.
[`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.html)
makes the table anyway, but tells you:

    ! The models don't use the same observations: 1,750 in "(1)"; 1,704 in "(2)".
      [different-samples]
    ℹ Values are missing in: `income` (46).
    ℹ So a coefficient can also change because of the sample, not only because of
      the other variables. If different samples are what you want, say why in the
      text.
    ℹ To compare the models, fit all of them to the same data:

      model_data <- drop_na(chile, yes, age, sex, education, income)

    ℹ Read more: Know your sample
      (<https://kleinlennart.github.io/papertable/articles/know-your-sample.html>)

Why does that matter? The coefficient of postsecondary education is
−0.816 in model 1, but −1.125 in model 2. This could have two reasons:
the new variable, or the different people. To find out, fit the first
model again, to the people of the second:

``` r

model_data <- drop_na(chile, yes, age, sex, education, income)

models <- list(
  "(1)" = models[["(1)"]],
  "(2)" = glm(
    yes ~ age + sex + education,
    data = model_data,
    family = binomial
  ),
  "(3)" = glm(
    yes ~ age + sex + education + income,
    data = model_data,
    family = binomial
  )
)
```

``` r

reg_table(
  models,
  labels,
  note = c(
    source,
    "*Note:* Logit, unweighted. Model 1: all who said yes or no.",
    "Models 2 and 3: only those who also gave their income."
  )
)
```

|  | \(1\) | \(2\) | \(3\) |
|----|----|----|----|
| Age | 0.015\*\*\* | 0.014\*\*\* | 0.012\*\*\* |
|  | (0.004) | (0.004) | (0.004) |
| Income (1,000 pesos) |  |  | 0.004\*\*\* |
|  |  |  | (0.001) |
| Gender: Male (ref. Female) | −0.564\*\*\* | −0.540\*\*\* | −0.542\*\*\* |
|  | (0.099) | (0.101) | (0.101) |
| Education |  |  |  |
| Primary (reference) | — | — | — |
| Secondary | −0.541\*\*\* | −0.531\*\*\* | −0.637\*\*\* |
|  | (0.115) | (0.116) | (0.121) |
| Postsecondary | −0.816\*\*\* | −0.856\*\*\* | −1.125\*\*\* |
|  | (0.141) | (0.143) | (0.166) |
| *N* | 1,750 | 1,704 | 1,704 |
| *Source:* FLACSO/Chile, April and May 1988. |  |  |  |
| *Note:* Logit, unweighted. Model 1: all who said yes or no. |  |  |  |
| Models 2 and 3: only those who also gave their income. |  |  |  |
| \* *p* \< .05; \*\* *p* \< .01; \*\*\* *p* \< .001 (two-tailed) |  |  |  |

Table 4: Education, Income, and the Vote for Pinochet

With the same variables, the smaller sample changes the coefficient only
from −0.816 to −0.856. Income moves it to −1.125 ([Table 4](#tbl-yes)).
So the difference comes from adding income, not from the people who are
missing.[^3]

This time, the sample made little difference. You only know that after
you have looked.

## What to do about missing values

There is no single right answer, and the hint doesn’t choose for you:

- **Fit all models to the same people.** This makes the models
  comparable, but costs people in the models that don’t need the
  variable.
- **Leave a variable out.** If many people didn’t answer one question,
  ask whether the model needs it.
- **Keep different samples.** Sometimes this is the only way, for
  example if a question was asked in only some of the years. Say so in
  the note, and show that the main result holds for the same people, as
  above.
- **Fill in the missing values.** Multiple imputation, for example with
  [{mice}](https://cran.r-project.org/package=mice), keeps everyone in
  the model. It rests on assumptions about why the values are missing,
  so it needs more care than a line of code.

Whatever you choose, tell your readers how many people are missing, and
who they are.

[^1]: For a model from [`lm()`](https://rdrr.io/r/stats/lm.html), only
    [`summary()`](https://rdrr.io/r/base/summary.html) says how many:
    “observations deleted due to missingness”. The regression table in a
    paper just shows a smaller *N*.

[^2]: To see what each variable means, type
    [`?carData::Chile`](https://rdrr.io/pkg/carData/man/Chile.html) in
    the R console. This opens the help page of the data.

[^3]: That doesn’t mean that income explains the effect of education. In
    a logit model, coefficients can also change because the added
    variable explains part of the outcome ([Mood
    2010](https://doi.org/10.1093/esr/jcp006)).
