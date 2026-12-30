# Make a descriptive table for a paper

`desc_table()` describes a sample: the outcome, the predictors, and the
controls, before the regression table shows how they are related. It has
the look of
[`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
and uses the same labels.

## Usage

``` r
desc_table(
  x,
  labels,
  models = NULL,
  by = NULL,
  total = TRUE,
  statistics = if (is.null(models) && is.null(by)) {
     c("mean", "sd", "min", "max")

    } else {
     c("mean", "sd")
 },
  weights = NULL,
  note = NULL,
  digits = 2,
  compact = FALSE,
  ...
)
```

## Arguments

- x:

  A data frame, or a model or list of models, as in
  [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md).

- labels:

  The variables in the table, in order:
  `c(name_in_data = "Name in the table")`. The labels for
  [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  work too. Add the outcome, which
  [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  leaves out. Without `labels`, `desc_table()` stops and suggests some
  to copy.

- models:

  Models to compare with the data in `x`. The table then has two groups
  of columns, "Sample" and "In the models".

- by:

  A variable that makes groups, such as `"gender"`. Each group gets its
  own columns. There are no tests of the differences.

- total:

  Show columns for all groups together? Only with `by`.

- statistics:

  What to show for numbers, in order: `"n"`, `"mean"`, `"sd"`,
  `"median"`, `"min"`, `"max"`, and `"missing"`, the number of missing
  values. With groups or with `models`, the default is only `"mean"` and
  `"sd"`.

- weights:

  A variable with survey weights, such as `"weight"`. Means, standard
  deviations, medians, and percentages are then weighted, and a line
  below the table says so. *n* and *N* stay the real number of
  observations.

- note:

  One or more lines below the table, in Markdown: `*Source:*` prints in
  italics.

- digits:

  Number of decimal places. Percentages have one, and the minimum and
  maximum of whole numbers have none.

- compact:

  Less space between the rows? This helps a long table fit on one page.

- ...:

  More arguments for
  [`tinytable::tt()`](https://vincentarelbundock.github.io/tinytable/man/tt.html).

## Value

A tinytable.

## Details

Numbers get their mean, standard deviation, minimum, and maximum.
Categorical variables get the number and percentage of observations in
each level. The labels decide what is in the table: with only one kind
of variable, it has only that part.

## Sample and models

A model uses only the observations that have a value for all of its
variables. So the people in the data are often not the people that your
results are about. `desc_table()` can describe both:

    desc_table(data, labels) # everyone in the data
    desc_table(models, labels) # everyone in the models
    desc_table(data, labels, models = models) # side by side

If the models use different observations, the table describes everyone
who is in at least one of them. For a single model, use
`desc_table(models[1], labels)`.

## Missing values

If a variable has missing values, a column *n* shows how many
observations have a value. With groups or with `models`, there is no
room for it by default: add `"n"` to `statistics`. Percentages leave out
missing values. *N* is the number of all observations.

## Hints

As in
[`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md),
hints tell you when something could confuse readers, and never stop the
table. For example, they say how many observations the models left out,
and whether the people in the models differ from the sample: by more
than 5 percentage points, or by more than 0.1 standard deviations. Both
limits are a choice of this package.

## See also

