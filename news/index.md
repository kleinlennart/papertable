# Changelog

## papertable (development version)

- [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  shows a dash for the reference category of a factor when you add
  `include_reference = TRUE`. Before, the cell contained an empty list.

## papertable 0.1.0

- First version, with LaTeX and HTML tables in the style of the American
  Political Science Association (APSA).
- [`reg_table()`](https://kleinlennart.github.io/papertable/reference/reg_table.md)
  turns one or more regression models into a table that is ready for a
  paper.
- [`save_tex()`](https://kleinlennart.github.io/papertable/reference/save_tex.md)
  saves the table as a `.tex` file that a LaTeX paper loads with
  `\input{}`.
