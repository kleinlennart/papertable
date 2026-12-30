---
name: papertable
description: Make regression tables and descriptive tables for a LaTeX paper or a Quarto document with the R package papertable. Use when R code calls reg_table(), desc_table(), or save_tex(), when the user wants a regression table from lm(), glm(), fixest, or similar models, or a table that describes the sample or the variables, or when a table in a paper has to be changed or fixed.
---

# Tables with papertable

`reg_table()` makes the regression table, `desc_table()` describes the sample, and `save_tex()` saves it for LaTeX. Everything else is modelsummary (content) and tinytable (look).

This guide is about what the help pages can't tell: how to work, what to ask the user, and what to do when something goes wrong. For arguments and options, read the help of the installed version first, and don't guess:

```sh
Rscript -e '?papertable::reg_table' | col -b
Rscript -e '?papertable::desc_table' | col -b
Rscript -e '?papertable::save_tex' | col -b
```

## Rules

- Never edit a `.tex` file that R wrote, and never type a number from a model. Change the R code and run it again.
- `note` must match the code. If the standard errors change, change the note too. If coefficients are exponentiated, say so.
- Read all messages. Lines that start with `!` or `i` are hints: the table was made, but something could confuse readers, and the hint shows the code that fixes it. Fill in what is written `<like this>`: it is a choice for you or the user. While Quarto renders, hints are only in the log, so don't use `--quiet`. Each hint ends its first line with an ID, such as `[small-reference]`. <https://kleinlennart.github.io/papertable/articles/hints.html> has an example for each ID.

## Steps

1. Run `reg_table(models)` without labels. It stops and prints `labels` to copy.
2. Change the names, in sentence case, and put them in the order of the rows. Coefficients without a label are not shown.
3. Print the table. In a script it prints as text, so you can read it without opening a file.
4. Save it with `save_tex()`, or print it in a Quarto chunk.
5. Compile the paper, and look at the page.

## Describe the sample first

1. Look at the missing values before the models. Which variables have many, and are they missing for the same people?
2. Make the descriptive table with the data and the models together. It shows whether the people in the models differ from the sample.
3. Decide with the user which version the paper needs: only the people in the models for a short table, or both. A second one can go into the appendix.
4. Use one set of `labels` for both tables, with the outcome first.

## Ask the user

These are choices about the analysis, not about the table:

- **Models, controls, and standard errors.** If they are not clear, ask, and say in `note` what was used.
- **The reference category.** Suggest the group that the question is about. It should be a clear group, not "other", and not a small one. It is set in the data, before the model, never in the table.
- **Models with different observations.** If a hint says so, don't just run its code: dropping rows changes the results of the other models. Show the user which variables have missing values and how many rows it costs. The choice is theirs: the same observations for all models, no variable with many missing values, or different samples with a reason in the text.
- **Survey weights.** Without them, the table shows who took part. With them, it estimates the population. Both can be right, so ask which one the text is about.
- **What to leave out of a table that is too long.** Dropping a row hides a result. One row for the controls at least tells readers that they are in the model, and the full table can go into the appendix.

In the text, remember that the stars compare each level with the reference, not the levels with each other.

## When something goes wrong

| What you see | Why, and what to do |
| --- | --- |
| ``Not in any model: `hp` `` | The label is not in the table. Fine if several tables share `labels`, otherwise a typo. |
| `None of the labels is in model "(2)"` | Each model needs at least one labeled coefficient. The error lists the names in the model. |
| `Too small for the number of decimals` | The unit of the variable is too small. Suggest a larger one to the user, change it before the model, and change the label too. More decimals don't help readers. |
| LaTeX: `Environment talltblr undefined`, `Undefined control sequence` | Lines are missing from the preamble. The comment at the top of the `.tex` file lists all that this table needs. Color and underlined text need more than two lines. |
| LaTeX: `Float too large for page` | The table is too tall. See "Long tables" in the help of `reg_table()`, and the next section if it is still too long. |
| `\SetTblrInner{...}` in the preamble does nothing | It has to name the environment: `\SetTblrInner[talltblr]{...}`. |
| `??` instead of the number of the table | In LaTeX, `\label` comes after `\caption`, and the paper has to be compiled twice. In Quarto, the label of the chunk has to start with `tbl-`. |

## Not in the package yet

Don't build a table by hand because of these. Use the way around it, and check first whether the [issue](https://github.com/kleinlennart/papertable/issues) is solved in the installed version.

**Several models from one fixest call** ([#3](https://github.com/kleinlennart/papertable/issues/3)), such as `feols(c(y1, y2) ~ region)` or `split = ~country`. A categorical variable is missing from the table, with the message `Not in any model`. Turn the result into a list first:

```r
reg_table(as.list(models), labels)
```

**A table over several pages** ([#4](https://github.com/kleinlennart/papertable/issues/4)). Title and label then go into the table:

```r
table |>
  tinytable::theme_latex(
    multipage = TRUE,
    rowhead = 1,
    outer = "caption={Full model}, label={tab:full}, entry={Full model}"
  ) |>
  save_tex("tables/full.tex")
```

In the paper, `\input{tables/full}` stands alone, without `\begin{table}`.

**Typst.** The file doesn't compile, because Typst reads the stars as bold text. Use LaTeX for the PDF.
