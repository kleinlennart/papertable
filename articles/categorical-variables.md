# Categorical variables in regression tables

A region has no number, so a regression model can’t use it directly. R
compares the regions instead: one of them is the reference category, and
every other region gets a coefficient for its difference from it. A
reader can only understand these numbers if the table names the
reference.

[`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.html)
does that by itself. This example shows how to prepare the data for it.

## Who supported Pinochet?

In October 1988, Chile voted on eight more years under Augusto Pinochet.
A survey from April and May of that year asked people about their
support for the status quo. Did the capital think differently from the
rest of the country?

The data come with
[{carData}](https://cran.r-project.org/package=carData), so you can run
everything here yourself.[^1]

``` r

library(papertable)
library(tidyverse)

chile <- carData::Chile |>
  # Keep people who answered all the questions used here
  drop_na(statusquo, region, education, age, sex)

chile |>
  count(region)
```

      region   n
    1      C 595
    2      M 100
    3      N 321
    4      S 708
    5     SA 948

The regions are short codes in alphabetical order. R takes the first
level as the reference, here `C` for central Chile. That is an accident
of the alphabet, not a choice.

## Choose the reference

Pick the reference before you make the model. A good one is:

- **the group your question is about.** To ask how the rest of the
  country differs from the capital, the capital is the reference.
- **a clear group.** “Other” or “don’t know” mixes different people, and
  nobody knows what a difference from it means.
- **not too small.** Every coefficient is a comparison with it, so a
  small reference makes all of them uncertain.

The last two are advice from Hardy’s *Regression with Dummy Variables*
([1993](https://doi.org/10.4135/9781412985628)). Another reference
changes the coefficients, but not the model: its predictions and its fit
stay the same.

[`fct_recode()`](https://forcats.tidyverse.org/reference/fct_recode.html)
gives the levels names that readers understand, and
[`fct_relevel()`](https://forcats.tidyverse.org/reference/fct_relevel.html)
puts them in order. The first one is the reference.

``` r

chile <- chile |>
  mutate(
    region = region |>
      fct_recode(
        Santiago = "SA",
        "Metropolitan area" = "M",
        North = "N",
        Central = "C",
        South = "S"
      ) |>
      fct_relevel("Santiago", "Metropolitan area", "North", "Central", "South"),
    education = education |>
      fct_recode(
        Primary = "P",
        Secondary = "S",
        Postsecondary = "PS"
      ) |>
      fct_relevel("Primary", "Secondary", "Postsecondary"),
    sex = fct_recode(sex, Female = "F", Male = "M"),
    age = age / 10
  )
```

Before the models, look at how many people each level has.
[`report::report_sample()`](https://easystats.github.io/report/reference/report_sample.html)
shows the share and the number:

``` r

chile |>
  select(Region = region, Education = education) |>
  report::report_sample(n = TRUE)
```

    # Descriptive Statistics

    Variable                         |    Summary
    ---------------------------------------------
    Region [Santiago], %, n          |  35.5, 948
    Region [Metropolitan area], %, n |   3.7, 100
    Region [North], %, n             |  12.0, 321
    Region [Central], %, n           |  22.3, 595
    Region [South], %, n             |  26.5, 708
    Education [Primary], %, n        | 41.1, 1098
    Education [Secondary], %, n      | 41.8, 1116
    Education [Postsecondary], %, n  |  17.1, 458

Only 100 people come from the metropolitan area. As the reference, it
would make every comparison uncertain, and
[`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.html)
would tell you so:

    ! The reference for `region` is a small group: "Metropolitan area" (3.7% of the
      data). [small-reference]
    ℹ Every coefficient is a comparison with it.
    ℹ Which group fits depends on the research question.
    ℹ The largest others: "Santiago" (35.5%), "South" (26.5%), "Central" (22.3%),
      and "North" (12.0%).
    ℹ Set the reference, and fit the model again:

      small <- small |>
        mutate(region = fct_relevel(region, <reference>))

So Santiago stays the reference:

``` r

models <- list(
  "(1)" = lm(statusquo ~ region, data = chile),
  "(2)" = lm(statusquo ~ region + education, data = chile),
  "(3)" = lm(statusquo ~ region + education + age + sex, data = chile)
)
```

## Name the rows