[`save_tex()`](https://kleinlennart.github.io/papertable/reference/save_tex.md)
to save the table for a LaTeX paper.

## Examples

``` r
labels <- c(
  parity = "Number of births",
  age = "Age",
  education = "Education"
)
desc_table(infert, labels)

    
      // The table is complete without scripts. Only adapt rules to live theme changes.
      if (window.TinyTableRules) {
        window.TinyTableRules.tables.add("tinytable_0c29iuhqgsq9iw7vtffd");
        window.addEventListener("load", window.TinyTableRules.watch, { once: true });
      }
    

    #tinytable_0c29iuhqgsq9iw7vtffd td.tinytable_css_1, #tinytable_0c29iuhqgsq9iw7vtffd th.tinytable_css_1 {  position: relative; --border-bottom: 1; --border-left: 0; --border-right: 0; --border-top: 1; --line-color-bottom: var(--tt-line-color); --line-color-left: var(--tt-line-color); --line-color-right: var(--tt-line-color); --line-color-top: var(--tt-line-color); --line-width-bottom: 0.08em; --line-width-left: 0.1em; --line-width-right: 0.1em; --line-width-top: 0.05em; --line-type-bottom: solid; --line-type-left: solid; --line-type-right: solid; --line-type-top: solid; --trim-bottom-left: 0%; --trim-bottom-right: 0%; --trim-left-bottom: 0%; --trim-left-top: 0%; --trim-right-bottom: 0%; --trim-right-top: 0%; --trim-top-left: 0%; --trim-top-right: 0%; ; text-align: right }
    #tinytable_0c29iuhqgsq9iw7vtffd td.tinytable_css_2, #tinytable_0c29iuhqgsq9iw7vtffd th.tinytable_css_2 {  position: relative; --border-bottom: 1; --border-left: 0; --border-right: 0; --border-top: 1; --line-color-bottom: var(--tt-line-color); --line-color-left: var(--tt-line-color); --line-color-right: var(--tt-line-color); --line-color-top: var(--tt-line-color); --line-width-bottom: 0.05em; --line-width-left: 0.1em; --line-width-right: 0.1em; --line-width-top: 0.05em; --line-type-bottom: solid; --line-type-left: solid; --line-type-right: solid; --line-type-top: solid; --trim-bottom-left: 0%; --trim-bottom-right: 0%; --trim-left-bottom: 0%; --trim-left-top: 0%; --trim-right-bottom: 0%; --trim-right-top: 0%; --trim-top-left: 0%; --trim-top-right: 0%; ; text-align: right }
    #tinytable_0c29iuhqgsq9iw7vtffd td.tt-s3, #tinytable_0c29iuhqgsq9iw7vtffd th.tt-s3 { position: relative; text-align: right }
    #tinytable_0c29iuhqgsq9iw7vtffd td.tinytable_css_4, #tinytable_0c29iuhqgsq9iw7vtffd th.tinytable_css_4 {  position: relative; --border-bottom: 1; --border-left: 0; --border-right: 0; --border-top: 1; --line-color-bottom: var(--tt-line-color); --line-color-left: var(--tt-line-color); --line-color-right: var(--tt-line-color); --line-color-top: var(--tt-line-color); --line-width-bottom: 0.05em; --line-width-left: 0.1em; --line-width-right: 0.1em; --line-width-top: 0.08em; --line-type-bottom: solid; --line-type-left: solid; --line-type-right: solid; --line-type-top: solid; --trim-bottom-left: 0%; --trim-bottom-right: 0%; --trim-left-bottom: 0%; --trim-left-top: 0%; --trim-right-bottom: 0%; --trim-right-top: 0%; --trim-top-left: 0%; --trim-top-right: 0%; ; text-align: right }
    #tinytable_0c29iuhqgsq9iw7vtffd td.tinytable_css_5, #tinytable_0c29iuhqgsq9iw7vtffd th.tinytable_css_5 {  position: relative; --border-bottom: 1; --border-left: 0; --border-right: 0; --border-top: 1; --line-color-bottom: var(--tt-line-color); --line-color-left: var(--tt-line-color); --line-color-right: var(--tt-line-color); --line-color-top: var(--tt-line-color); --line-width-bottom: 0.08em; --line-width-left: 0.1em; --line-width-right: 0.1em; --line-width-top: 0.05em; --line-type-bottom: solid; --line-type-left: solid; --line-type-right: solid; --line-type-top: solid; --trim-bottom-left: 0%; --trim-bottom-right: 0%; --trim-left-bottom: 0%; --trim-left-top: 0%; --trim-right-bottom: 0%; --trim-right-top: 0%; --trim-top-left: 0%; --trim-top-right: 0%; ; text-align: left }
    #tinytable_0c29iuhqgsq9iw7vtffd td.tt-s6, #tinytable_0c29iuhqgsq9iw7vtffd th.tt-s6 { position: relative; text-align: left; padding-left: 1em }
    #tinytable_0c29iuhqgsq9iw7vtffd td.tinytable_css_7, #tinytable_0c29iuhqgsq9iw7vtffd th.tinytable_css_7 {  position: relative; --border-bottom: 1; --border-left: 0; --border-right: 0; --border-top: 1; --line-color-bottom: var(--tt-line-color); --line-color-left: var(--tt-line-color); --line-color-right: var(--tt-line-color); --line-color-top: var(--tt-line-color); --line-width-bottom: 0.05em; --line-width-left: 0.1em; --line-width-right: 0.1em; --line-width-top: 0.05em; --line-type-bottom: solid; --line-type-left: solid; --line-type-right: solid; --line-type-top: solid; --trim-bottom-left: 0%; --trim-bottom-right: 0%; --trim-left-bottom: 0%; --trim-left-top: 0%; --trim-right-bottom: 0%; --trim-right-top: 0%; --trim-top-left: 0%; --trim-top-right: 0%; ; text-align: left }
    #tinytable_0c29iuhqgsq9iw7vtffd td.tt-s8, #tinytable_0c29iuhqgsq9iw7vtffd th.tt-s8 { position: relative; text-align: left }
    #tinytable_0c29iuhqgsq9iw7vtffd td.tinytable_css_9, #tinytable_0c29iuhqgsq9iw7vtffd th.tinytable_css_9 {  position: relative; --border-bottom: 1; --border-left: 0; --border-right: 0; --border-top: 1; --line-color-bottom: var(--tt-line-color); --line-color-left: var(--tt-line-color); --line-color-right: var(--tt-line-color); --line-color-top: var(--tt-line-color); --line-width-bottom: 0.05em; --line-width-left: 0.1em; --line-width-right: 0.1em; --line-width-top: 0.08em; --line-type-bottom: solid; --line-type-left: solid; --line-type-right: solid; --line-type-top: solid; --trim-bottom-left: 0%; --trim-bottom-right: 0%; --trim-left-bottom: 0%; --trim-left-top: 0%; --trim-right-bottom: 0%; --trim-right-top: 0%; --trim-top-left: 0%; --trim-top-right: 0%; ; text-align: left }
    

      
```
