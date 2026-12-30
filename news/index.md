# Changelog

## papertable (development version)

- [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  needs only one label for a categorical variable, such as
  `region = "Region"`. The table shows a heading, the levels, and a row
  with a dash for the reference category. Variables with two levels take
  one row. Labels for single levels, such as `regionNorth = "North"`,
  work as before.
- [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  gains `include_reference`. With `FALSE`, the heading names the
  reference category instead of a row.
- [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  gives hints, with the code that fixes the problem: for a small or
  unclear reference category, levels that look like codes, and labels
  that are not yet names for readers. While Quarto or R Markdown
  renders, all messages of
  [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  appear in the log, not in the document.
- [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  suggests labels to copy if you leave them out.

## papertable 0.1.0

- First version, with LaTeX and HTML tables in the style of the American
  Political Science Association (APSA).
- [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  turns one or more regression models into a table that is ready for a
  paper.
- [`save_tex()`](https://kleinlennart.github.io/papertable/reference/save_tex.md)
  saves the table as a `.tex` file that a LaTeX paper loads with
  `\input{}`.
