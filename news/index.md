# Changelog

## papertable (development version)

- Each hint has an ID, such as `small-reference`, at the end of its
  first line. In terminals that support it, a click opens the example on
  a new page, [All
  hints](https://kleinlennart.github.io/papertable/articles/hints.html).
- Hints show their code with colors and with space around it, so that it
  is easy to copy. Code that changes the data is now complete, with the
  name of the data.
- [`desc_table()`](https://kleinlennart.github.io/papertable/reference/desc_table.md)
  no longer compares the models with data that they don’t come from.
- [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  no longer says that a categorical variable is in no model if the table
  has several panels.

## papertable 0.3.0

- [`desc_table()`](https://kleinlennart.github.io/papertable/reference/desc_table.md)
  is new. It describes the sample for a paper: mean, standard deviation,
  minimum, and maximum of numbers, and the number and percentage of each
  level of a categorical variable. It takes a data frame or models, and
  the same labels as
  [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md).
  With both, it shows the sample next to the observations that are in
  the models, and a hint names large differences. With `by`, each group
  gets its own columns, and `weights` takes survey weights.
- [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  accepts a label for the outcome without a message, so that
  [`desc_table()`](https://kleinlennart.github.io/papertable/reference/desc_table.md)
  can use the same labels.
- [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  hints about models with different observations now link to a new
  article, [Know your
  sample](https://kleinlennart.github.io/papertable/articles/know-your-sample.html).

## papertable 0.2.0

- [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  needs only one label for a categorical variable, such as
  `region = "Region"`. The table shows a heading, the levels, and a row
  with a dash for the reference category. Variables with two levels take
  one row. Labels for single levels, such as `regionNorth = "North"`,
  work as before.
- [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  shows the fixed effects of fixest models by itself, such as “Country
  fixed effects: Yes”. If the name of the variable is not a common one,
  a hint shows how to change it with `rows`.
- [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  gains `compact`. With `TRUE`, there is less space between the rows, so
  that a long table fits on one page
  ([\#2](https://github.com/kleinlennart/papertable/issues/2)).
- [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  gains `controls`, which sums up variables in one row: “Controls: Yes”
  for each model that has all of them. A hint names models that have
  only a part.
- [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  gains `include_reference`. With `FALSE`, the heading names the
  reference category instead of a row.
- [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  gives a hint if the models don’t use the same observations because of
  missing values. It names the variables, and shows how to fit all
  models to the same data. Models for different groups, such as women
  and men, have no hint.
- [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  puts each standard error close to its coefficient, with more space
  before the next one
  ([\#2](https://github.com/kleinlennart/papertable/issues/2)).
- [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  gives hints, with the code that fixes the problem: for a small or
  unclear reference category, levels that look like codes, and labels
  that are not yet names for readers. While Quarto or R Markdown
  renders, all messages of
  [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  appear in the log, not in the document.
- [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  suggests labels to copy if you leave them out.
- [`save_tex()`](https://kleinlennart.github.io/papertable/reference/save_tex.md)
  gives a hint if the table is probably too tall for one page
  ([\#2](https://github.com/kleinlennart/papertable/issues/2)).

## papertable 0.1.0

- First version, with LaTeX and HTML tables in the style of the American
  Political Science Association (APSA).
- [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  turns one or more regression models into a table that is ready for a
  paper.
- [`save_tex()`](https://kleinlennart.github.io/papertable/reference/save_tex.md)
  saves the table as a `.tex` file that a LaTeX paper loads with
  `\input{}`.
