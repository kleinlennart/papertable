# Regions, education, and other categories

A region has no number, so a regression model can’t use it directly. R
compares the regions instead: one of them is the reference category, and
every other region gets a coefficient for its difference from it. A
reader can only understand these numbers if the table names the
reference.

This example shows how to choose the reference and how to put it in the
table.

## Who supported Pinochet?

In October 1988, Chile voted on eight more years under Augusto Pinochet.
A survey from April and May of that year asked people about their
support for the status quo. Did the capital think differently from the
rest of the country?

The data come with {carData}, so you can run everything here yourself.

``` r

library(papertable)
library(tidyverse)

carData::Chile |>
  count(region)
```

      region   n
    1      C 600
    2      M 100
    3      N 322
    4      S 718
    5     SA 960

The regions are short codes in alphabetical order. R takes the first
level as the reference, here `C` for central Chile. That is an accident
of the alphabet, not a choice.

## Choose the reference

Pick a category that readers know, that has many people in it, and that
fits your question. Here it is Santiago, because the question is about
the capital. For education, it is primary school, the lowest level.

[`fct_recode()`](https://forcats.tidyverse.org/reference/fct_recode.html)
gives the levels readable names, and
[`fct_relevel()`](https://forcats.tidyverse.org/reference/fct_relevel.html)
puts them in order. The first one is the reference.

``` r

chile <- carData::Chile |>
  # Keep people who answered all the questions used here
  drop_na(statusquo, region, education, age, sex) |>
  mutate(
    region = region |>
      fct_recode(
        Santiago = "SA",
        Metropolitan = "M",
        North = "N",
        Central = "C",
        South = "S"
      ) |>
      fct_relevel("Santiago", "Metropolitan", "North", "Central", "South"),
    education = education |>
      fct_recode(
        Primary = "P",
        Secondary = "S",
        Postsecondary = "PS"
      ) |>
      fct_relevel("Primary", "Secondary", "Postsecondary"),
    age = age / 10
  )

models <- list(
  "(1)" = lm(statusquo ~ region, data = chile),
  "(2)" = lm(statusquo ~ region + education, data = chile),
  "(3)" = lm(statusquo ~ region + education + age + sex, data = chile)
)
```

## Name the levels

In the model, each level has its own name: the variable, followed by the
level.

``` r

names(coef(models[["(2)"]]))
```

    [1] "(Intercept)"            "regionMetropolitan"     "regionNorth"
    [4] "regionCentral"          "regionSouth"            "educationSecondary"
    [7] "educationPostsecondary"

`model_parameters()` from {parameters} shows the names together with the
results:

``` r

parameters::model_parameters(models[["(2)"]], pretty_names = FALSE)
```

    Parameter              | Coefficient |   SE |         95% CI | t(2665) |      p
    -------------------------------------------------------------------------------
    (Intercept)            |       -0.02 | 0.04 | [-0.10,  0.06] |   -0.45 | 0.655
    regionMetropolitan     |        0.41 | 0.10 | [ 0.21,  0.62] |    3.99 | < .001
    regionNorth            |        0.29 | 0.06 | [ 0.17,  0.42] |    4.60 | < .001
    regionCentral          |        0.12 | 0.05 | [ 0.02,  0.22] |    2.34 | 0.020
    regionSouth            |        0.31 | 0.05 | [ 0.22,  0.41] |    6.35 | < .001
    educationSecondary     |       -0.21 | 0.04 | [-0.30, -0.13] |   -5.09 | < .001
    educationPostsecondary |       -0.30 | 0.06 | [-0.41, -0.20] |   -5.53 | < .001


    Uncertainty intervals (equal-tailed) and p-values (two-tailed) computed
      using a Wald t-distribution approximation.

Santiago and primary school are missing, because they have no
coefficient. They still get a label:

``` r

labels <- c(
  regionSantiago = "Santiago (reference)",
  regionMetropolitan = "Metropolitan area",
  regionNorth = "North",
  regionCentral = "Central",
  regionSouth = "South",
  educationPrimary = "Primary (reference)",
  educationSecondary = "Secondary",
  educationPostsecondary = "Postsecondary",
  age = "Age (decades)",
  sexM = "Man"
)
```

## Make the table

Two arguments go through
[`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
to {modelsummary}:

- `include_reference = TRUE` gives each reference category a row, with a
  dash in place of the number.
- `add_rows` adds the headings “Region” and “Education”. They are rows
  without numbers, and `position` says where they go.

To find the positions, count the rows of the finished table. A heading
and a reference take one row each. Every other coefficient takes two:
the number and its standard error. So region fills rows 1 to 10, and the
heading for education is row 11.

``` r

headings <- tribble(
  ~term,       ~"(1)", ~"(2)", ~"(3)",
  "Region",    "",     "",     "",
  "Education", "",     "",     ""
)
attr(headings, "position") <- c(1, 11)

note <- c(
  "*Source:* FLACSO/Chile, April and May 1988.",
  "*Note:* OLS, unweighted. Robust standard errors (HC2). Higher values mean more support for the status quo."
)
```

At the end, `style_tt()` from {tinytable} indents the levels below their
headings.

``` r

reg_table(
  models,
  labels,
  note = note,
  vcov = "HC2",
  include_reference = TRUE,
  add_rows = headings
) |>
  tinytable::style_tt(i = c(2:10, 12:16), j = 1, indent = 1)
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
| Man |  |  | −0.125\*\*\* |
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

## A shorter table

With many variables, the rows for the reference take up space. You can
name the reference in the heading instead. Leave out `include_reference`
and the labels of the two reference categories:

``` r

headings <- tribble(
  ~term,                            ~"(1)", ~"(2)", ~"(3)",
  "Region (reference: Santiago)",   "",     "",     "",
  "Education (reference: primary)", "",     "",     ""
)
attr(headings, "position") <- c(1, 10)

reg_table(
  models,
  labels[!str_detect(labels, "reference")],
  note = note,
  vcov = "HC2",
  add_rows = headings
) |>
  tinytable::style_tt(i = c(2:9, 11:14), j = 1, indent = 1)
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
| Education (reference: primary) |  |  |  |
| Secondary |  | −0.213\*\*\* | −0.137\*\* |
|  |  | (0.042) | (0.045) |
| Postsecondary |  | −0.304\*\*\* | −0.215\*\*\* |
|  |  | (0.056) | (0.058) |
| Age (decades) |  |  | 0.065\*\*\* |
|  |  |  | (0.014) |
| Man |  |  | −0.125\*\*\* |
|  |  |  | (0.038) |
| *N* | 2,672 | 2,672 | 2,672 |
| R² | 0.02 | 0.04 | 0.05 |
| *Source:* FLACSO/Chile, April and May 1988. |  |  |  |
| *Note:* OLS, unweighted. Robust standard errors (HC2). Higher values mean more support for the status quo. |  |  |  |
| \* *p* \< .05; \*\* *p* \< .01; \*\*\* *p* \< .001 (two-tailed) |  |  |  |

Table 2: The Same Models, With the Reference in the Heading

Both forms appear in published articles. The Style Manual of the
American Political Science Association (APSA) has no rule for reference
categories. It asks for a table that makes sense without the text, and
it allows a dash in an empty cell.
