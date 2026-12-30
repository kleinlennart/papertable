## This package

papertable turns regression models, and the data behind them, into tables that are ready for a paper. It is a thin layer of good defaults on top of modelsummary and tinytable, with three functions:

- `reg_table()` makes the table from a list of models.
- `desc_table()` describes the sample, from a data frame or from models, with the same labels.
- `save_tex()` writes it as a `.tex` file for `\input{}` and creates the folder.

Keep it small. Before adding an argument, check whether modelsummary or tinytable already does the job through `...`.

- Every default is a visible argument. No `options()`: the same call gives the same table on every computer.
- Never set global options. If a dependency needs one, set it only for the call, with withr or `on.exit()`.
- To see how a dependency works, read the source of the installed version in `.sources/`. `Rscript scripts/get-sources.R` fetches it. Git ignores the folder, so name it in a search: `rg <text> .sources/tinytable/R`. Don't rely on memory: tinytable changes often.
- The style follows the [APSA Style Manual](https://connect.apsanet.org/stylemanual/), December 2023. The same script fetches it to `.sources/apsa/style-manual.txt`. Look a rule up there before changing a default, and say so if the manual has no rule. What the defaults rest on:
  - Notes in this order: source, general note, specific notes, significance. *Source:* and *Note:* in italics (pp. 59-60).
  - Stars for .05, .01, and .001, separated by semicolons. Instead of stars, p-values in a column of their own (p. 60).
  - Probability levels without the zero before the point (.05, p. 60), other numbers below one with it (0.25, p. 29).
  - Italic *N* for the total. Row names in sentence case, empty cells stay blank (pp. 59-60).
  - No rule for reference categories. A dash is one of the signs allowed in an empty cell (p. 59), and the row for the reference is a choice of this package.
  - No rule for coefficients that round to zero. `< 0.001` is a choice of this package.
- Texts present the package for the social sciences and other fields. APSA is where the defaults come from, not the headline: name it only where it explains a default. They name regression and descriptive tables, never only one of them.
- For LaTeX packages (tabularray, siunitx, caption), use the `latex-manuals` skill if it is available.
- The package is a nudge: it helps people and agents toward good practice while they work, and never blocks them. It stays a tool for any clean table. Measure every new feature against this.
- Something that could confuse readers is a `hint()`, not an error: the table is made anyway. Hints show the code that fixes the problem, and appear in the log while a document renders.
- Every hint has an ID, listed in `hint_ids` in `R/hints.R`: words with hyphens that name the problem, one for each problem, the same in all functions. Links rely on it, so don't rename one without a reason. Its example is in `tests/testthat/examples/hints.R`: the article `hints.qmd` shows it, and a snapshot test compares what it says. A new hint needs a part there and a section in the article, or the test and the article stop.
- The parts of a hint: the first line names the problem, then why it matters, then a `code_block()`. Names of variables are `{.var}`, values and levels `{.val}`, links `{.href}`. The code is complete where that is possible, and what the reader has to fill in is written `<like this>`. It has to be clear without colors too, for the log and for agents.
- Research behind the package is in `research/`, with sources. Write new findings there, not into `docs/`: that is the built website, and git ignores it.
- Snapshots don't show whether LaTeX compiles. After a change to the output, compile a small paper with LuaLaTeX and pdfLaTeX, render a small Quarto file to HTML and PDF, and look at the pages.
- Examples, tests, and the README use data that comes with R. Articles use survey data from {carData}, and so do the examples of the hints.
- Fixed effects are shown with `fixest::trade`, as country and year: trade between countries is an example that readers of social science understand.
- A change to an argument, a hint, or an error can make other texts wrong. Check `README.qmd`, the articles, and the guide for agents, `inst/skills/papertable/SKILL.md`. `README.md` is made from `README.qmd` with `devtools::build_readme()`.
- The guide for agents has only what the help pages can't tell: how to work, what to ask the user, and what to do when something goes wrong. No arguments or options: they are in the help pages, and a second copy goes out of date. Gaps in the package are listed there with their issue and a tested way around it. When the issue is fixed, delete the entry.
- After generating code, also run `jarl check .`, the linter, and fix what it finds. It reads Quarto files too. If a finding is wrong, add `# jarl-ignore <rule>: <reason>` above the line.
- Commits and pull request titles follow [Conventional Commits](https://www.conventionalcommits.org).

### Articles

The articles in `vignettes/articles/` show best practice, not only this package.

- Code: tidyverse for the data and easystats to look at models and samples, in their current versions. No base R that looks outdated, such as `na.omit()` or `$<-`.
- Packages: in braces, with a link to their page every time, such as `[{carData}](https://cran.r-project.org/package=carData)`. Not "the package {carData}". {papertable} gets no link.
- Functions: in backticks with parentheses. downlit links them to their help page. If the package is not loaded, name it, or there is no link: `` `report::report_sample()` ``.
- Surveys, manuals, and books: a link to their official page.
- Data: a footnote at the first mention says how to open the help page that explains the variables, such as `` `?carData::GSSvocab` ``.
- Description first: before the models, show who is in the data, with `report::report_sample()` or `count()`. For a categorical variable, that means every level with its number of people.
- Hints and suggested labels are what makes this package special. Where the text mentions one, show its real output, as `show_hints()` does in `categorical-variables.qmd`.
- Chunks: each has a short label in lowercase with hyphens, such as `suggested-labels`. Only tables and figures start with `tbl-` or `fig-`.

## Package development

### Key commands

(All these functions have been optimized for agentic use, so they can be called directly without other arguments.)

```R
# Executing code
devtools::load_all()
code

# Tests
devtools::test() # all tests
devtools::test(filter = "^{name}") # tests for files starting with {name}
devtools::test_active_file("R/{name}.R") # tests for R/{name}.R
devtools::test_active_file("R/{name}.R", desc = 'blah') # single test with exact description "blah" (no regexp)

# Test coverage
devtools::test_coverage() # all files
devtools::test_coverage_active_file("R/{name}.R") # coverage for R/{name}.R from tests in tests/testthat/test-{name}.R

# Documentation
devtools::document() # redocument package
pkgdown::check_pkgdown() # check website

# Run complete R CMD check
devtools::check()
```

### Running R

There are three possible ways to run code, listed in rough order of desirability:

- If you're running inside Posit Assistant or otherwise have an
  `executeCode()` tool available, use it to run code in a session that the
  user can also interact with.

- Otherwise, if an R REPL (e.g. `mcp__r__repl` or `btw::run_r`) is
  available, use that. Note that `mcp__r__repl` uses a sandbox that blocks
  network requests and reads/writes outside of the current directory.

- Otherwise, use `Rscript -e "code"`. On Windows, `Rscript -e` can segfault on
  multiline or complex code; in that case, write it to a temporary `.R` file
  and run `Rscript path/to/file.R`.

### Code style

- Follow the tidyverse style guide
- Always run `air format .` after generating code. (air is bundled with Positron so look there if you can't otherwise find it.)
- Use the base pipe operator (`|>`), not the magrittr pipe (`%>%`).
- Use `\() ...` for single-line anonymous functions. For all other cases, use `function() {...}`.

### Test style

- Tests for `R/{name}.R` go in `tests/testthat/test-{name}.R`.
- All new code should have an accompanying test.
- If there are existing tests, place new tests next to similar existing tests.
- Strive to keep your tests minimal with few comments.
- Never put code in a `test-{name}.R` file outside of a `test_that()` block. Instead, use `tests/testthat/helper.R` or `tests/testthat/helper-{name}.R`.
- Avoid `expect_true()` and `expect_false()` in favor of a specific expectation with a better failure message. A few expectations in newer releases that you might not know about are `expect_all_true()`, `expect_all_equal()`, and `expect_r6_class()`.
- When testing errors and warnings:
  - Only use `expect_error()` or `expect_warning()` if the error or warning has a known class.
  - Generally, prefer `expect_snapshot(error = TRUE)` for errors and `expect_snapshot()` for warnings because these allow the user to review the full text of the output.
- Avoid the `.package` argument to `local_mocked_bindings()`; this modifies the namespace of another package, which is not good practice. Instead create a mockable version of the function in the current package. See `?local_mocked_bindings` for more details.

### Documentation

- Every user-facing function should be exported and have roxygen2 documentation.
- Internal functions should not have roxygen documentation.
- Wrap roxygen2 comments to 80 characters.
- Whenever you add a new (non-internal) documentation topic, also add the topic to `_pkgdown.yml`.
- Always re-document the package after changing a roxygen2 comment.
- Use `pkgdown::check_pkgdown()` to check that all topics are included in the reference index.

### `NEWS.md`

- Every user-facing change should be given a bullet in `NEWS.md`.
- Changes that shouldn't get a bullet:
    - Small documentation changes.
    - Internal refactorings.
    - Fixes to bugs introduced in the current dev version.
- Each bullet should briefly describe the change to the end user and mention the related issue in parentheses.
- A bullet can consist of multiple sentences but should not contain any newlines (i.e. DO NOT line wrap).
- If the change is related to a function, put the name of the function early in the bullet.
- If the change is related to an issue, include the issue number in parentheses.
- Only include a GitHub username if the PR was created by someone who isn't an author.
- Order bullets alphabetically by function name. Put all bullets that don't mention function names at the beginning.

## Specialized skills

- Do you need to deprecate a function or argument? Read `usethis::learn_tidy_skill("deprecate")`.
- Are you adding input checking to an existing function or writing a new exported function? Read `usethis::learn_tidy_skill("arg-checking")`.
- Are you creating a new package? Read `usethis::learn_tidy_skill("package-setup")`.

## Git

- If the user asks you to commit, use markdown in the commit message, and don't line wrap.
- If the commit fixes an issue, include `Fixes #num.` on its own line.
- Only push when the user explicitly requests it.

## Writing

- Use sentence case for headings.
- Use US English.

### Proofreading

If the user asks you to proofread a file, act as an expert proofreader and editor with a deep understanding of clear, engaging, and well-structured writing.

Work paragraph by paragraph, always starting by making a TODO list that includes individual items for each top-level section.

Fix spelling, grammar, and other minor problems without asking the user. Label any unclear, confusing, or ambiguous sentences with a FIXME comment.

Only report what you have changed.
