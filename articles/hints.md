# All hints

{papertable} tells you when something could confuse your readers, and
shows the code that fixes it. A hint never stops the table, and you can
ignore it if you have a reason. In a Quarto document, hints appear in
the terminal, never on the page.

The hints are for people and for agents, such as Claude Code: both can
read the problem and copy the code. The idea comes partly from a [post
by Posit](https://opensource.posit.co/blog/2026-10-09_ai-newsletter/),
which asks how to help an agent be correct by encouraging sound
statistics and reproducible work.

Each hint has an ID, such as `small-reference`, at the end of its first
line. In Positron and RStudio, a click on it leads to this page. Most
hints end with code to copy. What you have to fill in is yellow, such as
`<reference>`. Here is every hint, with a small example that causes it.
The tables are left out.

The examples use a survey from Chile in 1988, which comes with
[{carData}](https://cran.r-project.org/package=carData).[^1]

``` r

library(papertable)
```

``` r

survey <- carData::Chile |>
  transform(
    region = factor(
      region,
      levels = c("SA", "M", "N", "C", "S"),
      labels = c("Santiago", "Metropolitan area", "North", "Central", "South")
    ),
    education = factor(
      education,
      levels = c("P", "S", "PS"),
      labels = c("Primary", "Secondary", "Postsecondary")
    ),
    sex = factor(sex, labels = c("Female", "Male")),
    income = income / 1000
  )

# Only people who answered every question
complete <- subset(survey, complete.cases(survey))
```

## Labels

If you leave out the labels,
[`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.html)
and
[`desc_table()`](https://kleinlennart.github.io/papertable/reference/desc_table.html)
suggest some to copy. [Know your
sample](https://kleinlennart.github.io/papertable/articles/know-your-sample.qmd)
shows how that looks.

### A label that is in no model `unused-label`

Often a typo, or a variable that you took out of the model.

``` r

model <- lm(statusquo ~ age, data = complete)
reg_table(
  models = model,
  labels = c(
    age = "Age (years)",
    incme = "Income"
  )
)
```

``` hint
ℹ Not in any model: `incme`.
[unused-label]
```

[`desc_table()`](https://kleinlennart.github.io/papertable/reference/desc_table.html)
says the same about the data:

``` r

desc_table(
  x = complete,
  labels = c(
    age = "Age",
    incme = "Income"
  )
)
```

``` hint
ℹ Not in the data: `incme`.
[unused-label]
```

### A label that is not a name yet `raw-label`

Readers should see words, not the name of a variable.

``` r

model <- lm(statusquo ~ age, data = complete)
reg_table(
  models = model,
  labels = c(age = "age")
)
```

``` hint
! Not yet a name for readers: "age". [raw-label]
ℹ Write words, with a capital at the start, such as "Political interest".
```

### A number that is too small `rounds-to-zero`

The coefficient rounds to 0.000, so the table shows \< 0.001. That says
little about the size of the effect.

``` r

model <- lm(statusquo ~ population, data = complete)
reg_table(
  models = model,
  labels = c(population = "People in the town")
)
```

``` hint
ℹ Too small for the number of decimals: "People in the town". [rounds-to-zero]
  Use a larger unit before the model, such as income in 1,000 dollars, age in
  decades, or population in millions.
```

## Categories

[Categorical variables in regression
tables](https://kleinlennart.github.io/papertable/articles/categorical-variables.qmd)
explains them in detail.

### Levels that look like codes `level-codes`

Readers don’t know what `PS` means.

``` r

model <- lm(statusquo ~ education, data = carData::Chile)
reg_table(
  models = model,
  labels = c(education = "Education")
)
```

``` hint
! The levels of `education` look like codes: "P", "PS", and "S". [level-codes]
ℹ Give them names, and fit the model again:

  <data> <- carData::Chile |>
    mutate(education = fct_recode(education,
      <name> = "P",
      <name> = "PS",
      <name> = "S"
    ))
```

[`desc_table()`](https://kleinlennart.github.io/papertable/reference/desc_table.html)
looks at the levels too:

``` r

desc_table(
  x = carData::Chile,
  labels = c(region = "Region")
)
```

``` hint
! The levels of `region` look like codes: "C", "M", "N", "S", and "SA".
  [level-codes]
ℹ Give them names in the data:

  <data> <- carData::Chile |>
    mutate(region = fct_recode(region,
      <name> = "C",
      <name> = "M",
      <name> = "N",
      <name> = "S",
      <name> = "SA"
    ))
```

### A small reference `small-reference`

Fewer than 5% of the people are in the reference category, so every
comparison with it is uncertain.

``` r

small <- transform(complete, region = relevel(region, "Metropolitan area"))
model <- lm(statusquo ~ region, data = small)
reg_table(
  models = model,
  labels = c(region = "Region")
)
```

``` hint
! The reference for `region` is a small group: "Metropolitan area" (3.1% of the
  data). [small-reference]
ℹ Every coefficient is a comparison with it.
ℹ Which group fits depends on the research question.
ℹ The largest others: "Santiago" (34.9%), "South" (26.9%), "Central" (22.5%),
  and "North" (12.5%).
ℹ Set the reference, and fit the model again:

  small <- small |>
    mutate(region = fct_relevel(region, <reference>))
```

### An unclear reference `unclear-reference`

Nobody knows what a difference from “Don’t know” or “Other” means.

``` r

unclear <- transform(
  complete,
  vote = factor(
    vote,
    levels = c("U", "A", "N", "Y"),
    labels = c("Don't know", "Abstain", "No", "Yes")
  )
)
model <- lm(statusquo ~ vote, data = unclear)
reg_table(
  models = model,
  labels = c(vote = "Vote")
)
```

``` hint
! The reference for `vote` is not a clear group: "Don't know".
  [unclear-reference]
ℹ Every coefficient is a comparison with it.
ℹ Which group fits depends on the research question.
ℹ The largest others: "No" (35.7%), "Yes" (34.4%), and "Abstain" (7.3%).
ℹ Set the reference, and fit the model again:

  unclear <- unclear |>
    mutate(vote = fct_relevel(vote, <reference>))
```

### Different references `different-references`

The same row means something else in each model.

``` r

from_south <- transform(complete, region = relevel(region, "South"))
models <- list(
  "(1)" = lm(statusquo ~ region, data = complete),
  "(2)" = lm(statusquo ~ region + age, data = from_south)
)
reg_table(
  models = models,
  labels = c(
    region = "Region",
    age = "Age (years)"
  )
)
```

``` hint
! The models have different references for `region`: "Santiago" and "South".
  [different-references]
ℹ Their coefficients can't be compared with each other.
```

### Ordered categories `ordered-factor`

R gives an ordered factor trends, not differences between groups.

``` r

ordered <- transform(complete, education = as.ordered(education))
model <- lm(statusquo ~ education, data = ordered)
reg_table(
  models = model,
  labels = c(education = "Education")
)
```

``` hint
! `education` is ordered, so the model has trends instead of a reference.
  [ordered-factor]
ℹ To compare the levels with a reference, change it, and fit the model again:

  ordered <- ordered |>
    mutate(education = factor(education, ordered = FALSE))
```

### No single reference `no-reference`

R can also compare each region with the average of all regions. Then the
coefficients are not differences from one group.

``` r

model <- lm(
  statusquo ~ region,
  data = complete,
  contrasts = list(region = "contr.sum")
)
reg_table(
  models = model,
  labels = c(region = "Region")
)
```

``` hint
! The coefficients of `region` are not differences from one reference.
  [no-reference]
ℹ The rows have the names from the model. Give each one a label in `labels`:

  region1 = <label>,
  region2 = <label>,
  region3 = <label>,
  region4 = <label>,
```

### An interaction that is not in the table `missing-interaction`

With an interaction in the model, the row for education is only about
women, the reference for gender.

``` r

model <- lm(statusquo ~ education * sex, data = complete)
reg_table(
  models = model,
  labels = c(
    education = "Education",
    sex = "Gender"
  )
)
```

``` hint
! The models have an interaction that is not in the table.
  [missing-interaction]
ℹ Without it, the rows of its variables are easy to misread. Add to `labels`:

  "educationSecondary:sexMale" = <label>,
  "educationPostsecondary:sexMale" = <label>,
```

### One label for an interaction `interaction-label`

An interaction has a row for each combination, and each row needs a
name.

``` r

model <- lm(statusquo ~ education * sex, data = complete)
reg_table(
  models = model,
  labels = c(
    education = "Education",
    sex = "Gender",
    "education:sex" = "Education × gender"
  )
)
```

``` hint
! `education:sex` is an interaction, so one label is not enough.
  [interaction-label]
ℹ The rows have the names from the model. Give each one a label in `labels`:

  "educationSecondary:sexMale" = <label>,
  "educationPostsecondary:sexMale" = <label>,
```

## Models, controls, and fixed effects

### Models with different people `different-samples`

R drops everyone with a missing value, so a model with more variables
can describe fewer people. [Know your
sample](https://kleinlennart.github.io/papertable/articles/know-your-sample.qmd)
follows an example.

``` r

models <- list(
  "(1)" = lm(statusquo ~ age, data = survey),
  "(2)" = lm(statusquo ~ age + income, data = survey)
)
reg_table(
  models = models,
  labels = c(
    age = "Age (years)",
    income = "Income (1,000 pesos)"
  )
)
```

``` hint
! The models don't use the same observations: 2,682 in "(1)"; 2,590 in "(2)".
  [different-samples]
ℹ Values are missing in: `income` (92).
ℹ So a coefficient can also change because of the sample, not only because of
  the other variables. If different samples are what you want, say why in the
  text.
ℹ To compare the models, fit all of them to the same data:

  model_data <- drop_na(survey, statusquo, age, income)

ℹ Read more: Know your sample
```

For
[`desc_table()`](https://kleinlennart.github.io/papertable/reference/desc_table.html),
the question is who the table describes:

``` r

answered <- subset(survey, !is.na(statusquo) & !is.na(age))
models <- list(
  "(1)" = lm(statusquo ~ age, data = answered),
  "(2)" = lm(statusquo ~ age + income, data = answered)
)
desc_table(
  x = models,
  labels = c(
    statusquo = "Support for the status quo",
    age = "Age"
  )
)
```

``` hint
! The models don't use the same observations: 2,682 in "(1)"; 2,590 in "(2)".
  [different-samples]
ℹ Values are missing in: `income` (92).
ℹ The table describes everyone who is in at least one of them. For a single
  model: `desc_table(models[1], labels)`.
```

### Only a part of the controls `partial-controls`

“Controls: Yes” would be wrong for a model that has only some of them.

``` r

models <- list(
  "(1)" = lm(statusquo ~ education + age, data = complete),
  "(2)" = lm(statusquo ~ education + age + income, data = complete)
)
reg_table(
  models = models,
  labels = c(education = "Education"),
  controls = c("age", "income")
)
```

``` hint
! Some models have only a part of "Controls". Their cell stays blank.
  [partial-controls]
  Not in model "(1)": `income`.
ℹ Give each part a row of its own:

  controls = list(
    <name> = "age",
    <name> = "income"
  )
```

### A control that is in no model `unused-control`

Often a typo, too.

``` r

model <- lm(statusquo ~ education + age, data = complete)
reg_table(
  models = model,
  labels = c(education = "Education"),
  controls = c("age", "incme")
)
```

``` hint
ℹ Not in any model: `incme`. So "Controls" is not "Yes" for any of them.
  [unused-control]
```

### Names of fixed effects `fixed-effect-name`

The row for fixed effects gets its name from the variable. Names such as
“Country” and “Year” are fine, but not every variable has one. This
example uses trade between countries of the EU, from
[{fixest}](https://lrberge.github.io/fixest/).

``` r

trade <- fixest::trade
model <- fixest::feols(log(Euros) ~ log(dist_km) | Origin + Year, data = trade)
reg_table(
  models = model,
  labels = c("log(dist_km)" = "Distance in km (log)")
)
```

``` hint
! Maybe not a name for readers: "Origin fixed effects". [fixed-effect-name]
ℹ It comes from the variable. To change it:

  rows = c("FE: Origin" = "<name> fixed effects")
```

### Panels with categories `panel-categories`

A table with several panels can’t group the levels of a category under a
heading.

``` r

women <- subset(complete, sex == "Female")
men <- subset(complete, sex == "Male")
panels <- list(
  Women = list(lm(statusquo ~ region, data = women)),
  Men = list(lm(statusquo ~ region, data = men))
)
reg_table(
  models = panels,
  labels = c(
    region = "Region",
    regionNorth = "North"
  ),
  shape = "rbind"
)
```

``` hint
! In a table with several panels, one label for `region` is not enough.
  [panel-categories]
ℹ Give each level a label, such as `regionNorth = "North"`.
```

### Panels with controls `panel-controls`

The row for controls doesn’t work in panels either.

``` r

women <- subset(complete, sex == "Female")
men <- subset(complete, sex == "Male")
panels <- list(
  Women = list(lm(statusquo ~ age + income, data = women)),
  Men = list(lm(statusquo ~ age + income, data = men))
)
reg_table(
  models = panels,
  labels = c(age = "Age (years)"),
  controls = "income",
  shape = "rbind"
)
```

``` hint
! In a table with several panels, `controls` has no effect. [panel-controls]
ℹ Name the controls in `note` instead.
```

## Describe the sample

These hints come from
[`desc_table()`](https://kleinlennart.github.io/papertable/reference/desc_table.html).
It takes data, models, or both.

### Missing values `missing-values`

The table describes everyone, but a model would leave some people out.

``` r

desc_table(
  x = survey,
  labels = c(
    age = "Age",
    income = "Income (1,000 pesos)"
  )
)
```

``` hint
ℹ 99 of 2,700 observations have a missing value. [missing-values]
ℹ A model with all of these variables would use 2,601. To compare them with the
  sample:

  desc_table(survey, labels, models = <models>)
```

### People without a group `missing-group`

With `by`, everyone needs a group.

``` r

desc_table(
  x = survey,
  labels = c(age = "Age"),
  by = "vote",
  total = FALSE
)
```

``` hint
! 168 observations without a value for `vote` are not in the table.
  [missing-group]
```

### Neither a number nor a category `unsupported-type`

A date has no useful mean, and too many different values to count.

``` r

dated <- transform(complete, interview = as.Date("1988-04-15"))
desc_table(
  x = dated,
  labels = c(
    age = "Age",
    interview = "Day of the interview"
  )
)
```

``` hint
! `interview` is not in the table: it is a <Date> object. [unsupported-type]
ℹ Make it a number or a category first, such as a year for a date.
```

### The outcome is missing `missing-outcome`

Without its mean and spread, nobody can tell whether a coefficient is
large.

``` r

model <- lm(statusquo ~ age, data = complete)
desc_table(
  x = model,
  labels = c(age = "Age")
)
```

``` hint
! The outcome is not in the table: `statusquo`. [missing-outcome]
ℹ Readers need it to understand the size of the coefficients. Add to `labels`:

  statusquo = <label>,
```

### People who are in no model `left-out-observations`

If you give only a model, the table can’t show who was dropped.

``` r

model <- lm(statusquo ~ income, data = survey)
desc_table(
  x = model,
  labels = c(
    statusquo = "Support for the status quo",
    income = "Income"
  )
)
```

``` hint
ℹ 109 of 2,700 observations are in none of the models, because of missing
  values. [left-out-observations]
ℹ To show who is left out, compare the models with the data:

  desc_table(survey, labels, models = <models>)
```

### The people in the models are different `different-people`

The hint appears if a mean differs by more than 0.1 standard deviations,
or a share by more than 5 percentage points.

``` r

# As if only people under 40 had been asked
part <- transform(survey, statusquo = ifelse(age < 40, statusquo, NA))
model <- lm(statusquo ~ age, data = part)
desc_table(
  x = part,
  labels = c(
    statusquo = "Support for the status quo",
    age = "Age"
  ),
  models = model
)
```

``` hint
! The observations in the models differ from the sample: [different-people]
  age: mean 38.55, but 27.81 in the models.
ℹ So the results may not hold for the whole sample. Say in the text who is
  missing, and why.
ℹ Read more: Know your sample
```

### A variable that was transformed `transformed-variable`

A mean of 2.8 on a log scale means nothing to most readers.

``` r

model <- lm(statusquo ~ log(income), data = complete)
desc_table(
  x = model,
  labels = c(
    statusquo = "Support for the status quo",
    "log(income)" = "Income"
  )
)
```

``` hint
ℹ `log(income)` is described as in the model. [transformed-variable]
ℹ Readers understand the original unit better. To show it, use this label
  instead:

  income = <label>,
```

### Survey weights `unweighted-table`

With weights in the model, the table can describe two things: the people
who took part, or the population.

``` r

weighted <- transform(complete, weight = ifelse(sex == "Female", 0.9, 1.1))
model <- lm(statusquo ~ age, data = weighted, weights = weight)
desc_table(
  x = model,
  labels = c(
    statusquo = "Support for the status quo",
    age = "Age"
  )
)
```

``` hint
ℹ The models have weights, but this table is not weighted: it shows who took
  part. [unweighted-table]
ℹ To describe the population instead, with survey weights:

  weights = "weight"
```

### Models from different data `different-data`

Here, age has another unit in each data set, so the people can’t be put
together.

``` r

decades <- transform(complete, age = age / 10)
models <- list(
  "(1)" = lm(statusquo ~ age, data = complete),
  "(2)" = lm(statusquo ~ age + income, data = decades)
)
desc_table(
  x = models,
  labels = c(
    statusquo = "Support for the status quo",
    age = "Age"
  )
)
```

``` hint
! The models come from different data, so the table describes only the largest
  one: "(1)". [different-data]
ℹ For another model, make a table of its own: `desc_table(models[2], labels)`.
```

### Data that the models don’t come from `wrong-data`

The data changed after the model was made, so the two can’t be compared.

``` r

model <- lm(statusquo ~ age, data = complete)
changed <- transform(complete, age = age / 10)
desc_table(
  x = changed,
  labels = c(
    statusquo = "Support for the status quo",
    age = "Age (decades)"
  ),
  models = model
)
```

``` hint
! The models don't seem to come from this data, or it has changed since.
  [wrong-data]
ℹ Compare the models only with the data that they were made from.
```

## The size of the table

### Too long for one page `table-too-tall`

[`save_tex()`](https://kleinlennart.github.io/papertable/reference/save_tex.html)
estimates the height of the table. This one has a row for each year of
the US [General Social Survey](https://gss.norc.org).

``` r

words <- transform(carData::GSSvocab, year = factor(year))
model <- lm(educ ~ year + ageGroup, data = words)
table <- reg_table(
  models = model,
  labels = c(
    year = "Year",
    ageGroup = "Age group"
  )
)
save_tex(
  table = table,
  path = "tables/education.tex"
)
```

``` hint
! The table has 52 rows and may be too tall for one page. [table-too-tall]
ℹ It gets shorter with less space between the rows:

  reg_table(<your arguments>, compact = TRUE)

ℹ Or with one row for all controls, without a label for each:

  reg_table(<your arguments>, controls = c(<variables>))
```

``` hint
✔ Saved tables/education.tex.
ℹ In the paper: `\input{tables/education}`
ℹ The paper needs these lines before `\begin{document}`:
  \usepackage{tabularray}
  \UseTblrLibrary{siunitx}
```

With `compact = TRUE`, the hint suggests something else:

``` r

model <- lm(educ ~ year + ageGroup + gender + nativeBorn, data = words)
table <- reg_table(
  models = model,
  labels = c(
    year = "Year",
    ageGroup = "Age group",
    gender = "Gender",
    nativeBorn = "Born in the US"
  ),
  compact = TRUE
)
save_tex(
  table = table,
  path = "tables/education.tex"
)
```

``` hint
! The table has 56 rows and may be too tall for one page. [table-too-tall]
ℹ It gets shorter with the standard errors next to the coefficients:

  reg_table(<your arguments>,
    estimate = "{estimate}{stars} ({std.error})", statistic = NULL)

ℹ Or with one row for all controls, without a label for each:

  reg_table(<your arguments>, controls = c(<variables>))
```

``` hint
✔ Saved tables/education.tex.
ℹ In the paper: `\input{tables/education}`
```

### Too many columns `table-too-wide`

With `by`, each group gets its own columns.

``` r

desc_table(
  x = complete,
  labels = c(age = "Age"),
  by = "region"
)
```

``` hint
! The table has 12 columns of numbers and may be too wide for one page.
  [table-too-wide]
ℹ It gets narrower with `total = FALSE`, or with `statistics = "mean"`.
```

[^1]: To see what each variable means, type
    [`?carData::Chile`](https://rdrr.io/pkg/carData/man/Chile.html) in
    the R console. This opens the help page of the data.