Without labels,
[`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.html)
stops and suggests some:

``` r

reg_table(models)
```

    Error in `reg_table()`:
    ! `labels` is missing: the names of the rows.
    ℹ Start with these, and change the names:

    labels <- c(
      region = "Region",        # 5 levels, reference: Santiago
      education = "Education",  # 3 levels, reference: Primary
      age = "Age",
      sex = "Sex"               # 2 levels, reference: Female
    )

Copy them, and change the names. A variable needs only one label,
however many levels it has.

``` r

labels <- c(
  region = "Region",
  education = "Education",
  age = "Age (decades)",
  sex = "Gender"
)

note <- c(
  "*Source:* FLACSO/Chile, April and May 1988.",
  "*Note:* OLS, unweighted. Robust standard errors (HC2). Higher values mean more support for the status quo."
)
```

``` r

reg_table(models, labels, note = note, vcov = "HC2")
```

|  | \(1\) | \(2\) | \(3\) |
|----|----|----|----|
| Region |  |  |  |
| Santiago (reference) | — | — | — |
| Metropolitan area | 0.468\*\*\* | 0.413\*\*\* | 0.448\*\*\* |
|  | (0.102) | (0.103) | (0.103) |
| North | 0.315\*\*\* | 0.292\*\*\* | 0.305\*\*\* |
|  | (0.066) | (0.065) | (0.064) |
| Central | 0.151\*\* | 0.120\* | 0.139\*\* |
|  | (0.052) | (0.052) | (0.051) |
| South | 0.348\*\*\* | 0.312\*\*\* | 0.338\*\*\* |
|  | (0.049) | (0.049) | (0.049) |
| Education |  |  |  |
| Primary (reference) |  | — | — |
| Secondary |  | −0.213\*\*\* | −0.137\*\* |
|  |  | (0.042) | (0.045) |
| Postsecondary |  | −0.304\*\*\* | −0.215\*\*\* |
|  |  | (0.056) | (0.058) |
| Age (decades) |  |  | 0.065\*\*\* |
|  |  |  | (0.014) |
| Gender: Male (ref. Female) |  |  | −0.125\*\*\* |
|  |  |  | (0.038) |
| *N* | 2,672 | 2,672 | 2,672 |
| R² | 0.02 | 0.04 | 0.05 |
| *Source:* FLACSO/Chile, April and May 1988. |  |  |  |
| *Note:* OLS, unweighted. Robust standard errors (HC2). Higher values mean more support for the status quo. |  |  |  |
| \* *p* \< .05; \*\* *p* \< .01; \*\*\* *p* \< .001 (two-tailed) |  |  |  |

Table 1: Region, Education, and Support for the Status Quo

Every number for a region is the difference from Santiago. In all three
models, support for the status quo was higher everywhere outside the
city. In the south, it was 0.35 points higher in model 1 and 0.34 points
higher among people of the same education, age, and gender
([Table 1](#tbl-status-quo), model 3). The scale has a standard
deviation of about 1.

The stars belong to the same comparison. They say whether a region
differs from Santiago, not whether the north differs from the south.

A variable with two levels, such as gender, takes one row, which names
both.

## A shorter table

With many variables, the rows for the reference take up space. With
`include_reference = FALSE`, the heading names it instead:

``` r

reg_table(
  models,
  labels,
  note = note,
  vcov = "HC2",
  include_reference = FALSE
)
```

|  | \(1\) | \(2\) | \(3\) |
|----|----|----|----|
| Region (reference: Santiago) |  |  |  |
| Metropolitan area | 0.468\*\*\* | 0.413\*\*\* | 0.448\*\*\* |
|  | (0.102) | (0.103) | (0.103) |
| North | 0.315\*\*\* | 0.292\*\*\* | 0.305\*\*\* |
|  | (0.066) | (0.065) | (0.064) |
| Central | 0.151\*\* | 0.120\* | 0.139\*\* |
|  | (0.052) | (0.052) | (0.051) |
| South | 0.348\*\*\* | 0.312\*\*\* | 0.338\*\*\* |
|  | (0.049) | (0.049) | (0.049) |
| Education (reference: Primary) |  |  |  |
| Secondary |  | −0.213\*\*\* | −0.137\*\* |
|  |  | (0.042) | (0.045) |
| Postsecondary |  | −0.304\*\*\* | −0.215\*\*\* |
|  |  | (0.056) | (0.058) |
| Age (decades) |  |  | 0.065\*\*\* |
|  |  |  | (0.014) |
| Gender: Male (ref. Female) |  |  | −0.125\*\*\* |
|  |  |  | (0.038) |
| *N* | 2,672 | 2,672 | 2,672 |
| R² | 0.02 | 0.04 | 0.05 |
| *Source:* FLACSO/Chile, April and May 1988. |  |  |  |
| *Note:* OLS, unweighted. Robust standard errors (HC2). Higher values mean more support for the status quo. |  |  |  |
| \* *p* \< .05; \*\* *p* \< .01; \*\*\* *p* \< .001 (two-tailed) |  |  |  |

Table 2: The Same Models, With the Reference in the Heading

The [Style Manual](https://connect.apsanet.org/stylemanual/) of the
American Political Science Association (APSA) has no rule for reference
categories. It asks for a table that makes sense without the text, and
it allows a dash in an empty cell.

## Hints while you work

[`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.html)
tells you when something could confuse readers. With the codes from the
original data, it says:

    ! The levels of `region` look like codes: "C", "M", "N", "S", and "SA".
      [level-codes]
    ℹ Give them names, and fit the model again:

      <data> <- carData::Chile |>
        mutate(region = fct_recode(region,
          <name> = "C",
          <name> = "M",
          <name> = "N",
          <name> = "S",
          <name> = "SA"
        ))

The table is made anyway. When you render a Quarto document, the hints
appear in the terminal, never in the document.

## Without a reference

Some variables have no single reference. In an interaction, such as
`region * sex`, the difference between men and women can change from
region to region. One label is not enough for that, so a hint lists the
rows that need one:

    ! The models have an interaction that is not in the table.
      [missing-interaction]
    ℹ Without it, the rows of its variables are easy to misread. Add to `labels`:

      "regionMetropolitan area:sexMale" = <label>,
      "regionNorth:sexMale" = <label>,
      "regionCentral:sexMale" = <label>,
      "regionSouth:sexMale" = <label>,

Copy them into `labels`, and write what readers should see:

``` r

labels <- c(
  region = "Region",
  sex = "Gender",
  "regionMetropolitan area:sexMale" = "Metropolitan area × male",
  "regionNorth:sexMale" = "North × male",
  "regionCentral:sexMale" = "Central × male",
  "regionSouth:sexMale" = "South × male"
)
```

An ordered factor has trends instead of a reference. If education were
one, the hint would say how to change that:

    ! `education` is ordered, so the model has trends instead of a reference.
      [ordered-factor]
    ℹ To compare the levels with a reference, change it, and fit the model again:

      ordered <- ordered |>
        mutate(education = factor(education, ordered = FALSE))

[^1]: To see what each variable means, type
    [`?carData::Chile`](https://rdrr.io/pkg/carData/man/Chile.html) in
    the R console. This opens the help page of the data.
